class_name GameBoard
extends Node3D


const RETALIATION_DELAY: float = 0.1


@onready var map: GameMap = $"map"
@onready var ui: GameBoardUI = $"ui"

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"
@onready var settings: GameSettings = $"/root/Settings"
@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var saves_manager: SavesManagerClass = $"/root/SavesManager"

var state: GameState = GameState.new()
var radial_abilities: AbilitiesRadial = AbilitiesRadial.new()
var abilities: AbilitiesManager = AbilitiesManager.new(self)
var events: EventsManager = EventsManager.new()
var observers: ObserversManager = ObserversManager.new(self)
var scripting: ScriptingManager = ScriptingManager.new()
var ai: AIManager = AIManager.new(self)
var collateral: CollateralManager = CollateralManager.new(self)


var selected_tile: AbstractMapTile = null
var active_ability: UnitAbility = null
var last_hover_tile: AbstractMapTile = null
@onready var selected_tile_marker: Node3D = $"marker_anchor/tile_marker"
@onready var movement_markers: MovementMarkers = $"marker_anchor/movement_markers"
@onready var interaction_markers: InteractionMarkers = $"marker_anchor/interaction_markers"
@onready var path_markers: PathMarkers = $"marker_anchor/path_markers"
@onready var ability_markers: AbilityMarkers = $"marker_anchor/ability_markers"
@onready var explosion_anchor: Node3D = $"marker_anchor"
@onready var explosion: ExplosionFx = $"marker_anchor/explosion"

var explosion_template: PackedScene = preload("res://scenes/fx/explosion.tscn")
var projectile_template: PackedScene = preload("res://scenes/fx/projectile.tscn")

var ending_turn_in_progress: bool = false
var ending_turn_multiplier: int = 1
var initial_hq_cam_skipped: bool = false
var mouse_click_position: Vector2 = Vector2(-1, -1)

var last_unit_move: Dictionary[String, Variant] = {}


func _ready() -> void:
	set_up_ui()
	set_up_map()
	set_up_board()
	_ready_start()


func _ready_start() -> void:
	if match_setup.restore_save_id == null or match_setup.restore_save_id == "":
		match_setup.store_setup()
		start_turn()
	else:
		restore_saved_state()


func _input(event: InputEvent) -> void:
	if not get_window().has_focus():
		return

	if not ui.is_panel_open():
		if _can_current_player_perform_actions():
			if event.is_action_pressed("ui_accept"):
				select_tile(map.tile_box_position)

			if event.is_action_pressed("ui_cancel"):
				if event is InputEventMouseButton:
					mouse_click_position = event.position

			if event.is_action_released("ui_cancel"):
				if (mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD) or not event is InputEventMouseButton:
					unselect_action()
				mouse_click_position = Vector2(-1, -1)

			if event.is_action_pressed("end_turn"):
				start_ending_turn()
			elif event.is_action_released("end_turn"):
				abort_ending_turn()

			if event.is_action_pressed("mouse_click"):
				mouse_click_position = event.position

			if event.is_action_released("mouse_click"):
				if mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD:
					select_tile(map.tile_box_position)
				mouse_click_position = Vector2(-1, -1)

			if event.is_action_pressed("game_context"):
				audio.play("menu_click")
				open_context_panel()

			if event.is_action_pressed("undo_move"):
				audio.play("menu_click")
				_undo_unit_move()

			if OS.is_debug_build():
				if event.is_action_pressed("cheat_capture"):
					audio.play("menu_click")
					cheat_capture()
				if event.is_action_pressed("cheat_kill"):
					audio.play("menu_click")
					cheat_kill()
				if event.is_action_pressed("cheat_level_up"):
					audio.play("menu_click")
					cheat_level_up()

		if event.is_action_pressed("editor_menu"):
			audio.play("menu_click")
			toggle_radial_menu()
	else:
		if ui.radial.is_visible() and not ui.is_popup_open():
			if event.is_action_pressed("ui_cancel"):
				audio.play("menu_back")
				toggle_radial_menu()

			if event.is_action_pressed("editor_menu"):
				audio.play("menu_click")
				toggle_radial_menu()

		if ui.unit_stats.is_visible():
			if event.is_action_pressed("ui_cancel") or event.is_action_pressed("editor_menu") or event.is_action_pressed("game_context"):
				close_context_panel()
		if ui.end_turn_confirm.is_visible():
			if event.is_action_pressed("ui_cancel"):
				close_end_turn_confirm_panel()


