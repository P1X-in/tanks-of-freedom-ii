class_name HardenedArmourHeroAbility
extends ActiveHeroUnitAbility

var tiles_in_range: Dictionary[String, AbstractMapTile] = {}
var units_in_range: Array[AbstractMapTile] = []


func _execute(board: GameBoard, position: Vector2i) -> void:
	var source_tile: AbstractMapTile = board.selected_tile

	if source_tile == null:
		source_tile = board.map.model.get_tile(position)

	_get_units_in_range(source_tile, source.side)

	for unit_tile: AbstractMapTile in units_in_range:
		unit_tile.unit.tile.apply_modifier("armor", 1)
		board.bless_a_tile(unit_tile)


func _get_units_in_range(tile: AbstractMapTile, side: String) -> void:
	tiles_in_range.clear()
	units_in_range.clear()
	tiles_in_range[_get_key(tile)] = tile

	_expand_from_tile(tile, 2, side)


func _expand_from_tile(tile: AbstractMapTile, depth: int, side: String) -> void:
	if depth < 1:
		return

	var key: String

	for neighbour: AbstractMapTile in tile.neighbours.values():
		key = _get_key(neighbour)

		if not tiles_in_range.has(key):
			tiles_in_range[key] = neighbour

			if neighbour.has_friendly_unit(side) and neighbour.unit.tile != source:
				units_in_range.append(neighbour)

			_expand_from_tile(neighbour, depth - 1, side)


func _get_key(tile: AbstractMapTile) -> String:
	return str(tile.position.x) + "_" + str(tile.position.y)
