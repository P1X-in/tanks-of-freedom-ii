class_name TerrainRemoveOutcome
extends BaseStoryOutcome


var where: Vector2i
var explosion: bool = false
var type: String


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(where)

	if type == "decoration":
		tile.decoration.clear()
	elif type == "frame":
		tile.frame.clear()
	elif type == "terrain":
		tile.terrain.clear()
	elif type == "ground":
		tile.ground.clear()
	elif type == "building":
		tile.building.clear()

	if explosion:
		board.explode_a_tile(tile)
		board.audio.play("explosion")
	else:
		board.audio.play("menu_click")
	tile.is_state_modified = true


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	where = Vector2i(details['where'][0], details['where'][1])
	type = details['type']
	if details.has('explosion'):
		explosion = details['explosion']