func _can_current_player_perform_actions() -> bool:
	return not state.is_current_player_ai()


func _physics_process(_delta: float) -> void:
	hover_tile()


func hover_tile() -> void:
	if not _can_current_player_perform_actions():
		return

	if not ui.is_panel_open():
		var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)

		if tile != last_hover_tile or true:
			last_hover_tile = tile

			update_tile_highlight(tile)

			path_markers.reset()
			if should_draw_move_path(tile):
				var path: Array[String] = movement_markers.get_path_to_tile(tile)
				path_markers.draw_path(path)


func set_up_ui() -> void:
	ui.settings_panel.bind_board_menu(self)
	ui.hover_menu.board = self
	ui.unit_stats.board = self
	ui.end_turn_confirm.board = self
	ui.summary.board = self
	ui.radial.close_requested.connect(toggle_radial_menu)

	ui.edge_pan_left.mouse_entered.connect(map.camera._on_edge_pan.bind([1, null]))
	ui.edge_pan_left.mouse_exited.connect(map.camera._on_edge_pan.bind([0, null]))

	ui.edge_pan_right.mouse_entered.connect(map.camera._on_edge_pan.bind([-1, null]))
	ui.edge_pan_right.mouse_exited.connect(map.camera._on_edge_pan.bind([0, null]))

	ui.edge_pan_top.mouse_entered.connect(map.camera._on_edge_pan.bind([null, 1]))
	ui.edge_pan_top.mouse_exited.connect(map.camera._on_edge_pan.bind([null, 0]))

	ui.edge_pan_bottom.mouse_entered.connect(map.camera._on_edge_pan.bind([null, -1]))
	ui.edge_pan_bottom.mouse_exited.connect(map.camera._on_edge_pan.bind([null, 0]))

	ui.turn_timer.turn_timeout.connect(_timer_end_turn)


func set_up_map() -> void:
	map.builder.enable_health = true
	if match_setup.campaign_name != null:
		load_campaign_map()
	else:
		load_skirmish_map()
	map.hide_invisible_tiles()


func set_up_board() -> void:
	ui.objectives.clear()
	scripting.ingest_scripts(self, map.model.scripts)
	start_music_track()

	var index: int = 0
	for player_setup: Dictionary[String, Variant] in match_setup.setup:
		if player_setup["side"] != map.templates.PLAYER_NEUTRAL:
			_add_player_to_state(Dict.map_variant(player_setup))
			state.add_player_ap(index, player_setup["ap"])

			state.set_player_team(player_setup["side"], state.get_player_team(player_setup["side"]))

			var units: Array[BaseUnit] = map.model.get_player_units(player_setup["side"])
			for unit: BaseUnit in units:
				unit.team = state.get_player_team(player_setup["side"])

			var buildings: Array[BaseBuilding] = map.model.get_player_buildings(player_setup["side"])
			for building: BaseBuilding in buildings:
				building.team = state.get_player_team(player_setup["side"])

			index += 1
	state.register_heroes(map.model)


func _add_player_to_state(data: Dictionary[String, Variant]) -> void:
	state.add_player(data["type"], data["side"], data["alive"], data["team"])


func start_music_track() -> void:
	var tracks: int = 6

	if map.model.metadata.has("track"):
		audio.track(map.model.metadata["track"])
	else:
		audio.track("soundtrack_" + str((randi() % tracks) + 1))


func check_end_turn() -> void:
	if state.has_player_moved:
		end_turn()
	else:
		show_end_turn_confirm_panel()


func end_turn() -> void:
	if not state.is_current_player_ai():
		perform_autosave()

	if ui.radial.is_visible():
		toggle_radial_menu()
	_end_turn()


func _end_turn() -> void:
	unselect_tile()
	state.switch_to_next_player()
	ui.reset_timer()
	call_deferred("start_turn")


func start_turn() -> void:
	if match_setup.turn_limit > 0 and state.turn > match_setup.turn_limit:
		end_game("none")
		return
	update_for_current_player()

	await _manage_cinematic_bars()

	if _should_perform_hq_cam():
		if _move_camera_to_hq():
			await get_tree().create_timer(1).timeout

	replenish_unit_actions()
	gain_building_ap()
	ui.update_resource_value(state.get_current_ap())
	ui.flash_start_end_card(state.get_current_side(), state.turn)

	_manage_ai_start()
	_manage_turn_timer()

	events.emit_turn_started(state.turn, state.current_player)


