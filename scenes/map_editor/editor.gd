class_name MapEditor
extends Node3D

const AUTOSAVE_FILE: String = "__autosave__"


@onready var map: GameMap = $"map"
@onready var ui: MapEditorUI = $"ui"
@onready var map_list_service: GlobalMapManager = $"/root/MapManager"
@onready var online_service: OnlineService = $"/root/Online"

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"


var rotations: TileSelectionRotations = preload("res://scenes/map_editor/rotations.gd").new()
var radial_abilities: AbilitiesRadial = preload("res://scenes/board/logic/radial_abilities.gd").new()

var tile_rotation: int = 0
var selected_tile: String = "ground_grass"
var selected_class: String = "ground"
var mouse_click_position: Vector2 = Vector2(-1, -1)

var current_map_name: String = ""

const HISTORY_MAX_SIZE: int = 50
var actions_history: Array[Dictionary] = []

var picker_context: Dictionary[String, Variant] = {}

func _ready() -> void:
	rotations.build_rotations(map.templates)
	select_tile(map.templates.GROUND_GRASS, map.builder.CLASS_GROUND)
	map.loader.load_map_file(AUTOSAVE_FILE)
	ui.load_minimap(AUTOSAVE_FILE)
	_load_map_settings()
	setup_radial_menu()
	ui.story.editor = self
	map.builder.editor = self
	map.tiles_frames_anchor.show()

	ui.radial.close_requested.connect(toggle_radial_menu)

	ui.edge_pan_left.mouse_entered.connect(map.camera._on_edge_pan.bind([1, null]))
	ui.edge_pan_left.mouse_exited.connect(map.camera._on_edge_pan.bind([0, null]))

	ui.edge_pan_right.mouse_entered.connect(map.camera._on_edge_pan.bind([-1, null]))
	ui.edge_pan_right.mouse_exited.connect(map.camera._on_edge_pan.bind([0, null]))

	ui.edge_pan_top.mouse_entered.connect(map.camera._on_edge_pan.bind([null, 1]))
	ui.edge_pan_top.mouse_exited.connect(map.camera._on_edge_pan.bind([null, 0]))

	ui.edge_pan_bottom.mouse_entered.connect(map.camera._on_edge_pan.bind([null, -1]))
	ui.edge_pan_bottom.mouse_exited.connect(map.camera._on_edge_pan.bind([null, 0]))

	ui.story.picker_requested.connect(_on_picker_requested)


func _physics_process(_delta: float) -> void:
	update_ui_position()


func update_ui_position() -> void:
	ui.update_position(map.tile_box_position.x, map.tile_box_position.y)


func _input(event: InputEvent) -> void:
	if not get_window().has_focus():
		return

	if not ui.is_panel_open():
		if picker_context.is_empty():
			_input_tile_edit(event)
		else:
			_input_picker(event)
	else:
		_input_menu(event)


