class_name MultiplayerBoard
extends GameBoard

@onready var multiplayer_srv: MultiplayerManager = $"/root/Multiplayer"

@onready var ui_multiplayer: MultiplayerUi = $"ui_multiplayer"

var all_players_loaded: bool = false
var lock_multicall: int = 0
var match_ended: bool = false


func _ready() -> void:
	super._ready()
	multiplayer_srv.player_connected.connect(_on_player_connected)
	multiplayer_srv.player_disconnected.connect(_on_player_disconnected)
	multiplayer_srv.server_disconnected.connect(_on_server_disconnected)
	multiplayer_srv.all_players_loaded.connect(_all_players_loaded)

	multiplayer_srv.player_loaded.rpc_id(1)


func _ready_start() -> void:
	if match_setup.restore_save_id != "":
		restore_saved_state()


func _all_players_loaded() -> void:
	_start_game.rpc()


@rpc("call_local", "reliable")
func _start_game() -> void:
	all_players_loaded = true
	multiplayer_srv.match_in_progress = true
	_manage_cinematic_bars()
	start_turn()


func _on_player_connected(peer_id: int, _player_info: Dictionary) -> void:
	state.assign_free_peer(peer_id)
	var current_state: Dictionary[String, Variant] = saves_manager.compile_save_data(self)["save_data"]
	multiplayer_srv._set_match_state.rpc_id(peer_id, current_state)


func _on_player_disconnected(peer_id: int) -> void:
	if match_ended:
		return

	if state.is_non_observer_peer(peer_id):
		all_players_loaded = false
		state.clear_peer_id(peer_id)
		_manage_cinematic_bars()
		_manage_ai_start()
		ui_multiplayer.set_announcement(tr("TR_WAITING_FOR_PLAYER_RECONNECTED"))


func _on_server_disconnected() -> void:
	if not match_ended:
		main_menu()


# function overrides
# disable save/load for multiplayer
func perform_autosave() -> void:
	return
func cheat_capture() -> void:
	return
func cheat_kill() -> void:
	return


func _should_perform_hq_cam() -> bool:
	return false


func restore_saved_state() -> void:
	_restore_saved_state(multiplayer_srv.match_state)
	_notify_player_reconnected.rpc()


func _manage_cinematic_bars() -> void:
	if _can_current_player_perform_actions():
		if ui.cinematic_bars.is_extended:
			ui.hide_cinematic_bars()
			ui_multiplayer.clear_announcement()
	else:
		if not ui.cinematic_bars.is_extended:
			ui.show_cinematic_bars()
			await get_tree().create_timer(0.25).timeout
		if all_players_loaded:
			if state.is_current_player_ai():
				ui_multiplayer.set_announcement(tr("TR_AI"))
			else:
				ui_multiplayer.set_announcement(multiplayer_srv.players[state.get_current_param("peer_id")]["name"])


func _manage_ai_start() -> void:
	if _can_current_player_perform_actions():
		map.camera.ai_operated = false
		map.show_tile_box()
	else:
		map.camera.ai_operated = true
		map.hide_tile_box()

		if multiplayer.is_server() and state.are_all_peers_present() and state.is_current_player_ai():
			ai.run()


func _can_current_player_perform_actions() -> bool:
	if multiplayer.multiplayer_peer == null:
		return false

	return all_players_loaded and state.is_current_player_active_peer(multiplayer.get_unique_id())


func _can_broadcast_moves() -> bool:
	if multiplayer.multiplayer_peer == null:
		return false
	return _can_current_player_perform_actions() or (multiplayer.is_server() and state.are_all_peers_present() and state.is_current_player_ai())


func setup_radial_menu(context_object: Object = null) -> void:
	if context_object != null and not _can_current_player_perform_actions():
		return

	super.setup_radial_menu(context_object)

	if context_object == null:
		ui.radial.set_field_disabled(0, "X")
		ui.radial.set_field_disabled(2, "X")


func _show_contextual_select_radial(open_unit_abilities: bool) -> void:
	if _can_current_player_perform_actions():
		super._show_contextual_select_radial(open_unit_abilities)


func _add_player_to_state(data: Dictionary[String, Variant]) -> void:
	state.add_player(data["type"], data["side"], data["alive"], data["team"], data["peer_id"])


func main_menu() -> void:
	multiplayer_srv.close_game()
	super.main_menu()


func _physics_process(_delta: float) -> void:
	super._physics_process(_delta)

	if _can_broadcast_moves():
		_update_camera_position.rpc(map.camera.get_position_state())


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _update_camera_position(camera_state: Array[float]) -> void:
	map.camera.restore_from_state(camera_state)