func _manage_cinematic_bars() -> void:
	if state.is_current_player_ai():
		if not ui.cinematic_bars.is_extended:
			ui.show_cinematic_bars()
			await get_tree().create_timer(0.25).timeout
	else:
		if ui.cinematic_bars.is_extended:
			ui.hide_cinematic_bars()


func _manage_ai_start() -> void:
	if state.is_current_player_ai():
		map.camera.ai_operated = true
		map.hide_tile_box()
		ai.run()
	else:
		map.camera.ai_operated = false
		map.show_tile_box()


func _manage_turn_timer() -> void:
	if not state.is_current_player_ai() and match_setup.time_limit > 0:
		ui.start_turn_timer(match_setup.time_limit)


func select_tile(tile_position: Vector2i) -> void:
	if map.camera.camera_in_transit or map.camera.script_operated:
		return

	if ui.hover_menu.hover_stack > 0:
		return

	var tile: AbstractMapTile = map.model.get_tile(tile_position)
	if tile == null:
		return

	var current_player: Dictionary[String, Variant] = state.get_current_player()
	var open_unit_abilities: bool = false

	if active_ability != null:
		if ability_markers.marker_exists(tile_position) or state.is_current_player_ai():
			set_last_unit_move({})
			execute_active_ability(tile)
		else:
			unselect_tile()

	elif tile.is_selectable(current_player["side"]):
		if selected_tile == tile:
			open_unit_abilities = true
		selected_tile = tile
		show_contextual_select(open_unit_abilities)

	elif selected_tile != null:
		if selected_tile.unit.is_present():
			if can_move_to_tile(tile):
				set_last_unit_move({})
				move_unit(selected_tile, tile)
				selected_tile = tile
				show_contextual_select()

			elif selected_tile.is_neighbour(tile) && tile.can_unit_interact(selected_tile.unit.tile) && state.can_current_player_afford(1):
				set_last_unit_move({})
				handle_interaction(tile)

			else:
				unselect_tile()

		else:
			unselect_tile()

	hover_tile()

	if selected_tile != null and not state.is_current_player_ai():
		audio.play("map_click")


func unselect_action() -> void:
	if active_ability != null:
		cancel_ability()
	else:
		unselect_tile()


func unselect_tile() -> void:
	selected_tile = null
	reset_unit_markers()
	cancel_ability()
	selected_tile_marker.hide()


func refresh_tile_selection() -> void:
	if selected_tile != null:
		var selected_position: Vector2i = selected_tile.position
		unselect_tile()
		call_deferred("_reselect_tile", selected_position)


func _reselect_tile(tile_position: Vector2i) -> void:
	select_tile(tile_position)


func reset_unit_markers() -> void:
	movement_markers.reset()
	interaction_markers.reset()
	path_markers.reset()


func cancel_ability() -> void:
	active_ability = null
	ability_markers.reset()
	refresh_tile_selection()


func load_skirmish_map() -> void:
	map.loader.load_map_file(match_setup.map_name)


func load_campaign_map() -> void:
	map.loader.load_campaign_map(match_setup.campaign_name, match_setup.mission_no)
	match_setup.campaign_win = true


func update_for_current_player() -> void:
	var current_player: Dictionary[String, Variant] = state.get_current_player()
	map.set_tile_box_side(current_player["side"])


func toggle_radial_menu(context_object: Object = null) -> void:
	if map.camera.script_operated:
		return

	if radial_abilities.is_object_without_abilities(self, context_object):
		return

	if not ui.is_radial_open():
		setup_radial_menu(context_object)
	else:
		map.camera.force_stick_reset()
		ui.hide_objectives()

	# this might look odd, but is_visible does not change until the next frame after show/hide
	if not map.camera.ai_operated:
		if ui.radial.is_visible() and not state.is_current_player_ai():
			map.camera.paused = false
		elif not ui.radial.is_visible():
			map.camera.paused = true

	if ui.radial.is_visible():
		ai._ai_paused = false
	elif not ui.radial.is_visible():
		ai._ai_paused = true

	ui.toggle_radial()

	if _can_current_player_perform_actions():
		map.tile_box.set_visible(not map.tile_box.is_visible())


