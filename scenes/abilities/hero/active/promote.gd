class_name PromoteHeroAbility
extends ActiveHeroUnitAbility


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)

	tile.unit.tile.level_up()
	board.bless_a_tile(tile)


func is_tile_applicable(tile: AbstractMapTile, _source_tile: AbstractMapTile) -> bool:
	return tile.has_friendly_unit(self.source.side) and tile.unit.tile != self.source and not tile.unit.tile.is_max_level()
