class_name MedkitUnitAbility
extends ActiveUnitAbility


const MEDKIT_UNITS: Array[String] = [
	"infantry",
	"mobile_infantry",
	"hero",
	"npc",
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
	return tile.has_friendly_unit(source.side) and tile != source_tile and (tile.unit.tile.unit_class in MEDKIT_UNITS) and tile.unit.tile.is_damaged()


func get_cost() -> int:
	if source == null or source.level == 0:
		return super.get_cost()

	return 0