func setup_radial_menu(context_object: Object = null) -> void:
	ui.radial.clear_fields()
	if context_object == null:
		ui.radial.set_field(ui.icons.back.instantiate(), "TR_RES_MISS", 0, self, "_restart_board")
		ui.radial.set_field(ui.icons.disk.instantiate(), "TR_SAVE_LOAD", 2, self, "open_saves")
		if state.is_current_player_ai():
			ui.radial.set_field_disabled(2, "X")
		else:
			ui.radial.clear_field_disabled(2)
		ui.radial.set_field(ui.icons.quit.instantiate(), "TR_MAIN_MENU", 4, self, "main_menu")
		ui.radial.set_field(ui.icons.cross.instantiate(), "TR_CLOSE", 6, self, "toggle_radial_menu")
		ui.radial.set_field(ui.icons.cog.instantiate(), "TR_SETTINGS", 7, self, "open_settings")
		ui.show_objectives()
	else:
		_setup_radial_menu_with_abilities(context_object)


func _setup_radial_menu_with_abilities(context_object: Object) -> void:
	radial_abilities.fill_radial_with_abilities(self, ui.radial, context_object)


func place_selection_marker() -> void:
	selected_tile_marker.show()
	var new_position: Vector3 = selected_tile_marker.get_position()
	var placement: Vector3 = map.map_to_local(selected_tile.position)
	placement.y = new_position.y
	selected_tile_marker.set_position(placement)


func show_unit_movement_markers() -> void:
	movement_markers.show_unit_movement_markers_for_tile(selected_tile, state.get_current_ap())


func show_unit_interaction_markers() -> void:
	interaction_markers.show_interaction_markers_for_tile(selected_tile, state.get_current_ap())


func show_contextual_select(open_unit_abilities: bool = false) -> void:
	place_selection_marker()
	movement_markers.reset()
	interaction_markers.reset()
	path_markers.reset()

	if selected_tile.unit.is_present():
		show_unit_movement_markers()
		show_unit_interaction_markers()
	_show_contextual_select_radial(open_unit_abilities)


func _show_contextual_select_radial(open_unit_abilities: bool) -> void:
	if selected_tile.unit.is_present():
		if open_unit_abilities and selected_tile.unit.tile.has_active_ability():
			toggle_radial_menu(selected_tile.unit.tile)
	if selected_tile.building.is_present():
		toggle_radial_menu(selected_tile.building.tile)


func move_unit(source_tile: AbstractMapTile, destination_tile: AbstractMapTile) -> void:
	var move_cost: int = movement_markers.get_tile_cost(destination_tile)
	if not state.is_current_player_ai():
		set_last_unit_move({
			"source": source_tile,
			"destination": destination_tile,
			"cost": move_cost
		})
	else:
		set_last_unit_move({})
	destination_tile.unit.set_tile(source_tile.unit.tile)
	source_tile.unit.release()
	use_current_player_ap(move_cost)
	destination_tile.unit.tile.use_move(move_cost)

	reset_unit_position(source_tile, destination_tile.unit.tile)
	update_unit_position(destination_tile)

	events.emit_unit_moved(destination_tile.unit.tile, source_tile, destination_tile)


func update_unit_position(tile: AbstractMapTile) -> void:
	var path: Array[String] = movement_markers.get_path_to_tile(tile)
	var movement_path: Array[String] = path_markers.convert_path_to_directions(path)
	var unit: BaseUnit = tile.unit.tile

	unit.animate_path(movement_path)


func reset_unit_position(tile: AbstractMapTile, unit: BaseUnit) -> void:
	unit.stop_animations()
	var world_position: Vector3 = map.map_to_local(tile.position)
	var old_position: Vector3 = unit.get_position()
	world_position.y = old_position.y
	unit.set_position(world_position)


func can_move_to_tile(tile: AbstractMapTile) -> bool:
	var move_cost: int = movement_markers.get_tile_cost(tile)
	if move_cost != null and move_cost > 0 and tile.can_acommodate_unit(selected_tile.unit.tile):
		return true
	return false


func should_draw_move_path(tile: AbstractMapTile) -> bool:
	if selected_tile != null:
		if selected_tile.unit.is_present():
			if can_move_to_tile(tile):
				return true
	return false


func handle_interaction(tile: AbstractMapTile) -> void:
	if selected_tile != null:
		if selected_tile.unit.is_present():
			if tile.unit.is_present():
				battle(selected_tile, tile)
				use_current_player_ap(1)
				if selected_tile != null && selected_tile.unit.is_present():
					show_contextual_select()
			if tile.building.is_present():
				capture(selected_tile, tile)
				use_current_player_ap(1)
				if selected_tile != null && selected_tile.unit.is_present():
					show_contextual_select()


