class_name CaptureAction
extends AbstractAIAction


var unit: AbstractMapTile
var interaction: AbstractMapTile
var path_length: int


func _init(unit_tile: AbstractMapTile, interaction_tile: AbstractMapTile, target_tile: AbstractMapTile, path_length_val: int) -> void:
	unit = unit_tile
	interaction = interaction_tile
	target = target_tile
	path_length = path_length_val


func perform(board: GameBoard) -> void:
	board.select_tile(unit.position)
	if interaction != null:
		board.select_tile(interaction.position)
		board.unselect_tile()
		await board.get_tree().create_timer(path_length * 0.1).timeout
		board.select_tile(interaction.position)
	board.select_tile(target.position)
	board.unselect_tile()
	await board.get_tree().create_timer(0.5).timeout


func _to_string() -> String:
	var message: String = str(unit.position) + " captures " + str(target.position)
	if interaction != null:
		message += " from " + str(interaction.position)
	return message
