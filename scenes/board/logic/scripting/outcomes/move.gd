class_name MoveOutcome
extends BaseStoryOutcome


var who: Vector2i
var where: Vector2i
var path: Array[String]


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var source_tile: AbstractMapTile = board.map.model.get_tile(who)
	var destination_tile: AbstractMapTile = board.map.model.get_tile(where)
	var unit: BaseUnit = source_tile.unit.tile

	destination_tile.unit.set_tile(source_tile.unit.tile)
	source_tile.unit.release()

	unit.stop_animations()
	var world_position: Vector3 = board.map.map_to_local(source_tile.position)
	var old_position: Vector3 = unit.get_position()
	world_position.y = old_position.y
	unit.set_position(world_position)

	unit.animate_path(path)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = Vector2(details['who'][0], details['who'][1])
	where = Vector2(details['where'][0], details['where'][1])
	path = Dict.arr_str(details['path'])