func battle(attacker_tile: AbstractMapTile, defender_tile: AbstractMapTile) -> void:
	var attacker: BaseUnit = attacker_tile.unit.tile
	var defender: BaseUnit = defender_tile.unit.tile

	attacker.use_move(1)
	attacker.use_attack()

	reset_unit_position(attacker_tile, attacker)

	attacker.rotate_unit_to_direction(attacker_tile.get_direction_to_neighbour(defender_tile))

	defender.receive_damage(attacker.get_attack())
	attacker.sfx_effect("attack")
	attacker.sfx_effect("hit")

	if defender.is_alive():
		defender.show_explosion()

		if defender.can_attack(attacker) && defender.has_moves():
			defender.use_all_moves()
			attacker.receive_damage(defender.get_attack())
			await get_tree().create_timer(RETALIATION_DELAY).timeout
			defender.rotate_unit_to_direction(defender_tile.get_direction_to_neighbour(attacker_tile))

			defender.sfx_effect("attack")
			defender.sfx_effect("hit")

			if attacker.is_alive():
				attacker.show_explosion()
				events.emit_unit_attacked(defender, attacker)
			else:
				var attacker_id: int = attacker.get_instance_id()
				var attacker_type: String = attacker.template_name
				var attacker_side: String = attacker.side

				unselect_tile()
				destroy_unit_on_tile(attacker_tile)
				events.emit_unit_destroyed(defender, attacker_id, attacker_type, attacker_side)

		events.emit_unit_attacked(attacker, defender)
	else:
		var defender_id: int = defender.get_instance_id()
		var defender_type: String = defender.template_name
		var defender_side: String = defender.side

		destroy_unit_on_tile(defender_tile)
		events.emit_unit_destroyed(attacker, defender_id, defender_type, defender_side)


func destroy_unit_on_tile(tile: AbstractMapTile, skip_explosion: bool = false) -> void:
	if tile.unit.tile.unit_class == "hero":
		state.clear_hero_for_side(tile.unit.tile.side, tile.unit.tile)

	if not skip_explosion:
		explode_a_tile(tile, true)
		_generate_collateral_damage(tile)
		if settings.get_option("cam_shake"):
			map.camera.shake()
	tile.unit.clear()


func _generate_collateral_damage(tile: AbstractMapTile) -> Dictionary[String, Variant]:
	return {
		"collateral": collateral.generate_collateral(tile),
		"damage": collateral.damage_tile(tile)
	}


func explode_a_tile(tile: AbstractMapTile, grab_sfx: bool = false) -> void:
	var new_explosion: ExplosionFx = _spawn_temporary_explosion_instance_on_tile(tile, 0.5)
	new_explosion.explode()
	if grab_sfx:
		new_explosion.grab_sfx_effect(tile.unit.tile)


func smoke_a_tile(tile: AbstractMapTile) -> void:
	var new_explosion: ExplosionFx = _spawn_temporary_explosion_instance_on_tile(tile, 0.5)
	new_explosion.puff_some_smoke()


func bless_a_tile(tile: AbstractMapTile) -> void:
	var new_explosion: ExplosionFx = _spawn_temporary_explosion_instance_on_tile(tile, 1.0)
	new_explosion.rain_bless()


func heal_a_tile(tile: AbstractMapTile) -> void:
	var new_explosion: ExplosionFx = _spawn_temporary_explosion_instance_on_tile(tile, 1.0)
	new_explosion.rain_heal()


func _spawn_temporary_explosion_instance_on_tile(tile: AbstractMapTile, free_delay: float = 1.5) -> ExplosionFx:
	var explosion_position: Vector3 = map.map_to_local(tile.position)
	var new_explosion: ExplosionFx = explosion_template.instantiate()
	explosion_anchor.add_child(new_explosion)
	new_explosion.set_position(Vector3(explosion_position.x, 0, explosion_position.z))
	destroy_explosion_with_delay(new_explosion, free_delay)

	return new_explosion


func capture(attacker_tile: AbstractMapTile, building_tile: AbstractMapTile) -> void:
	var attacker: BaseUnit = attacker_tile.unit.tile
	var building: BaseBuilding = building_tile.building.tile

	var old_side: String = building.side

	attacker.use_all_moves()
	map.builder.set_building_side(building_tile.position, attacker.side, attacker.team)
	smoke_a_tile(building_tile)
	building.sfx_effect("capture")

	if building.require_crew and not abilities.can_intimidate_crew(attacker):
		await get_tree().create_timer(RETALIATION_DELAY).timeout
		smoke_a_tile(attacker_tile)
		attacker_tile.unit.clear()
		unselect_tile()

	events.emit_building_captured(building, old_side, attacker.side)