func _input_tile_edit(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		place_tile()
		audio.play("menu_click")

	if event.is_action_pressed("mouse_click"):
		mouse_click_position = event.position
	if event.is_action_released("mouse_click"):
		if mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD:
			audio.play("menu_click")
			place_tile()
		mouse_click_position = Vector2(-1, -1)

	if event.is_action_pressed("editor_clear"):
		clear_tile()
		audio.play("menu_click")

	if event.is_action_pressed("editor_next_alternative"):
		next_alternative()
		audio.play("menu_click")

	if event.is_action_pressed("ui_left"):
		switch_to_prev_tile()
		audio.play("menu_click")

	if event.is_action_pressed("ui_right"):
		switch_to_next_tile()
		audio.play("menu_click")

	if event.is_action_pressed("ui_up"):
		switch_to_next_type()
		audio.play("menu_click")

	if event.is_action_pressed("ui_down"):
		switch_to_prev_type()
		audio.play("menu_click")

	if event.is_action_pressed("rotate_cw"):
		rotate_cw()
		refresh_tile()
		audio.play("menu_click")

	if event.is_action_pressed("rotate_ccw"):
		rotate_ccw()
		refresh_tile()
		audio.play("menu_click")

	if event.is_action_pressed("editor_menu"):
		toggle_radial_menu()
		audio.play("menu_click")

	if event.is_action_pressed("ui_cancel"):
		if event is InputEventMouseButton:
			mouse_click_position = event.position
	if event.is_action_released("ui_cancel"):
		if (mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD) or not event is InputEventMouseButton:
			audio.play("menu_click")
			undo_action()
		mouse_click_position = Vector2(-1, -1)

	if event.is_action_pressed("editor_ban_menu"):
		_open_ability_ban_menu()
		audio.play("menu_click")

	if event.is_action_pressed("editor_ai_pause"):
		toggle_unit_ai_pause()
		audio.play("menu_click")

func _input_picker(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_confirm_position_pick()
		audio.play("menu_click")

	if event.is_action_pressed("mouse_click"):
		mouse_click_position = event.position
	if event.is_action_released("mouse_click"):
		if mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD:
			audio.play("menu_click")
			_confirm_position_pick()
		mouse_click_position = Vector2(-1, -1)

	if event.is_action_pressed("ui_cancel"):
		if event is InputEventMouseButton:
			mouse_click_position = event.position
	if event.is_action_released("ui_cancel"):
		if (mouse_click_position != Vector2(-1, -1) and event.position.distance_squared_to(mouse_click_position) < map.camera.MOUSE_MOVE_THRESHOLD) or not event is InputEventMouseButton:
			audio.play("menu_click")
			_cancel_position_pick()
		mouse_click_position = Vector2(-1, -1)

	if event.is_action_pressed("editor_menu"):
		_cancel_position_pick()
		audio.play("menu_click")

func _input_menu(event: InputEvent) -> void:
	if ui.radial.is_visible() and not ui.is_popup_open():
		if event.is_action_pressed("ui_cancel"):
			toggle_radial_menu()
			audio.play("menu_click")

		if event.is_action_pressed("editor_menu"):
			toggle_radial_menu()
			audio.play("menu_click")

	if ui.story.is_visible():
		if event.is_action_pressed("ui_cancel"):
			ui.story._on_back_button_pressed()
			audio.play("menu_click")

		if event.is_action_pressed("editor_menu"):
			ui.story._on_back_button_pressed()
			audio.play("menu_click")


func autosave() -> void:
	_apply_map_settings()
	map.loader.save_map_file(AUTOSAVE_FILE)
	ui.load_minimap(AUTOSAVE_FILE)


func place_tile() -> void:
	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)
	if tile == null:
		return

	write_action_history({
		"type" : "add",
		"class" : selected_class,
		"position" : map.tile_box_position,
		"tile" : selected_tile,
		"rotation" : tile_rotation,
	})
	_place_tile(selected_class, map.tile_box_position, selected_tile, tile_rotation)
	autosave()


func _place_tile(tile_class: String, tile_position: Vector2i, tile_type: String, _tile_rotation: int) -> void:
	if tile_class == map.builder.CLASS_GROUND:
		map.builder.place_ground(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_FRAME:
		map.builder.place_frame(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_DECORATION:
		map.builder.place_decoration(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_DAMAGE:
		map.builder.place_damage(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_TERRAIN:
		map.builder.place_terrain(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.SUB_CLASS_CONSTRUCTION:
		map.builder.place_terrain(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_BUILDING:
		map.builder.place_building(tile_position, tile_type, _tile_rotation)
	if tile_class == map.builder.CLASS_UNIT or tile_class == map.builder.CLASS_HERO:
		map.builder.place_unit(tile_position, tile_type, _tile_rotation)


func clear_tile() -> void:
	map.builder.clear_tile_layer(map.tile_box_position)
	autosave()


func undo_action() -> void:
	if actions_history.size() > 0:
		var recent_action: Dictionary[String, Variant] = actions_history.pop_back()
		var tile: AbstractMapTile = map.model.get_tile(recent_action["position"])

		if recent_action["type"] == "add":
			match recent_action["class"]:
				"ground":
					tile.ground.clear()
				"frame":
					tile.frame.clear()
				"decoration":
					tile.decoration.clear()
				"damage":
					tile.damage.clear()
				"terrain":
					tile.terrain.clear()
				"construction":
					tile.terrain.clear()
				"building":
					tile.building.clear()
				"unit":
					tile.unit.clear()
				"hero":
					tile.unit.clear()
		elif recent_action["type"] == "remove":
			if recent_action["double"]:
				undo_action()
			_place_tile(recent_action["class"], recent_action["position"], recent_action["tile"], recent_action["rotation"])
			match recent_action["class"]:
				"building":
					map.builder.set_building_side(recent_action["position"], recent_action["side"])
					tile.building.tile.restore_abilities_status(recent_action["modifiers"])
				"unit":
					map.builder.set_unit_side(recent_action["position"], recent_action["side"])
				"hero":
					map.builder.set_unit_side(recent_action["position"], recent_action["side"])
		elif recent_action["type"] == "side":
			match recent_action["class"]:
				"building":
					map.builder.set_building_side(recent_action["position"], recent_action["old_side"])
				"unit":
					map.builder.set_unit_side(recent_action["position"], recent_action["old_side"])
		autosave()


func refresh_tile() -> void:
	select_tile(selected_tile, selected_class)


func select_tile(tile_name: String, type: String) -> void:
	selected_tile = tile_name
	selected_class = type

	var rotation_map: Dictionary[String, String] = rotations.get_map(tile_name, type)
	var type_map: Dictionary[String, String] = rotations.get_type_map(selected_class)
	var first_tile: String

	rotations.store_state(type, tile_name)

	ui.set_tile_prev(map.templates.get_template(rotation_map["prev"]), tile_rotation)
	ui.set_tile_current(map.templates.get_template(tile_name), tile_rotation)
	ui.set_tile_next(map.templates.get_template(rotation_map["next"]), tile_rotation)

	first_tile = rotations.get_first_tile(type_map["prev"])
	ui.set_type_prev(map.templates.get_template(first_tile), tile_rotation)
	first_tile = rotations.get_first_tile(type_map["next"])
	ui.set_type_next(map.templates.get_template(first_tile), tile_rotation)


func switch_to_prev_tile() -> void:
	var rotation_map: Dictionary[String, String] = rotations.get_map(selected_tile, selected_class)
	select_tile(rotation_map["prev"], selected_class)


func switch_to_next_tile() -> void:
	var rotation_map: Dictionary[String, String] = rotations.get_map(selected_tile, selected_class)
	select_tile(rotation_map["next"], selected_class)


func rotate_ccw() -> void:
	tile_rotation += 90
	if tile_rotation >= 360:
		tile_rotation = 0


func rotate_cw() -> void:
	tile_rotation -= 90
	if tile_rotation < 0:
		tile_rotation = 270


func switch_to_prev_type() -> void:
	var type_map: Dictionary[String, String] = rotations.get_type_map(selected_class)
	var first_tile: String = rotations.get_first_tile(type_map["prev"])
	select_tile(first_tile, type_map["prev"])


func switch_to_next_type() -> void:
	var type_map: Dictionary[String, String] = rotations.get_type_map(selected_class)
	var first_tile: String = rotations.get_first_tile(type_map["next"])
	select_tile(first_tile, type_map["next"])


func toggle_radial_menu(context_object: Object = null) -> void:
	if radial_abilities.is_object_without_abilities(null, context_object, true):
		return

	if not ui.is_radial_open():
		setup_radial_menu(context_object)
	else:
		map.camera.force_stick_reset()

	ui.toggle_radial()
	map.camera.paused = not map.camera.paused
	map.tile_box.set_visible(not map.tile_box.is_visible())


func setup_radial_menu(context_object: Object = null) -> void:
	ui.radial.clear_fields()
	if context_object == null:
		ui.radial.set_field(ui.icons.trash.instantiate(), "TR_WIPE_EDITOR", 0, self, "wipe_editor")
		if current_map_name != "" and not map_list_service.is_reserved_name(current_map_name):
			ui.radial.set_field(ui.icons.quicksave.instantiate(), "TR_QUICKSAVE", 1, self, "quicksave")
		ui.radial.set_field(ui.icons.disk.instantiate(), "TR_SAVE_LOAD_MAP", 2, self, "open_picker")
		ui.radial.set_field(ui.icons.tof.instantiate(), "TR_TOF1_IMPORT", 3, self, "open_tof_import")
		ui.radial.set_field(ui.icons.quit.instantiate(), "TR_MAIN_MENU", 4, switcher, "main_menu")
		ui.radial.set_field(ui.icons.cog.instantiate(), "TR_MAP_SETTINGS", 5, self, "open_story")
		ui.radial.set_field(ui.icons.cross.instantiate(), "TR_CLOSE", 6, self, "toggle_radial_menu")
	else:
		radial_abilities.fill_radial_with_ability_bans(self, ui.radial, context_object)


func handle_picker_output(args: Array[String]) -> void:
	var map_name: String = args[0]
	var context: String = args[1]

	if context == "save":
		_apply_map_settings()
		map.loader.save_map_file(map_name)
		map_list_service.add_map_to_list(map_name)
		ui.picker.minimap.remove_from_cache(map_name)
	elif context == "load":
		map.loader.load_map_file(map_name)
		ui.load_minimap(map_name)
		actions_history = []
		_load_map_settings()

	close_picker()
	set_map_name(map_name)
	if map.model.metadata.has("name"):
		set_map_name(map.model.metadata["name"])


func quicksave() -> void:
	if current_map_name != "":
		_apply_map_settings()
		map.loader.save_map_file(current_map_name)
	toggle_radial_menu()


func _load_map_settings() -> void:
	ui.story.ingest_map_data(map.model.metadata, Dict.map_dict(map.model.scripts["triggers"]), Dict.map_array(map.model.scripts["stories"]))


func _apply_map_settings() -> void:
	map.model.metadata = ui.story.fill_metadata(map.model.metadata)
	map.model.scripts["triggers"] = ui.story.compile_triggers()
	map.model.scripts["stories"] = ui.story.compile_stories()


func set_map_name(map_name: String) -> void:
	current_map_name = map_name
	ui.set_map_name(map_name)


func open_picker() -> void:
	ui.hide_radial()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_picker")
	ui.picker.bind_success(self, "handle_picker_output")
	ui.picker.set_name_mode()
	ui.set_map_name(current_map_name, true)


func close_picker() -> void:
	ui.hide_picker()
	map.camera.paused = false
	map.tile_box.set_visible(true)
	ui.show_tiles()
	ui.show_position()

func open_tof_import() -> void:
	ui.hide_radial()
	ui.picker.set_browse_v1_mode()
	ui.show_picker()

	ui.picker.bind_cancel(self, "close_tof_import")
	ui.picker.bind_success(self, "handle_tof_import")

func close_tof_import() -> void:
	ui.hide_picker()
	ui.picker.unlock_tab_bar()
	ui.picker.list_mode = ui.picker.map_list_service.LIST_STOCK
	ui.picker.current_page = 0
	map.camera.paused = false
	map.tile_box.set_visible(true)
	online_service.set_api_version(2)
	ui.show_tiles()
	ui.show_position()

func handle_tof_import(args: Array[String]) -> void:
	var code: String = args[0]
	close_tof_import()
	var result: Dictionary[String, Variant] = await online_service.maps.download_map(code, 1)
	if result['status'] == 'ok':
		ui.set_map_name(result["data"]["data"]["name"])
		map.loader.load_from_v1_data(result["data"])
	autosave()


func open_story() -> void:
	ui.hide_radial()
	ui.show_story()


func close_story() -> void:
	ui.hide_story()
	map.camera.paused = false
	map.tile_box.set_visible(true)
	ui.show_tiles()
	ui.show_position()


func wipe_editor() -> void:
	toggle_radial_menu()
	set_map_name("")
	map.builder.wipe_map()
	ui.wipe_minimap()
	map.model.wipe_metadata()
	map.model.wipe_scripts()
	actions_history = []


func next_alternative() -> void:
	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)
	var old_side: String

	if tile.building.is_present():
		old_side = tile.building.tile.side
		next_building_side(tile.building.tile)
		write_action_history({
			"type" : "side",
			"class" : "building",
			"position" : map.tile_box_position,
			"old_side" : old_side,
			"new_side" : tile.building.tile.side,
		})

	if tile.unit.is_present():
		old_side = tile.unit.tile.side
		next_unit_side(tile.unit.tile)
		write_action_history({
			"type" : "side",
			"class" : "unit",
			"position" : map.tile_box_position,
			"old_side" : old_side,
			"new_side" : tile.unit.tile.side,
		})

	if tile.terrain.is_present() and tile.terrain.tile.is_damageable():
		next_damage_stage(tile)
	elif tile.terrain.is_present() and tile.terrain.tile.is_restoreable():
		restore_damage_stage(tile)

	autosave()


func next_building_side(building_object: BaseBuilding) -> void:
	var side_map: Dictionary[String, String] = rotations.get_player_map(building_object.side)
	map.builder.set_building_side(map.tile_box_position, side_map["next"])


func next_unit_side(unit_object: BaseUnit) -> void:
	var side_map: Dictionary[String, String] = rotations.get_player_map(unit_object.side)

	#if side_map["next"] == "neutral":
	#    side_map = rotations.get_player_map(side_map["next"])

	map.builder.set_unit_side(map.tile_box_position, side_map["next"])


func next_damage_stage(tile: AbstractMapTile) -> void:
	replace_terrain(tile, tile.terrain.tile.next_damage_stage_template)


func restore_damage_stage(tile: AbstractMapTile) -> void:
	replace_terrain(tile, tile.terrain.tile.base_stage_template)


func replace_terrain(tile: AbstractMapTile, template_name: String)-> void:
	var t_rotation: Vector3 = tile.terrain.tile.get_rotation_degrees()

	tile.terrain.clear()
	map.builder.place_terrain(tile.position, template_name, int(t_rotation.y))


func notify_about_removal(action_details: Dictionary[String, Variant]) -> void:
	write_action_history(action_details)


func _open_ability_ban_menu() -> void:
	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)
	if tile.building.is_present():
		toggle_radial_menu(tile.building.tile)


func toggle_unit_ai_pause() -> void:
	var tile: AbstractMapTile = map.model.get_tile(map.tile_box_position)
	if tile.unit.is_present():
		tile.unit.tile.ai_paused = not tile.unit.tile.ai_paused

		if tile.unit.tile.ai_paused:
			tile.unit.tile.remove_highlight()
		else:
			tile.unit.tile.restore_highlight()


func write_action_history(action_details: Dictionary[String, Variant]) -> void:
	actions_history.append(action_details)


func _on_picker_requested(context: Dictionary[String, Variant]) -> void:
	picker_context = context

	if context.has("position") and context["position"] is Array:
		map.snap_camera_to_position(Vector2(context["position"][0], context["position"][1]))

	ui.hide_story()
	map.camera.paused = false
	map.tile_box.set_visible(true)
	ui.show_minimap()
	ui.show_position()


func _confirm_position_pick() -> void:
	ui.story._handle_picker_response(map.tile_box_position, picker_context)
	picker_context = {}

	ui.show_story()
	map.camera.paused = true
	map.tile_box.set_visible(false)
	ui.hide_minimap()
	ui.hide_position()


func _cancel_position_pick() -> void:
	picker_context = {}

	ui.show_story()
	map.camera.paused = true
	map.tile_box.set_visible(false)
	ui.hide_minimap()
	ui.hide_position()
