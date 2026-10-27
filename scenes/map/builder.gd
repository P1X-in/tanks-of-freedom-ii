class_name MapBuilder

const CLASS_GROUND: String = "ground"
const CLASS_FRAME: String = "frame"
const CLASS_DECORATION: String = "decoration"
const CLASS_TERRAIN: String = "terrain"
const SUB_CLASS_CONSTRUCTION: String = "construction"
const CLASS_BUILDING: String = "building"
const CLASS_UNIT: String = "unit"
const CLASS_DAMAGE: String = "damage"
const CLASS_HERO: String = "hero"

var map: GameMap

var editor: MapEditor = null
var enable_health: bool = false


func _init(map_scene: GameMap) -> void:
	map = map_scene


func place_ground(position: Vector2i, name: String, rotation: int) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if tile.ground.is_present():
		_notify_removal(tile.ground, position, map.builder.CLASS_GROUND)
		tile.ground.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, 0, map.tiles_ground_anchor, tile.ground)
	if not map.settings.get_option("shadows"):
		_disable_shadow(new_element)


func place_frame(position: Vector2i, name: String, rotation: int) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return

	if tile.frame.is_present():
		_notify_removal(tile.frame, position, map.builder.CLASS_FRAME)
		tile.frame.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, map.GROUND_HEIGHT, map.tiles_frames_anchor, tile.frame)
	if not map.settings.get_option("shadows") or not map.settings.get_option("dec_shadows"):
		_disable_shadow(new_element)


func place_decoration(position: Vector2i, name: String, rotation: int) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return
	if tile.decoration.is_present():
		_notify_removal(tile.decoration, position, map.builder.CLASS_DECORATION)
		tile.decoration.clear()
	if tile.damage.is_present():
		_notify_removal(tile.damage, position, map.builder.CLASS_DAMAGE)
		tile.damage.clear()
	if tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status())
		tile.building.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, map.GROUND_HEIGHT, map.tiles_frames_anchor, tile.decoration)

	if tile.terrain.is_present() and (not new_element.can_share_space or not tile.terrain.tile.can_share_space):
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN)
		tile.terrain.clear()

	if not map.settings.get_option("shadows") or not map.settings.get_option("dec_shadows"):
		_disable_shadow(new_element)


func place_damage(position: Vector2i, name: String, rotation: int) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return
	if tile.decoration.is_present():
		_notify_removal(tile.decoration, position, map.builder.CLASS_DECORATION)
		tile.decoration.clear()
	if tile.terrain.is_present():
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN)
		tile.terrain.clear()
	if tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status())
		tile.building.clear()
	if tile.damage.is_present():
		_notify_removal(tile.damage, position, map.builder.CLASS_DAMAGE)
		tile.damage.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, map.GROUND_HEIGHT - 0.05, map.tiles_frames_anchor, tile.damage)
	_disable_shadow(new_element)


func place_terrain(position: Vector2i, name: String, rotation: int) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return
	if tile.unit.is_present():
		_notify_removal(tile.unit, position, map.builder.CLASS_UNIT, tile.unit.tile.side)
		tile.unit.clear()
	if tile.terrain.is_present():
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN)
		tile.terrain.clear()
	if tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status())
		tile.building.clear()
	if tile.damage.is_present():
		_notify_removal(tile.damage, position, map.builder.CLASS_DAMAGE)
		tile.damage.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, map.GROUND_HEIGHT, map.tiles_terrain_anchor, tile.terrain)

	if tile.decoration.is_present() and (not new_element.can_share_space or not tile.decoration.tile.can_share_space):
		_notify_removal(tile.decoration, position, map.builder.CLASS_DECORATION)
		tile.decoration.clear()

	if not map.settings.get_option("shadows"):
		_disable_shadow(new_element)


func place_building(position: Vector2i, name: String, rotation: int, side: String = "") -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return
	if tile.decoration.is_present():
		_notify_removal(tile.decoration, position, map.builder.CLASS_DECORATION)
		tile.decoration.clear()
	if tile.unit.is_present():
		_notify_removal(tile.unit, position, map.builder.CLASS_UNIT, tile.unit.tile.side)
		tile.unit.clear()
	if tile.terrain.is_present():
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN)
		tile.terrain.clear()
	if tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status())
		tile.building.clear()
	if tile.damage.is_present():
		_notify_removal(tile.damage, position, map.builder.CLASS_DAMAGE)
		tile.damage.clear()

	var new_element: GameMapTile = place_element(position, name, rotation, map.GROUND_HEIGHT, map.tiles_buildings_anchor, tile.building)
	if not map.settings.get_option("shadows"):
		_disable_shadow(new_element)

	if side != null:
		set_building_side(position, side)

	new_element.disable_dlc_abilities(map.model.metadata["editor_version"])