func cheat_capture() -> void:
	if not OS.is_debug_build():
		print("Not a debug build")
		return

	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)

	if not tile.building.is_present():
		print("No building found")
		return

	var building: BaseBuilding = tile.building.tile
	var old_side: String = building.side

	map.builder.set_building_side(tile.position, state.get_current_side(), state.get_current_team())
	smoke_a_tile(tile)
	building.sfx_effect("capture")
	events.emit_building_captured(building, old_side, state.get_current_side())


func cheat_kill() -> void:
	if not OS.is_debug_build():
		print("Not a debug build")
		return

	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)

	if not tile.unit.is_present():
		print("No unit found")
		return

	var unit: BaseUnit = tile.unit.tile
	var unit_id: int = unit.get_instance_id()
	var unit_type: String = unit.template_name
	var unit_side: String = unit.side

	destroy_unit_on_tile(tile)
	events.emit_unit_destroyed(null, unit_id, unit_type, unit_side)


func cheat_level_up() -> void:
	if not OS.is_debug_build():
		print("Not a debug build")
		return

	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)

	if not tile.unit.is_present():
		print("No unit found")
		return

	tile.unit.tile.level_up()


func activate_production_ability(args: Array) -> void:
	toggle_radial_menu()
	_activate_production_ability(args[0])


func _activate_production_ability(ability: ProductionAbility) -> void:
	var cost: int = ability.get_cost()
	cost = abilities.get_modified_cost(cost, ability.template_name, ability.source)

	if state.can_current_player_afford(cost):
		active_ability = ability
		if selected_tile != null:
			ability_markers.show_ability_markers_for_tile(ability, selected_tile)


func activate_ability(args: Array[UnitAbility]) -> void:
	var ability: UnitAbility = args[0]
	if state.can_current_player_afford(ability.get_cost()) and not ability.is_on_cooldown():
		toggle_radial_menu()
		_activate_ability(ability)


func _activate_ability(ability: UnitAbility) -> void:
	reset_unit_markers()
	active_ability = ability
	if selected_tile != null:
		ability_markers.show_ability_markers_for_tile(ability, selected_tile)
		ability.active_source_tile = selected_tile


func execute_active_ability(tile: AbstractMapTile) -> void:
	abilities.execute_ability(active_ability, tile)
	cancel_ability()


func remove_unit_hightlights() -> void:
	var current_player: Dictionary[String, Variant] = state.get_current_player()
	var units: Array[BaseUnit] = map.model.get_player_units(current_player["side"])

	for unit: BaseUnit in units:
		unit.remove_highlight()


func replenish_unit_actions() -> void:
	var current_player: Dictionary[String, Variant] = state.get_current_player()
	var units: Array[BaseUnit] = map.model.get_player_units(current_player["side"])

	for unit: BaseUnit in units:
		unit.clear_modifiers()
		abilities.apply_passive_modifiers(unit)
		unit.replenish_moves()
		unit.ability_cd_tick_down()
		unit.team = state.get_player_team(current_player["side"])


func gain_building_ap() -> void:
	var ap_sum: int = 0
	var current_player: Dictionary[String, Variant] = state.get_current_player()
	var buildings: Array[BaseBuilding] = map.model.get_player_buildings(current_player["side"])

	for building: BaseBuilding in buildings:
		ap_sum += abilities.get_modified_ap_gain(building.ap_gain, building)
		if building.ap_gain > 0:
			building.animate_coin()

		building.team = state.get_player_team(current_player["side"])

	add_current_player_ap(ap_sum)


func add_current_player_ap(ap_sum: int) -> void:
	state.add_current_player_ap(ap_sum)
	ui.update_resource_value(state.get_current_ap())


func use_current_player_ap(value: int) -> void:
	state.use_current_player_ap(value)
	ui.update_resource_value(state.get_current_ap())
	if state.get_current_ap() == 0 and settings.get_option("notify_ap_spent") and not state.is_current_player_ai():
		ui.ap_depleted.flash()


