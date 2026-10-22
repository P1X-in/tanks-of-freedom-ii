class_name MoveAction
extends AbstractAIAction


var unit: AbstractMapTile
var path_length: int


func _init(unit_tile: AbstractMapTile, target_tile: AbstractMapTile, path_length_val: int) -> void:
	unit = unit_tile
	target = target_tile
	path_length = path_length_val


func perform(board: GameBoard) -> void:
	var unit_object: BaseUnit = unit.unit.tile

	board.select_tile(unit.position)
	board.select_tile(target.position)
	board.unselect_tile()

	if unit_object and not unit_object.is_queued_for_deletion():
		await unit_object.move_finished


func _to_string() -> String:
	return str(unit.position) + " moves to " + str(target.position)
