class_name TerrainAddOutcome
extends BaseStoryOutcome


var where: Vector2i
var template_name: String = ""
var type: String
var side: String
var smoke: bool = false
var rotation: int = 0


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(where)

	if type == "decoration":
		tile.decoration.clear()
		board.map.builder.place_decoration(where, template_name, rotation)
	if type == "damage":
		tile.damage.clear()
		board.map.builder.place_damage(where, template_name, rotation)
	elif type == "frame":
		tile.frame.clear()
		board.map.builder.place_frame(where, template_name, rotation)
	elif type == "terrain":
		tile.terrain.clear()
		board.map.builder.place_terrain(where, template_name, rotation)
	elif type == "ground":
		tile.ground.clear()
		board.map.builder.place_ground(where, template_name, rotation)
	elif type == "building":
		tile.building.clear()
		board.map.builder.place_building(where, template_name, rotation, side)
		tile.building.tile.team = board.state.get_player_team(side)

	tile.apply_invisibility()

	if smoke:
		board.smoke_a_tile(tile)
	tile.is_state_modified = true

	board.audio.play("menu_click")


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	where = Vector2i(details['where'][0], details['where'][1])
	template_name = details['template']
	type = details['type']
	if details.has('rotation'):
		rotation = details['rotation']
	if details.has('side'):
		side = details['side']
	if details.has('smoke'):
		smoke = details['smoke']