func update_tile_highlight(tile: AbstractMapTile) -> void:
	if not tile.building.is_present() and not tile.unit.is_present():
		ui.clear_tile_highlight()
		return

	if not _can_current_player_perform_actions() or map.camera.ai_operated:
		return

	var template_name: String
	var new_side: String
	var material_type: String = map.templates.MATERIAL_NORMAL

	if tile.building.is_present():
		template_name = tile.building.tile.template_name
		new_side = tile.building.tile.side
	if tile.unit.is_present():
		if tile.unit.tile.uses_metallic_material:
			material_type = map.templates.MATERIAL_METALLIC
		template_name = tile.unit.tile.template_name
		new_side = tile.unit.tile.side

	var new_tile: GameMapTile = map.templates.get_template(template_name)
	new_tile.set_side_material(map.templates.get_side_material(new_side, material_type))

	ui.update_tile_highlight(new_tile)

	if tile.building.is_present():
		var ap_gain: int = tile.building.tile.ap_gain
		ap_gain = abilities.get_modified_ap_gain(ap_gain, tile.building.tile)
		ui.update_tile_highlight_building_panel(ap_gain)
	if tile.unit.is_present():
		ui.update_tile_highlight_unit_panel(tile.unit.tile, self)


func open_context_panel() -> void:
	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)
	_open_context_panel_for_tile(tile)


func _open_context_panel_for_tile(tile: AbstractMapTile) -> void:
	if tile != null:
		if not tile.unit.is_present():
			return

		var template_name: String
		var new_side: String
		var material_type: String = map.templates.MATERIAL_NORMAL

		if tile.unit.tile.uses_metallic_material:
			material_type = map.templates.MATERIAL_METALLIC
		template_name = tile.unit.tile.template_name
		new_side = tile.unit.tile.side

		var tile_preview: GameMapTile = map.templates.get_template(template_name)
		tile_preview.set_side_material(map.templates.get_side_material(new_side, material_type))

		ui.show_unit_stats(tile.unit.tile, tile_preview, self)
		map.camera.paused = true


func _open_context_panel_for_active_tile() -> void:
	if selected_tile != null:
		_open_context_panel_for_tile(selected_tile)


func close_context_panel() -> void:
	audio.play("menu_back")
	ui.hide_unit_stats()
	map.camera.paused = false


func show_end_turn_confirm_panel() -> void:
	map.camera.paused = true
	ui.end_turn_confirm.show_panel()


func close_end_turn_confirm_panel() -> void:
	map.camera.paused = false
	ui.end_turn_confirm.hide()


func end_game(winner: String) -> void:
	map.camera.paused = true
	ai.abort()
	ui.hide_resource()
	ui.clear_tile_highlight()
	map.tile_box.hide()
	_signal_winner(winner)
	ui.show_summary(winner)


func start_ending_turn() -> void:
	var step_delay: float = 0.1
	var step_value: int = 2
	var step_max: int = 30
	ending_turn_in_progress = true
	ui.show_end_turn()

	ending_turn_multiplier = 1
	var ending_multiplier_setting: String = settings.get_option("end_turn_speed")
	if ending_multiplier_setting == "x2":
		ending_turn_multiplier = 2
	if ending_multiplier_setting == "x4":
		ending_turn_multiplier = 4

	var index: int = 0

	while index * step_value <= step_max and ending_turn_in_progress:
		ui.update_end_turn_progress(index * step_value)
		await get_tree().create_timer(step_delay).timeout
		index += ending_turn_multiplier

	if ending_turn_in_progress:
		abort_ending_turn()
		call_deferred("check_end_turn")


func abort_ending_turn() -> void:
	ending_turn_in_progress = false
	ui.hide_end_turn()


func main_menu() -> void:
	ai.abort()
	switcher.main_menu()


