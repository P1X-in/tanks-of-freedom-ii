class_name InspireHeroAbility
extends ActiveHeroUnitAbility


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)

	tile.unit.tile.replenish_moves()
	tile.unit.tile.reset_cooldown()
	board.bless_a_tile(tile)


func is_tile_applicable(tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	return tile.has_friendly_unit(self.source.side) and tile.unit.tile != self.source
