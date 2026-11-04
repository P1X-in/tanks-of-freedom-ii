class_name OnlineLobbyMenu
extends BaseMenuPanel

@onready var relay: OnlineRelay = $"/root/Relay"
@onready var online: OnlineService = $"/root/Online"
@onready var map_list_service: GlobalMapManager = $"/root/MapManager"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var start_button: TextureButton = $"widgets/start_button"
@onready var back_button: TextureButton = $"widgets/back_button"
@onready var minimap: Minimap = $"widgets/minimap"
@onready var join_code_label: Label = $"widgets/join_code/label"

@onready var widgets: Control = $"widgets"
@onready var downloading_label: Label = $"downloading"
@onready var turn_config: TurnConfigView = $"widgets/TurnConfig"

@onready var player_panels: Array[OnlineLobbyPlayer] = [
	$"widgets/lobby_player_0",
	$"widgets/lobby_player_1",
	$"widgets/lobby_player_2",
	$"widgets/lobby_player_3",
]
@onready var player_labels: Array[ConnectedPlayerPanel] = [
	$"widgets/player_labels/labels_grid/player_0",
	$"widgets/player_labels/labels_grid/player_1",
	$"widgets/player_labels/labels_grid/player_2",
	$"widgets/player_labels/labels_grid/player_3",
	$"widgets/player_labels/labels_grid/player_4",
	$"widgets/player_labels/labels_grid/player_5",
	$"widgets/player_labels/labels_grid/player_6",
	$"widgets/player_labels/labels_grid/player_7",
]
var hq_templates: Array[String] = [
	"modern_hq",
	"steampunk_hq",
	"futuristic_hq",
	"feudal_hq",
]
var server_state: Dictionary[String, Variant] = {}


func _ready() -> void:
	super._ready()
	relay.player_connected.connect(_on_player_connected)
	relay.player_disconnected.connect(_on_player_disconnected)
	relay.server_disconnected.connect(_on_server_disconnected)
	turn_config.configuration_changed.connect(_on_turn_config_changed)

	relay.message_received.connect(_on_message_incoming)

	for panel: OnlineLobbyPlayer in player_panels:
		panel.player_joined.connect(_on_player_joined_side)
		panel.player_left.connect(_on_player_left_side)
		panel.state_changed.connect(_on_panel_state_changed)
		panel.swap_happened.connect(_on_panel_swap)
	for label: ConnectedPlayerPanel in player_labels:
		label.kick_requested.connect(_on_player_kick_requested)


func show_panel() -> void:
	super.show_panel()

	if map_list_service._is_bundled(relay.selected_map) or map_list_service._is_online(relay.selected_map):

		_prepare_initial_panel_state(relay.selected_map)
	else:
		_download_map_data(relay.selected_map)


func _download_map_data(map_name: String) -> void:
	widgets.hide()
	downloading_label.show()

	var result: bool = await online.download_map(map_name)

	downloading_label.hide()
	widgets.show()

	if result:
		_prepare_initial_panel_state(map_name)
	else:
		_on_back_button_pressed()


func _prepare_initial_panel_state(map_name: String) -> void:
	if relay.match_in_progress:
		widgets.hide()
		while not relay.match_state_available:
			await get_tree().create_timer(0.1).timeout
		load_game_from_state(relay.match_state)
		return

	_fill_map_data(map_name)
	join_code_label.set_text(tr("TR_JOIN_CODE") + " " + relay.join_code)
	_fill_player_labels()
	_apply_server_state()
	if Relay.is_server():
		turn_config.unlock_buttons()
	else:
		turn_config.lock_buttons()
	await get_tree().create_timer(0.1).timeout
	_manage_start_button(true)


func _manage_start_button(grab: bool) -> void:
	if relay.is_server() and _is_ready_to_start():
		start_button.show()
		if grab:
			start_button.grab_focus()
	else:
		start_button.hide()
		if grab:
			back_button.grab_focus()


func _is_ready_to_start() -> bool:
	var player_spots: int = 0
	#var human_players = relay.players.size()
	var players_assigned: int = 0
	var ai_assigned: int = 0

	for panel: OnlineLobbyPlayer in player_panels:
		if panel.is_visible():
			player_spots += 1
			if panel.type == "human":
				if panel.player_peer_id != -1:
					players_assigned += 1
			else:
				ai_assigned += 1

	#if human_players > players_assigned:
	#	return false

	return players_assigned + ai_assigned == player_spots


func _fill_map_data(fill_name: String) -> void:
	minimap.fill_minimap(fill_name)
	$"widgets/minimap/map_name/label".set_text(fill_name)
	_fill_player_panels(fill_name)


func _fill_player_labels() -> void:
	for label: ConnectedPlayerPanel in player_labels:
		label.hide()

	var index: int = 0
	for player_peer_id: int in Relay.players:
		player_labels[index].show()
		player_labels[index].bind_player(player_peer_id, Dict.map_variant(Relay.players[player_peer_id]))
		index += 1


