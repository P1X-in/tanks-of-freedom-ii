class_name SupplyHeroAbility
extends ActiveHeroUnitAbility


const HEAL: int = 5


func _execute(board: GameBoard, position: Vector2i) -> void:
	var source_tile: AbstractMapTile = board.selected_tile

	if source_tile == null:
		source_tile = board.map.model.get_tile(position)

	for neighbour: AbstractMapTile in source_tile.neighbours.values():
		if neighbour.has_friendly_unit(self.source.side):
			neighbour.unit.tile.heal(self.HEAL)
			board.heal_a_tile(neighbour)