func select_tile(tile_position: Vector2i) -> void:
	lock_multicall += 1
	super.select_tile(tile_position)
	lock_multicall -= 1

	if _can_broadcast_moves() and lock_multicall == 0:
		_update_tile_select.rpc(tile_position)


func _reselect_tile(tile_position: Vector2i) -> void:
	lock_multicall += 1
	super.select_tile(tile_position)
	lock_multicall -= 1


@rpc("any_peer", "call_remote", "reliable")
func _update_tile_select(tile_position: Vector2i) -> void:
	select_tile(tile_position)


func _activate_production_ability(ability: ProductionAbility) -> void:
	super._activate_production_ability(ability)
	if _can_broadcast_moves():
		_notify_activate_production_ability.rpc(selected_tile.position, ability.index)


@rpc("any_peer", "call_remote", "reliable")
func _notify_activate_production_ability(tile_position: Vector2i, ability_index: int) -> void:
	for ability: ProductionAbility in map.model.get_tile(tile_position).building.tile.abilities:
		if ability.index == ability_index:
			_activate_production_ability(ability)
			return


func _activate_ability(ability: UnitAbility) -> void:
	super._activate_ability(ability)
	if _can_broadcast_moves():
		_notify_activate_ability.rpc(selected_tile.position, ability.index)


@rpc("any_peer", "call_remote", "reliable")
func _notify_activate_ability(tile_position: Vector2i, ability_index: int) -> void:
	var unit_tile: AbstractMapTile = map.model.get_tile(tile_position)
	for ability: UnitAbility in unit_tile.unit.tile.active_abilities:
		if ability.index == ability_index:
			ability.active_source_tile = unit_tile
			_activate_ability(ability)
			return


func cancel_ability() -> void:
	lock_multicall += 1
	super.cancel_ability()
	lock_multicall -= 1
	if _can_broadcast_moves() and lock_multicall == 0:
		_notify_cancel_ability.rpc()


@rpc("any_peer", "call_remote", "reliable")
func _notify_cancel_ability() -> void:
	cancel_ability()


func unselect_tile() -> void:
	lock_multicall += 1
	super.unselect_tile()
	lock_multicall -= 1
	if _can_broadcast_moves() and lock_multicall == 0:
		_notify_unselect_tile.rpc()


@rpc("any_peer", "call_remote", "reliable")
func _notify_unselect_tile() -> void:
	unselect_tile()


func _generate_collateral_damage(tile: AbstractMapTile) -> Dictionary[String, Variant]:
	if _can_broadcast_moves():
		var damage: Dictionary[String, Variant] = super._generate_collateral_damage(tile)
		_notify_collateral_damage.rpc(damage)

		return damage
	return {}


@rpc("any_peer", "call_remote", "reliable")
func _notify_collateral_damage(damage: Dictionary[String, Variant]) -> void:
	if damage["damage"] != null:
		collateral.apply_tile_damage(damage["damage"][0], damage["damage"][1], damage["damage"][2])
	for neighbour: Vector2i in damage["collateral"]:
		collateral.damage_terrain(map.model.get_tile(neighbour))


func end_turn() -> void:
	if ui.radial.is_visible():
		toggle_radial_menu()
	_end_turn()


func _end_turn() -> void:
	if _can_broadcast_moves():
		super._end_turn()
		_notify_end_turn.rpc()
	else:
		super._end_turn()


@rpc("any_peer", "call_remote", "reliable")
func _notify_end_turn() -> void:
	_end_turn()


func end_game(winner: String) -> void:
	super.end_game(winner)
	ui.summary.disable_restart()
	match_ended = true


@rpc("any_peer", "call_local", "reliable")
func _notify_player_reconnected() -> void:
	if all_players_loaded:
		if _can_broadcast_moves():
			if selected_tile != null:
				_update_tile_select.rpc_id(multiplayer.get_remote_sender_id(), selected_tile.position)
			if active_ability != null:
				if active_ability.TYPE == "production":
					_notify_activate_production_ability.rpc_id(multiplayer.get_remote_sender_id(), selected_tile.position, active_ability.index)
				else:
					_notify_activate_ability.rpc_id(multiplayer.get_remote_sender_id(), selected_tile.position, active_ability.index)
		return
	all_players_loaded = state.are_all_peers_present()
	_manage_cinematic_bars()
	_manage_ai_start()


func _timer_end_turn() -> void:
	if _can_broadcast_moves():
		_end_turn()


func _undo_unit_move() -> void:
	if _can_broadcast_moves():
		super._undo_unit_move()
		_notify_end_turn.rpc()


@rpc("any_peer", "call_remote", "reliable")
func _notify_undo_unit_move() -> void:
	super._undo_unit_move()