func place_unit(position: Vector2i, name: String, rotation: int, side: String = "", ai_paused: bool = false) -> BaseUnit:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if not tile.ground.is_present():
		return

	return force_place_unit(position, name, rotation, side, ai_paused)


func force_place_unit(position: Vector2i, name: String, rotation: int, side: String = "", ai_paused: bool = false) -> BaseUnit:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if tile.unit.is_present():
		_notify_removal(tile.unit, position, map.builder.CLASS_UNIT, tile.unit.tile.side)
		tile.unit.clear()
	if tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status())
		tile.building.clear()
	if tile.terrain.is_present() and not tile.can_acommodate_unit():
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN)
		tile.terrain.clear()


	var new_unit: BaseUnit = place_element(position, name, rotation, map.GROUND_HEIGHT, map.tiles_units_anchor, tile.unit)
	if not map.settings.get_option("shadows"):
		_disable_shadow(new_unit)

	if side != null:
		set_unit_side(position, side)
	else:
		set_unit_side(position, tile.unit.tile.side)
	tile.unit.tile.ai_paused = ai_paused
	tile.unit.tile.reset()

	if ai_paused:
		tile.unit.tile.remove_highlight()

	new_unit.disable_dlc_abilities(map.model.metadata["editor_version"])
	if enable_health and map.settings.get_option("show_health"):
		new_unit.enable_health()

	if map.model.metadata.has("allow_level_up"):
		new_unit.allow_level_up = map.model.metadata["allow_level_up"]

	return new_unit


func place_element(position: Vector2i, name: String, rotation: int, vertical_offset: float, anchor: Node, tile_fragment: AbstractMapTileFragment) -> GameMapTile:
	var new_tile: GameMapTile = map.templates.get_template(name)
	var world_position: Vector3 = map.map_to_local(position)

	anchor.add_child(new_tile)
	world_position.y = vertical_offset
	new_tile.set_position(world_position)
	new_tile.set_rotation(Vector3(0, deg_to_rad(rotation), 0))
	new_tile.current_rotation = rotation

	tile_fragment.set_tile(new_tile)

	return new_tile


func clear_tile_layer(position: Vector2i) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if tile.unit.is_present():
		_notify_removal(tile.unit, position, map.builder.CLASS_UNIT, tile.unit.tile.side, {}, false)
		tile.unit.clear()
	elif tile.building.is_present():
		_notify_removal(tile.building, position, map.builder.CLASS_BUILDING, tile.building.tile.side, tile.building.tile._get_abilities_status(), false)
		tile.building.clear()
	elif tile.terrain.is_present():
		_notify_removal(tile.terrain, position, map.builder.CLASS_TERRAIN, "", {}, false)
		tile.terrain.clear()
	elif tile.decoration.is_present():
		_notify_removal(tile.decoration, position, map.builder.CLASS_DECORATION, "", {}, false)
		tile.decoration.clear()
	elif tile.damage.is_present():
		_notify_removal(tile.damage, position, map.builder.CLASS_DAMAGE, "", {}, false)
		tile.damage.clear()
	elif tile.frame.is_present():
		_notify_removal(tile.frame, position, map.builder.CLASS_FRAME, "", {}, false)
		tile.frame.clear()
	elif tile.ground.is_present():
		_notify_removal(tile.ground, position, map.builder.CLASS_GROUND, "", {}, false)
		tile.ground.clear()


func wipe_tile(position: Vector2i) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	tile.wipe()


func wipe_map() -> void:
	for tile_id: String in map.model.tiles.keys():
		map.model.tiles[tile_id].wipe()


func fill_map_from_data(data: Dictionary[String, Variant]) -> void:
	var tiles_data: Dictionary[String, Variant] = Dict.map_variant(data["tiles"])
	var scripts: Dictionary[String, Dictionary] = {
		"stories" : {},
		"triggers" : {}
	}

	if data.has("scripts"):
		scripts = Dict.map_dict(data["scripts"])

	if data.has("metadata"):
		map.model.metadata = Dict.map_variant(data["metadata"])

	attach_mouse_layer()

	for tile_id: String in map.model.tiles.keys():
		if tiles_data.has(tile_id):
			place_tile(tile_id, Dict.map_dict(tiles_data[tile_id]))

	map.model.ingest_scripts(scripts)


