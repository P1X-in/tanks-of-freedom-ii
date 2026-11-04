class_name PrecisionStrikeExecutor
extends Node3D


const DAMAGE: int = 5

var strike_position: Vector2i
var source: BaseUnit
var board: GameBoard


func _ready() -> void:
	$"heli".sfx_effect("move")


func set_up(_board: GameBoard, _position: Vector2i, _source: BaseUnit) -> void:
	board = _board
	strike_position = _position
	source = _source

	set_side_material()


func set_side_material() -> void:
	var drop_ship: BaseUnit = $"heli"

	drop_ship.set_side(source.side)
	drop_ship.set_side_material(board.map.templates.get_side_material(source.side, board.map.templates.MATERIAL_METALLIC))


func _drop_the_bombu_man() -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(strike_position)

	_bomb_tile(tile)

	for neighbour: AbstractMapTile in tile.neighbours.values():
		_bomb_tile(neighbour)


func _bomb_tile(tile: AbstractMapTile) -> void:
	$"heli".sfx_effect("attack")

	if tile.unit.is_present():
		tile.unit.tile.receive_direct_damage(DAMAGE)
		if not tile.unit.tile.is_alive():
			board.destroy_unit_on_tile(tile)

	board.explode_a_tile(tile)
	board.refresh_tile_selection()