func destroy_explosion_with_delay(explosion_object: ExplosionFx, delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	explosion_object.queue_free()


func _signal_winner(winning_side: String) -> void:
	if match_setup.campaign_win and state.is_player_human(winning_side):
		campaign.update_campaign_progress(match_setup.campaign_name, match_setup.mission_no)
		match_setup.has_won = true


func shoot_projectile(source_tile: AbstractMapTile, destination_tile: AbstractMapTile, tween_time: float = 0.5) -> void:
	var new_projectile: ProjectileFx = _spawn_temporary_projectile_instance_on_tile(source_tile)
	var tile_position: Vector3 = map.map_to_local(destination_tile.position)
	new_projectile.shoot_at_position(Vector3(tile_position.x, 0, tile_position.z), tween_time)


func lob_projectile(source_tile: AbstractMapTile, destination_tile: AbstractMapTile, tween_time: float = 0.5) -> void:
	var new_projectile: ProjectileFx = _spawn_temporary_projectile_instance_on_tile(source_tile)
	var tile_position: Vector3 = map.map_to_local(destination_tile.position)
	new_projectile.lob_at_position(Vector3(tile_position.x, 0, tile_position.z), tween_time)


func _spawn_temporary_projectile_instance_on_tile(tile: AbstractMapTile) -> ProjectileFx:
	var tile_position: Vector3 = map.map_to_local(tile.position)
	var new_projectile: ProjectileFx = projectile_template.instantiate()
	explosion_anchor.add_child(new_projectile)
	new_projectile.set_position(Vector3(tile_position.x, 0, tile_position.z))

	return new_projectile


func _move_camera_to_hq() -> bool:
	var hq_position: Vector2i = map.model.get_player_bunker_position(state.get_current_side())

	if hq_position != Vector2i(-1, -1):
		map.move_camera_to_position(hq_position)
		return true

	return false


func _should_perform_hq_cam() -> bool:
	if not state.is_current_player_ai() and settings.get_option("hq_cam"):
		if map.model.metadata.has("skip_initial_hq_cam") and not initial_hq_cam_skipped:
			initial_hq_cam_skipped = true
			return false
		return true
	return false


func _restart_board() -> void:
	if match_setup.restore_save_id != "":
		match_setup.restore_save_id = ""
		match_setup.restore_setup()
	match_setup.has_won = false
	switcher.board()
	audio.play("menu_click")


func open_saves() -> void:
	if state.is_current_player_ai():
		return
	ui.saves.board = self
	ui.hide_radial()
	ui.hide_objectives()
	ui.show_saves()

	ui.saves.bind_cancel(self, "close_saves")


func close_saves() -> void:
	ui.hide_saves()
	map.camera.paused = false
	ai._ai_paused = false

	if not state.is_current_player_ai():
		map.tile_box.set_visible(true)


func restore_saved_state() -> void:
	var save_data: Dictionary[String, Variant] = saves_manager.get_save_data(match_setup.restore_save_id)
	_restore_saved_state(save_data)


func _restore_saved_state(save_data: Dictionary[String, Variant]) -> void:
	# restore basic state elements
	state.turn = save_data["turn"]
	state.current_player = save_data["active_player"]
	map.camera.restore_from_state(Dict.arr_float(save_data["camera"]))
	ui.objectives.restore_from_state(Dict.arr_str(save_data["objectives"]))
	if save_data.has("player_moved"):
		state.has_player_moved = save_data["player_moved"]
	if save_data.has("turn_limit"):
		match_setup.turn_limit = int(save_data["turn_limit"])
	if save_data.has("time_limit"):
		match_setup.time_limit = int(save_data["time_limit"])

	# restore tiles state
	map.model.wipe_all_units()
	for tile_key: String in save_data["tiles"].keys():
		map.builder.rebuild_tile(tile_key, Dict.map_variant(save_data["tiles"][tile_key]))
	map.hide_invisible_tiles()
	state.register_heroes(map.model)

	# restore triggers
	scripting.restore_from_state(Dict.map_variant(save_data["triggers"]))

	# resume turn after state is loaded
	update_for_current_player()

	ui.update_resource_value(state.get_current_ap())
	ui.flash_start_end_card(state.get_current_side(), state.turn)

	map.camera.ai_operated = false
	map.show_tile_box()


func perform_autosave() -> void:
	ui.saves.board = self
	ui.saves.perform_autosave()


func open_settings() -> void:
	ui.hide_radial()
	ui.hide_objectives()
	ui.show_settings()


func close_settings() -> void:
	ui.hide_settings()
	map.camera.paused = false
	ai._ai_paused = false

	if not state.is_current_player_ai():
		map.tile_box.set_visible(true)


func _timer_end_turn() -> void:
	end_turn()


func set_last_unit_move(move: Dictionary[String, Variant]) -> void:
	last_unit_move = move


func _undo_unit_move() -> void:
	if not last_unit_move.is_empty():
		var source_tile: AbstractMapTile = last_unit_move["destination"]
		var destination_tile: AbstractMapTile = last_unit_move["source"]
		var move_cost: int = last_unit_move["cost"]
		destination_tile.unit.set_tile(source_tile.unit.tile)
		source_tile.unit.release()
		state.add_current_player_ap(move_cost)
		ui.update_resource_value(state.get_current_ap())
		destination_tile.unit.tile.restore_move(move_cost)
		reset_unit_position(destination_tile, destination_tile.unit.tile)
		unselect_tile()
		set_last_unit_move({})
