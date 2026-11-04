class_name OnlineRelay
extends Node


var RELAY_PORT: int = 9939
var RELAY_URL: String = "api.tof.p1x.in"

signal connection_failed
signal connection_success
signal session_success
signal player_connected(peer_id: int, player_info: Dictionary[String, Variant])
signal player_disconnected(peer_id: int)
signal server_disconnected
signal all_players_loaded
signal message_received(message_data: Dictionary[String, Variant])


@onready var map_list_service: MapManager = $"/root/MapManager"
@onready var settings: GameSettings = $"/root/Settings"
@onready var socket: WebSocketPeer = WebSocketPeer.new()

var players: Dictionary[int, Dictionary] = {}
var players_loaded: int = 0

var player_limit: int = 0
var selected_map: String = ""
var match_in_progress: bool = false
var match_state: Dictionary[String, Variant] = {}
var match_state_available: bool = false

var peer_id: int = 0
var join_code: String = ""
var connecting: bool = false


func _ready() -> void:
	_read_settings()
	settings.changed.connect(_on_settings_changed)
	set_process(false)
	message_received.connect(_message_received)


func _on_settings_changed(key: String, _value: Variant) -> void:
	if key == "relay_port" or key == "relay_domain":
		_read_settings()


func _read_settings() -> void:
	var new_value: String = settings.get_option("relay_domain")
	if new_value is String and new_value != "":
		RELAY_URL = new_value
	RELAY_PORT = int(settings.get_option("relay_port"))


func is_server() -> bool:
	return peer_id == 1


func create_game(map_name: String) -> Error:
	players.clear()
	player_limit = 8 #_get_player_count(map_name)

	connecting = true
	socket.connect_to_url("ws://" + RELAY_URL + ":" + str(RELAY_PORT))
	set_process(true)
	await connection_success

	selected_map = map_name
	_send_message("host", {
		"map_name": map_name,
		"max_players": player_limit,
	})

	return OK


func connect_game(server_join_code: String) -> Error:
	connecting = true
	socket.connect_to_url(RELAY_URL + ":" + str(RELAY_PORT))
	set_process(true)
	await connection_success

	join_code = server_join_code
	_join_session(server_join_code)

	return OK


func close_game() -> void:
	players.clear()
	players_loaded = 0
	match_in_progress = false
	match_state.clear()
	match_state_available = false
	peer_id = 0
	connecting = false
	socket.close()


func message_direct(target_peer_id: int, payload: Dictionary[String, Variant]) -> Error:
	return _send_message("message_direct", {
		"join_code" : join_code,
		"source_id" : peer_id,
		"target_id": target_peer_id,
		"message": payload
	})


func message_broadcast(payload: Dictionary[String, Variant]) -> Error:
	return _send_message("message_broadcast", {
		"join_code" : join_code,
		"source_id" : peer_id,
		"message": payload
	})


func game_start() -> Error:
	return _send_message("game_start", {
		"join_code" : join_code
	})


func player_loaded() -> void:
	if is_server():
		mark_player_loaded()
	else:
		message_direct(1, {
			"type": "player_loaded"
		})


func mark_player_loaded() -> void:
	players_loaded += 1
	if players_loaded == players.size():
		all_players_loaded.emit()
		players_loaded = 0


func _send_message(action: String, payload: Dictionary[String, Variant]) -> Error:
	var message_data: Dictionary[String, Variant] = {
		"action": action,
		"payload": payload
	}

	return socket.send_text(JSON.stringify(message_data))


func _process(_delta: float) -> void:
	socket.poll()
	var state: WebSocketPeer.State = socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if connecting:
			connection_success.emit()
			connecting = false
		while socket.get_available_packet_count():
			var raw_message: String = socket.get_packet().get_string_from_utf8()
			var test_json_conv: JSON = JSON.new()
			test_json_conv.parse(raw_message)
			message_received.emit(Dict.map_variant(test_json_conv.get_data()))
	elif state == WebSocketPeer.STATE_CLOSING:
		pass # Keep polling to achieve proper close.
	elif state == WebSocketPeer.STATE_CLOSED:
		if OS.is_debug_build():
			var code: int = socket.get_close_code()
			var reason: String = socket.get_close_reason()
			print("WebSocket closed with code: %d, reason %s. Clean: %s" % [code, reason, code != -1])
		set_process(false)
		if connecting:
			_on_connection_failed()
		else:
			_on_server_disconnected()


func _message_received(message: Dictionary) -> void:
	#if OS.is_debug_build():
	#	print("Message: ", message)
	if message["action"] == "hosted":
		join_code = message["payload"]["join_code"]
		_join_session(join_code)
	if message["action"] == "joined":
		if message["payload"]["peer_id"] == 0:
			_on_connection_failed()
		else:
			peer_id = int(message["payload"]["peer_id"])
			if peer_id > 1:
				match_in_progress = message["payload"]["in_progress"]
				selected_map = message["payload"]["map_name"]
			_on_player_connected({
				"peer_id": message["payload"]["peer_id"],
				"player_data" : _get_player_info()
			})
			session_success.emit()
	if message["action"] == "player_joined":
		_on_player_connected(message["payload"])
	if message["action"] == "player_disconnected":
		_on_player_disconnected(int(message["payload"]["peer_id"]))
	if message["action"] == "session_closed":
		_on_server_disconnected()


func _join_session(session_code: String) -> void:
	_send_message("join", {
		"join_code": session_code,
		"player_data": _get_player_info()
	})


func _on_player_connected(payload: Dictionary) -> void:
	var new_player_id: int = int(payload["peer_id"])
	players[new_player_id] = payload["player_data"]
	player_connected.emit(new_player_id, Dict.map_variant(payload["player_data"]))


func _on_player_disconnected(disconnected_peer_id: int) -> void:
	players.erase(disconnected_peer_id)
	print(players)
	player_disconnected.emit(disconnected_peer_id)


func _on_server_disconnected() -> void:
	close_game()
	server_disconnected.emit()


func _on_connection_failed() -> void:
	close_game()
	connection_failed.emit()


func _get_player_info() -> Dictionary:
	return {
		"name": settings.get_option("nickname"),
	}


func _get_player_count(map_name: String) -> int:
	var map_data: Dictionary[String, Variant] = map_list_service.get_map_data(map_name)

	var sides: Dictionary[String, String] = {}
	var side: String
	var key: String

	for y: int in range(map_list_service.MAX_MAP_SIZE):
		for x: int in range(map_list_service.MAX_MAP_SIZE):
			key = str(x) + "_" + str(y)
			if map_data["tiles"].has(key):
				side = _lookup_side(map_data["tiles"][key])

				if side != "":
					sides[side] = side
	return clampi(sides.size(), 1, 4)


func _lookup_side(data: Dictionary[String, Variant]) -> String:
	var hq_templates: Array[String] = [
		"modern_hq",
		"steampunk_hq",
		"futuristic_hq",
		"feudal_hq",
	]

	if data["building"]["tile"] != null:
		if data["building"]["tile"] in hq_templates:
			return data["building"]["side"]

	return ""


func _set_match_state(state: Dictionary[String, Variant]) -> void:
	match_state = state
	match_state_available = true
