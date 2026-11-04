class_name InfiltrationHeroAbility
extends ActiveHeroUnitAbility


func _execute(board: GameBoard, position: Vector2i) -> void:
	var source_tile: AbstractMapTile = board.selected_tile
	var destination_tile: AbstractMapTile = board.map.model.get_tile(position)

	destination_tile.unit.set_tile(source_tile.unit.tile)
	source_tile.unit.release()

	board.reset_unit_position(destination_tile, destination_tile.unit.tile)
	board.smoke_a_tile(source_tile)
	board.smoke_a_tile(destination_tile)

	board.cancel_ability()
	board.select_tile(position)

	board.events.emit_unit_moved(destination_tile.unit.tile, source_tile, destination_tile)


func is_tile_applicable(tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	return tile.can_acommodate_unit()