func attach_mouse_layer() -> void:
	var ground_point: GroundTile
	var tile: AbstractMapTile

	map.mouse_layer.initialize(map.model.SIZE, map.TILE_SIZE)
	if map.mouse_layer.mouse_layer.get_parent():
		map.mouse_layer.mouse_layer.get_parent().remove_child(map.mouse_layer.mouse_layer)
	map.tiles_ground_anchor.add_child(map.mouse_layer.mouse_layer)
	for key: String in map.mouse_layer.ground_points.keys():
		ground_point = map.mouse_layer.ground_points[key]
		tile = map.model.tiles[key]
		ground_point.bind_ground_for_mouse(map, tile.position)


func place_tile(tile_id: String, tile_data: Dictionary[String, Dictionary]) -> void:
	var tile: AbstractMapTile = map.model.tiles[tile_id]

	if tile_data["ground"]["tile"] != null:
		place_ground(tile.position, tile_data["ground"]["tile"], tile_data["ground"]["rotation"])

	if tile_data["frame"]["tile"] != null:
		place_frame(tile.position, tile_data["frame"]["tile"], tile_data["frame"]["rotation"])

	if tile_data["decoration"]["tile"] != null:
		place_decoration(tile.position, tile_data["decoration"]["tile"], tile_data["decoration"]["rotation"])

	if tile_data.has("damage") and tile_data["damage"]["tile"] != null:
		place_damage(tile.position, tile_data["damage"]["tile"], tile_data["damage"]["rotation"])

	if tile_data["terrain"]["tile"] != null:
		place_terrain(tile.position, tile_data["terrain"]["tile"], tile_data["terrain"]["rotation"])

	if tile_data["building"]["tile"] != null:
		place_building(tile.position, tile_data["building"]["tile"], tile_data["building"]["rotation"], tile_data["building"]["side"])
		if tile_data["building"].has("abilities"):
			tile.building.tile.restore_abilities_status(Dict.map_bool(tile_data["building"]["abilities"]))

	if tile_data["unit"]["tile"] != null:
		if not tile_data["unit"].has("ai_paused"):
			tile_data["unit"]["ai_paused"] = false
		place_unit(tile.position, tile_data["unit"]["tile"], tile_data["unit"]["rotation"], tile_data["unit"]["side"], tile_data["unit"]["ai_paused"])


func set_building_side(position: Vector2i, new_side: String, new_team: int = 0) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)

	if tile.building.is_present():
		tile.building.tile.set_side(new_side)
		tile.building.tile.set_team(new_team)
		tile.building.tile.set_side_material(map.templates.get_side_material(new_side))


func set_unit_side(position: Vector2i, new_side: String) -> void:
	var tile: AbstractMapTile = map.model.get_tile(position)
	if tile.unit.is_present():
		_set_unit_side(tile.unit.tile, new_side)


func _set_unit_side(unit: BaseUnit, new_side: String) -> void:
	var material_type: String = map.templates.MATERIAL_NORMAL
	if unit.uses_metallic_material:
		material_type = map.templates.MATERIAL_METALLIC
	unit.set_side(new_side)
	unit.set_side_materials(map.templates.get_side_material(new_side, material_type), map.templates.get_side_material_desat(new_side, material_type))


func _notify_removal(tile_fragment: AbstractMapTileFragment, position: Vector2i, tile_class: String, side: String = "", modifiers: Dictionary[String, int] = {}, double: bool = true) -> void:
	if editor != null:
		editor.notify_about_removal({
			"type" : "remove",
			"class" : tile_class,
			"position" : position,
			"tile" : tile_fragment.tile.template_name,
			"rotation" : tile_fragment.tile.current_rotation,
			"side" : side,
			"modifiers" : modifiers,
			"double" : double
		})


func _disable_shadow(tile: GameMapTile) -> void:
	if tile.shadow_override and map.settings.get_option("shadows"):
		return

	tile.disable_shadow()


func rebuild_tile(tile_id: String, tile_data: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = map.model.tiles[tile_id]
	tile.wipe()

	place_tile(tile_id, tile_data)
	tile.is_state_modified = true
	if tile.unit.is_present():
		tile.unit.tile.restore_from_state(Dict.map_variant(tile_data["unit"]))
		if tile_data["unit"].has("passenger"):
			var passenger: BaseUnit = map.templates.get_template(tile_data["unit"]["passenger"]["tile"])
			passenger.set_rotation(Vector3(0, deg_to_rad(tile_data["unit"]["passenger"]["rotation"]), 0))
			passenger.current_rotation = tile_data["unit"]["passenger"]["rotation"]
			if not map.settings.get_option("shadows"):
				_disable_shadow(passenger)
			passenger.restore_from_state(tile_data["unit"]["passenger"])
			_set_unit_side(passenger, tile_data["unit"]["passenger"]["side"])

			tile.unit.tile.passenger = passenger