func _hide_player_panels() -> void:
	for panel: OnlineLobbyPlayer in player_panels:
		panel.hide()
		panel._reset_labels()


func _fill_player_panels(fill_name: String) -> void:
	_hide_player_panels()

	var sides: Dictionary[String, String] = _gather_player_sides(map_list_service.get_map_data(fill_name))

	var index: int = 0

	for side: String in sides:
		if index >= player_panels.size():
			continue
		player_panels[index].fill_panel(side)
		player_panels[index].show()
		index += 1


func _gather_player_sides(map_data: Dictionary[String, Variant]) -> Dictionary[String, String]:
	var sides: Dictionary[String, String] = {}
	var side: String
	var key: String

	for y: int in range(map_list_service.MAX_MAP_SIZE):
		for x: int in range(map_list_service.MAX_MAP_SIZE):
			key = str(x) + "_" + str(y)
			if map_data["tiles"].has(key):
				side = _lookup_side(Dict.map_variant(map_data["tiles"][key]))

				if side != null and side != "":
					sides[side] = side

	return sides


func _lookup_side(data: Dictionary[String, Variant]) -> String:
	if data["building"]["tile"] != null:
		if data["building"]["tile"] in hq_templates:
			return data["building"]["side"]

	return ""


func _on_back_button_pressed() -> void:
	if downloading_label.is_visible():
		return

	super._on_back_button_pressed()

	relay.close_game()
	main_menu.close_online_lobby()


func _on_player_connected(peer_id: int, _player_info: Dictionary[String, Variant]) -> void:
	if not is_visible():
		return

	_fill_player_labels()
	if relay.is_server() and peer_id != relay.peer_id:
		var state: Dictionary[String, Variant] = {
			"turn_limit": turn_config.turn_limit,
			"time_limit": turn_config.time_limit,
			"panels": {}
		}
		for panel: OnlineLobbyPlayer in player_panels:
			state["panels"][panel.index] = {
				"type": panel.type,
				"side": panel.side,
				"peer_id": panel.player_peer_id,
				"ap": panel.ap,
				"team": panel.team
			}
		relay.message_direct(peer_id, {
			"type": "state",
			"state": state
		})
		#_set_lobby_state.rpc_id(peer_id, state)
	for panel: OnlineLobbyPlayer in player_panels:
		panel._update_join_label()


func _on_player_disconnected(peer_id: int) -> void:
	if not is_visible():
		return

	_fill_player_labels()
	for panel: OnlineLobbyPlayer in player_panels:
		if panel.player_peer_id == peer_id:
			panel._set_peer_id(-1)
	_manage_start_button(false)


func _on_server_disconnected() -> void:
	if not is_visible():
		return

	_on_back_button_pressed()


func _on_start_button_pressed() -> void:
	audio.play("menu_click")
	relay.game_start()
	#_load_multiplayer_game.rpc()


func _on_message_incoming(message: Dictionary[String, Variant]) -> void:
	if message["action"] == "game_start":
		_load_multiplayer_game()
		return
	if message["action"] == "message":
		_handle_message(Dict.map_variant(message["payload"]))


func _handle_message(message: Dictionary[String, Variant]) -> void:
	if message["type"] == "state":
		_set_lobby_state(Dict.map_variant(message["state"]))
	if message["type"] == "player_joined_side":
		_player_joined_a_side(int(message["peer_id"]), int(message["index"]))
	if message["type"] == "player_left_side":
		_player_left_a_side(int(message["index"]))
	if message["type"] == "player_panel_updated":
		_update_panel_state(int(message["index"]), int(message["ap"]), int(message["team"]), str(message["ptype"]))
	if message["type"] == "player_panel_swap":
		_swap_panel(int(message["index"]))
	if message["type"] == "match_state":
		relay._set_match_state(Dict.map_variant(message["state"]))
	if message["type"] == "kick":
		_kick_player()
	if message["type"] == "turn_config_updated":
		_update_turn_config(int(message["turn_limit"]), int(message["time_limit"]))


#@rpc("call_local", "reliable")
func _load_multiplayer_game() -> void:
	match_setup.reset()
	match_setup.map_name = relay.selected_map
	match_setup.is_multiplayer = true
	match_setup.turn_limit = turn_config.turn_limit
	match_setup.time_limit = turn_config.time_limit

	for player: OnlineLobbyPlayer in player_panels:
		if player.player_peer_id != -1 or player.type == "ai":
			match_setup.add_player(player.side, player.ap, player.type, true, player.team, player.player_peer_id)

	hide()
	switcher.board_online()


