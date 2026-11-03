class_name MultiplayerLobbyMenu
extends BaseMenuPanel


@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"
@onready var online: OnlineService = $"/root/Online"
@onready var map_list_service: GlobalMapManager = $"/root/MapManager"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var start_button: TextureButton = $"widgets/start_button"
@onready var back_button: TextureButton = $"widgets/back_button"
@onready var minimap: Minimap = $"widgets/minimap"

@onready var widgets: Control = $"widgets"
@onready var downloading_label: Label = $"downloading"
@onready var turn_config: TurnConfigView = $"widgets/TurnConfig"

@onready var player_panels: Array[MultiplayerPlayer] = [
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
	multiplayer_srv.player_connected.connect(_on_player_connected)
	multiplayer_srv.player_disconnected.connect(_on_player_disconnected)
	multiplayer_srv.server_disconnected.connect(_on_server_disconnected)
	turn_config.configuration_changed.connect(_on_turn_config_changed)

	for panel: MultiplayerPlayer in player_panels:
		panel.player_joined.connect(_on_player_joined_side)
		panel.player_left.connect(_on_player_left_side)
		panel.state_changed.connect(_on_panel_state_changed)
		panel.swap_happened.connect(_on_panel_swap)
	for label: ConnectedPlayerPanel in player_labels:
		label.kick_requested.connect(_on_player_kick_requested)


func show_panel() -> void:
	super.show_panel()
	turn_config.reset()

	if map_list_service._is_bundled(multiplayer_srv.selected_map) or map_list_service._is_online(multiplayer_srv.selected_map):

		_prepare_initial_panel_state(multiplayer_srv.selected_map)
	else:
		_download_map_data(multiplayer_srv.selected_map)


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
	if multiplayer_srv.players[1]["in_progress"]:
		widgets.hide()
		while not multiplayer_srv.match_state_available:
			await get_tree().create_timer(0.1).timeout
		load_game_from_state(multiplayer_srv.match_state)
		return

	_fill_map_data(map_name)
	_apply_server_state()
	if multiplayer.is_server():
		turn_config.unlock_buttons()
	else:
		turn_config.lock_buttons()
	await get_tree().create_timer(0.1).timeout
	_manage_start_button(true)


func _manage_start_button(grab: bool) -> void:
	if multiplayer.is_server() and _is_ready_to_start():
		start_button.show()
		if grab:
			start_button.grab_focus()
	else:
		start_button.hide()
		if grab:
			back_button.grab_focus()


func _is_ready_to_start() -> bool:
	var player_spots: int = 0
	#var human_players = multiplayer_srv.players.size()
	var players_assigned: int = 0
	var ai_assigned: int = 0

	for panel: MultiplayerPlayer in player_panels:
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
	for player_peer_id: int in Multiplayer.players:
		player_labels[index].show()
		player_labels[index].bind_player(player_peer_id, Multiplayer.players[player_peer_id])
		index += 1


func _hide_player_panels() -> void:
	for panel: MultiplayerPlayer in player_panels:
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

	multiplayer_srv.close_game()
	main_menu.close_multiplayer_lobby()


func _on_player_connected(peer_id: int, _player_info: Dictionary[String, Variant]) -> void:
	_fill_player_labels()
	if multiplayer.is_server() and peer_id != multiplayer.get_unique_id():
		var state: Dictionary[String, Variant] = {
			"turn_limit": turn_config.turn_limit,
			"time_limit": turn_config.time_limit,
			"panels": {}
		}
		for panel: MultiplayerPlayer in player_panels:
			state["panels"][panel.index] = {
				"type": panel.type,
				"side": panel.side,
				"peer_id": panel.player_peer_id,
				"ap": panel.ap,
				"team": panel.team
			}
		_set_lobby_state.rpc_id(peer_id, state)
	for panel: MultiplayerPlayer in player_panels:
		panel._update_join_label()


func _on_player_disconnected(peer_id: int) -> void:
	_fill_player_labels()
	for panel: MultiplayerPlayer in player_panels:
		if panel.player_peer_id == peer_id:
			panel._set_peer_id(-1)
	_manage_start_button(false)


func _on_server_disconnected() -> void:
	_on_back_button_pressed()


func _on_start_button_pressed() -> void:
	audio.play("menu_click")
	_load_multiplayer_game.rpc()


@rpc("call_local", "reliable")
func _load_multiplayer_game() -> void:
	match_setup.reset()
	match_setup.map_name = multiplayer_srv.selected_map
	match_setup.is_multiplayer = true
	match_setup.turn_limit = turn_config.turn_limit
	match_setup.time_limit = turn_config.time_limit

	for player: MultiplayerPlayer in player_panels:
		if player.player_peer_id != -1 or player.type == "ai":
			match_setup.add_player(player.side, player.ap, player.type, true, player.team, player.player_peer_id)

	switcher.board_multiplayer()


func _on_player_joined_side(index: int) -> void:
	for panel: MultiplayerPlayer in player_panels:
		if panel.index != index:
			if multiplayer.is_server():
				panel.switch_to_ai()
			else:
				panel.lock_side()
	for peer_id: int in multiplayer_srv.players:
		if peer_id != multiplayer.get_unique_id():
			_player_joined_a_side.rpc_id(peer_id, multiplayer.get_unique_id(), index)
	_manage_start_button(false)


func _on_player_left_side(index: int) -> void:
	for panel: MultiplayerPlayer in player_panels:
		if panel.index != index:
			panel.unlock_side()
	for peer_id: int in multiplayer_srv.players:
		if peer_id != multiplayer.get_unique_id():
			_player_left_a_side.rpc_id(peer_id, index)
	_manage_start_button(false)


func _on_panel_state_changed(index: int) -> void:
	for peer_id: int in multiplayer_srv.players:
		if peer_id != multiplayer.get_unique_id():
			_update_panel_state.rpc_id(peer_id, index, player_panels[index].ap, player_panels[index].team, player_panels[index].type)
	_manage_start_button(false)


func _on_panel_swap(index: int) -> void:
	for peer_id: int in multiplayer_srv.players:
		if peer_id != multiplayer.get_unique_id():
			_swap_panel.rpc_id(peer_id, index)


@rpc("any_peer", "reliable")
func _player_joined_a_side(peer_id: int, index: int) -> void:
	player_panels[index]._set_peer_id(peer_id)
	_manage_start_button(false)


@rpc("any_peer", "reliable")
func _player_left_a_side(index: int) -> void:
	player_panels[index]._set_peer_id(-1)
	_manage_start_button(false)


@rpc("any_peer", "reliable")
func _set_lobby_state(state: Dictionary[String, Variant]) -> void:
	server_state = state


func _apply_server_state() -> void:
	if not server_state.is_empty():
		turn_config.set_turn_limit(int(server_state["turn_limit"]))
		turn_config.set_time_limit(int(server_state["time_limit"]))

		var panels_state: Dictionary[int, Variant] = Dict.mapi_variant(server_state["panels"])
		for index: int in panels_state:
			if player_panels[index].is_visible():
				player_panels[index].fill_panel(panels_state[index]["side"])
				player_panels[index]._set_peer_id(panels_state[index]["peer_id"])
				player_panels[index]._set_ap(panels_state[index]["ap"])
				player_panels[index]._set_team(panels_state[index]["team"])
				player_panels[index]._set_type(panels_state[index]["type"])
	server_state = {}


@rpc("any_peer", "reliable")
func _update_panel_state(index: int, ap: int, team: int, type: String) -> void:
	player_panels[index]._set_ap(ap)
	player_panels[index]._set_team(team)
	player_panels[index]._set_type(type)


@rpc("any_peer", "reliable")
func _swap_panel(index: int) -> void:
	player_panels[index]._perform_panel_swap()


func load_game_from_state(state: Dictionary[String, Variant]) -> void:
	match_setup.reset()

	match_setup.map_name = state["map_name"]
	match_setup.restore_save_id = "multiplayer"
	match_setup.is_multiplayer = true
	if state.has("turn_limit"):
		match_setup.turn_limit = int(state["turn_limit"])
	if state.has("time_limit"):
		match_setup.time_limit = int(state["time_limit"])
	for player: Dictionary in state["players"]:
		match_setup.add_player(
			player["side"],
			player["ap"],
			player["type"],
			player["alive"],
			player["team"],
			player["peer_id"]
		)

	switcher.board_multiplayer()


func _on_player_kick_requested(player_peer_id: int) -> void:
	if Multiplayer.is_server():
		_kick_player.rpc_id(player_peer_id)
		back_button.grab_focus()


@rpc("call_remote")
func _kick_player() -> void:
	_on_back_button_pressed()


@rpc("call_remote")
func _update_turn_config(turn_limit: int, time_limit: int) -> void:
	turn_config.set_turn_limit(turn_limit)
	turn_config.set_time_limit(time_limit)


func _on_turn_config_changed() -> void:
	_update_turn_config.rpc(turn_config.turn_limit, turn_config.time_limit)
