class_name RapidResponseUnitAbility
extends ActiveUnitAbility


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)
	self.source.replenish_moves()
	board.bless_a_tile(tile)