func _on_player_joined_side(index: int) -> void:
	for panel: OnlineLobbyPlayer in player_panels:
		if panel.index != index:
			if relay.is_server():
				panel.switch_to_ai()
			else:
				panel.lock_side()
	relay.message_broadcast({
		"type": "player_joined_side",
		"peer_id": relay.peer_id,
		"index": index
	})
	#for peer_id in multiplayer_srv.players:
	#	if peer_id != relay.peer_id:
	#		_player_joined_a_side.rpc_id(peer_id, multiplayer.get_unique_id(), index)
	_manage_start_button(false)


func _on_player_left_side(index: int) -> void:
	for panel: OnlineLobbyPlayer in player_panels:
		if panel.index != index:
			panel.unlock_side()
	relay.message_broadcast({
		"type": "player_left_side",
		"index": index
	})
	#for peer_id in multiplayer_srv.players:
	#	if peer_id != multiplayer.get_unique_id():
	#		_player_left_a_side.rpc_id(peer_id, index)
	_manage_start_button(false)


func _on_panel_state_changed(index: int) -> void:
	relay.message_broadcast({
		"type": "player_panel_updated",
		"index": index,
		"ap": player_panels[index].ap,
		"team": player_panels[index].team,
		"ptype": player_panels[index].type
	})
	#for peer_id in multiplayer_srv.players:
	#	if peer_id != multiplayer.get_unique_id():
	#		_update_panel_state.rpc_id(peer_id, index, player_panels[index].ap, player_panels[index].team, player_panels[index].type)
	_manage_start_button(false)


func _on_panel_swap(index: int) -> void:
	relay.message_broadcast({
		"type": "player_panel_swap",
		"index": index
	})
	#for peer_id in multiplayer_srv.players:
	#	if peer_id != multiplayer.get_unique_id():
	#		_swap_panel.rpc_id(peer_id, index)


#@rpc("any_peer", "reliable")
func _player_joined_a_side(peer_id: int, index: int) -> void:
	player_panels[index]._set_peer_id(peer_id)
	_manage_start_button(false)


#@rpc("any_peer", "reliable")
func _player_left_a_side(index: int) -> void:
	player_panels[index]._set_peer_id(-1)
	_manage_start_button(false)


#@rpc("any_peer", "reliable")
func _set_lobby_state(state: Dictionary[String, Variant]) -> void:
	server_state = state


func _apply_server_state() -> void:
	var int_index: int
	if not server_state.is_empty():
		turn_config.set_turn_limit(int(server_state["turn_limit"]))
		turn_config.set_time_limit(int(server_state["time_limit"]))

		var panels_state: Dictionary[String, Variant] = Dict.map_variant(server_state["panels"])
		for index: String in panels_state:
			int_index = int(index)
			if player_panels[int_index].is_visible():
				player_panels[int_index].fill_panel(panels_state[index]["side"])
				if panels_state[index]["peer_id"] != null:
					player_panels[int_index]._set_peer_id(int(panels_state[index]["peer_id"]))
				player_panels[int_index]._set_ap(int(panels_state[index]["ap"]))
				player_panels[int_index]._set_team(panels_state[index]["team"])
				player_panels[int_index]._set_type(panels_state[index]["type"])
	server_state = {}


#@rpc("any_peer", "reliable")
func _update_panel_state(index: int, ap: int, team: int, type: String) -> void:
	player_panels[index]._set_ap(ap)
	player_panels[index]._set_team(team)
	player_panels[index]._set_type(type)


#@rpc("any_peer", "reliable")
func _swap_panel(index: int) -> void:
	player_panels[index]._perform_panel_swap()


func load_game_from_state(state: Dictionary[String, Variant]) -> void:
	match_setup.reset()

	match_setup.map_name = state["map_name"]
	match_setup.restore_save_id = "multiplayer"
	match_setup.is_multiplayer = true
	for player: Dictionary in state["players"]:
		var int_peer_id: int = int(player["peer_id"])
		if int_peer_id != -1:
			int_peer_id = int(int_peer_id)
		match_setup.add_player(
			player["side"],
			player["ap"],
			player["type"],
			player["alive"],
			player["team"],
			int_peer_id
		)

	switcher.board_online()


func _on_player_kick_requested(player_peer_id: int) -> void:
	if Relay.is_server():
		relay.message_direct(player_peer_id, {
			"type": "kick"
		})
		back_button.grab_focus()


func _kick_player() -> void:
	_on_back_button_pressed()


func _update_turn_config(turn_limit: int, time_limit: int) -> void:
	turn_config.set_turn_limit(turn_limit)
	turn_config.set_time_limit(time_limit)


func _on_turn_config_changed() -> void:
	relay.message_broadcast({
		"type": "turn_config_updated",
		"turn_limit": turn_config.turn_limit,
		"time_limit": turn_config.time_limit
	})


func _on_copy_button_pressed() -> void:
	DisplayServer.clipboard_set(Relay.join_code)
	SimpleAudioLibrary.play("menu_click")
