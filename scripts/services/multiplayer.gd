class_name MultiplayerManager
extends Node


signal connection_failed
signal connection_success
signal player_connected(peer_id: int, player_info: Dictionary[String, Variant])
signal player_disconnected(peer_id: int)
signal server_disconnected
signal all_players_loaded

@onready var autodiscovery: AutodiscoveryClass = $"/root/Autodiscovery"
@onready var map_list_service: MapManager = $"/root/MapManager"
@onready var settings: GameSettings = $"/root/Settings"

var players: Dictionary[int, Dictionary] = {}
var players_loaded: int = 0

var player_limit: int = 0
var selected_map: String = ""
var match_in_progress: bool = false
var match_state: Dictionary[String, Variant] = {}
var match_state_available: bool = false


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func create_game(map_name: String) -> Error:
	players.clear()
	player_limit = 7 #_get_player_count(map_name)
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(settings.get_option("game_port"), player_limit)
	if error:
		return error

	multiplayer.multiplayer_peer = peer
	players[1] = _get_player_info()
	player_connected.emit(1, _get_player_info())
	selected_map = map_name

	autodiscovery.start_autodiscovery_server()

	return OK


func connect_server(ip_address: String, port: int) -> Error:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(ip_address, port)
	if error:
		return error
	multiplayer.multiplayer_peer = peer
	return OK


func close_game() -> void:
	players.clear()
	players_loaded = 0
	match_in_progress = false
	match_state.clear()
	match_state_available = false
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	autodiscovery.stop_autodiscovery_server()



@rpc("any_peer", "reliable")
func _set_match_state(state: Dictionary[String, Variant]) -> void:
	match_state = state
	match_state_available = true


@rpc("any_peer", "call_local", "reliable")
func player_loaded() -> void:
	if multiplayer.is_server():
		players_loaded += 1
		if players_loaded == players.size():
			all_players_loaded.emit()
			players_loaded = 0


func _on_player_connected(id: int) -> void:
	_register_player.rpc_id(id, _get_player_info())


@rpc("any_peer", "reliable")
func _register_player(new_player_info: Dictionary[String, Variant]) -> void:
	var new_player_id: int = multiplayer.get_remote_sender_id()
	players[new_player_id] = new_player_info
	player_connected.emit(new_player_id, new_player_info)

	if not multiplayer.is_server() and new_player_id == 1:
		selected_map = new_player_info["map"]


func _on_player_disconnected(id: int) -> void:
	players.erase(id)
	player_disconnected.emit(id)


func _on_connected_ok() -> void:
	var peer_id: int = multiplayer.get_unique_id()
	players[peer_id] = _get_player_info()
	connection_success.emit()
	player_connected.emit(peer_id, _get_player_info())


func _on_connected_fail() -> void:
	close_game()
	connection_failed.emit()


func _on_server_disconnected() -> void:
	close_game()
	players.clear()
	server_disconnected.emit()


func _get_player_info() -> Dictionary[String, Variant]:
	return {
		"name": settings.get_option("nickname"),
		"map": selected_map,
		"in_progress": match_in_progress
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
	return clampi(sides.size() - 1, 1, 3)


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


func is_server() -> bool:
	if multiplayer.multiplayer_peer == null:
		return false
	return multiplayer.is_server()
