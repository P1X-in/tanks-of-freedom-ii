class_name ProductionAbility
extends UnitAbility

@export var template_name: String = ""

func _init() -> void:
	TYPE = "production"


func _execute(board: GameBoard, position: Vector2i) -> void:
	var new_unit: BaseUnit = board.map.builder.place_unit(position, template_name, 0, board.state.get_current_side())
	var cost: int = ap_cost
	cost = board.abilities.get_modified_cost(cost, template_name, source)
	board.use_current_player_ap(cost)

	new_unit.replenish_moves()
	new_unit.team = board.state.get_player_team(board.state.get_current_side())
	board.abilities.apply_passive_modifiers(new_unit)
	new_unit.sfx_effect("spawn")

	if board.abilities.get_initial_level(template_name, source) > 0:
		new_unit.level_up()

	if not board.state.is_current_player_ai():
		board.active_ability = null
		board.select_tile(position)

	board.events.emit_unit_spawned(source, new_unit)
