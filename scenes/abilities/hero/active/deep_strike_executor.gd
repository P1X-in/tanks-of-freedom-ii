class_name DeepStrikeExecutor
extends Node3D


var strike_position: Vector2i
var source: BaseUnit
var template_name: String
var board: GameBoard


func _ready() -> void:
	$"heli".sfx_effect("move")


func set_up(_board: GameBoard, _position: Vector2i, _source: BaseUnit, _template_name: String) -> void:
	board = _board
	strike_position = _position
	source = _source
	template_name = _template_name

	set_side_material()


func set_side_material() -> void:
	var drop_ship: BaseUnit = $"heli"

	drop_ship.set_side(source.side)
	drop_ship.set_side_material(board.map.templates.get_side_material(source.side, board.map.templates.MATERIAL_METALLIC))


func _deploy_unit() -> void:
	var tile: AbstractMapTile = board.map.model.get_tile(strike_position)
	var new_unit: BaseUnit = board.map.builder.place_unit(strike_position, template_name, 90, source.side)

	new_unit.remove_moves()
	new_unit.team = source.team
	board.abilities.apply_passive_modifiers(new_unit)
	new_unit.sfx_effect("spawn")

	board.events.emit_unit_spawned(source, new_unit)
	board.events.emit_unit_moved(new_unit, tile, tile)
