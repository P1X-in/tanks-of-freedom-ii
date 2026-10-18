class_name RepairKitUnitAbility
extends ActiveUnitAbility


const REPAIR_UNITS: Array[String] = [
	"tank",
	"heli",
	"rocket_artillery",
	"scout",
]

@export var heal: int = 5


func _execute(board: GameBoard, position: Vector2i) -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(position)
	tile.unit.tile.sfx_effect("spawn")

	tile.unit.tile.heal(heal)
	board.heal_a_tile(tile)
	source.gain_exp()

	#source.activate_all_cooldowns(board)


func is_tile_applicable(tile: AbstractMapTile, source_tile: AbstractMapTile) -> bool:
	return tile.has_friendly_unit(source.side) and tile != source_tile and (tile.unit.tile.unit_class in REPAIR_UNITS) and tile.unit.tile.is_damaged()


func _is_visible(_board: GameBoard = null) -> bool:
	if source == null:
		return false

	return source.level >= 1


func get_cost() -> int:
	if source == null or source.level < 2:
		return super.get_cost()

	if source.level == 2:
		return 10
	return 5
