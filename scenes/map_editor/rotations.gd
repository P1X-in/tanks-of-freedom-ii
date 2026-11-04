class_name TileSelectionRotations

var rotations: Dictionary[String, Dictionary] = {}
var types: Dictionary[String, Dictionary] = {}
var players: Dictionary[String, Dictionary] = {}
var stored_state: Dictionary[String, String] = {}


func build_rotations(templates: TileTemplates) -> void:
	rotations[MapBuilder.CLASS_GROUND] = build_from_array(templates._ground_templates.keys())
	rotations[MapBuilder.CLASS_FRAME] = build_from_array(templates._frame_templates.keys())
	rotations[MapBuilder.CLASS_DECORATION] = build_from_array(templates._decoration_templates.keys() + templates._special_templates.keys())
	rotations[MapBuilder.CLASS_DAMAGE] = build_from_array(templates._damage_templates.keys())
	rotations[MapBuilder.SUB_CLASS_CONSTRUCTION] = build_from_array(templates._city_templates.keys() + templates._city_decoration_templates.keys() + templates._wall_templates.keys() + templates._railway_templates.keys())
	rotations[MapBuilder.CLASS_TERRAIN] = build_from_array(templates._nature_templates.keys())
	rotations[MapBuilder.CLASS_BUILDING] = build_from_array(templates._building_templates.keys())
	rotations[MapBuilder.CLASS_UNIT] = build_from_array(templates._unit_templates.keys())
	rotations[MapBuilder.CLASS_HERO] = build_from_array(templates._hero_templates.keys())

	types = build_from_array([
		MapBuilder.CLASS_GROUND,
		MapBuilder.CLASS_FRAME,
		MapBuilder.CLASS_DECORATION,
		MapBuilder.CLASS_DAMAGE,
		MapBuilder.CLASS_TERRAIN,
		MapBuilder.SUB_CLASS_CONSTRUCTION,
		MapBuilder.CLASS_BUILDING,
		MapBuilder.CLASS_UNIT,
		MapBuilder.CLASS_HERO,
	])

	players = build_from_array(templates.side_materials.keys())


func get_map(name: String, type: String) -> Dictionary[String, String]:
	return {
		"prev" : rotations[type][name]["prev"],
		"next" : rotations[type][name]["next"],
	}


func get_type_map(type: String) -> Dictionary[String, String]:
	return {
		"prev" : types[type]["prev"],
		"next" : types[type]["next"],
	}


func get_player_map(player: String) -> Dictionary[String, String]:
	return players[player]


func get_first_tile(type: String) -> String:
	if stored_state.has(type):
		return stored_state[type]

	return rotations[type].keys()[0]


func build_from_array(names: Array) -> Dictionary[String, Dictionary]:
	var rotation_map: Dictionary[String, Dictionary] = {}

	for i: int in range(names.size()):
		if i == 0:
			rotation_map[names[i]] = {
				"prev" : names[names.size()-1],
				"next" : names[i+1],
			}
		elif i + 1 == names.size():
			rotation_map[names[i]] = {
				"prev" : names[i-1],
				"next" : names[0],
			}
		else:
			rotation_map[names[i]] = {
				"prev" : names[i-1],
				"next" : names[i+1],
			}

	return rotation_map

func store_state(type: String, tile: String) -> void:
	stored_state[type] = tile
