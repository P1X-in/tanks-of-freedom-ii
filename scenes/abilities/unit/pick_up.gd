class_name PickUpUnitAbility
extends ActiveUnitAbility


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)
	tile.unit.tile.sfx_effect("move")

	source.passenger = tile.unit.tile
	tile.unit.release()
	board.map.detach_unit(source.passenger)

	board.smoke_a_tile(tile)
	source.use_all_moves()


func _is_visible(_board: GameBoard = null) -> bool:
	if source == null:
		return false

	if source.passenger != null:
		return false

	return true


func is_tile_applicable(tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	var applicable_types: Array[String] = ["infantry"]
	if source.level == 3:
		applicable_types.append("mobile_infantry")
	if tile.has_friendly_unit(source.side):
		return tile.unit.tile.unit_class in applicable_types
	return false
