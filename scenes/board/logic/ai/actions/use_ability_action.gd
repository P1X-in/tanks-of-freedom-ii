class_name UseAbilityAction
extends AbstractAIAction


var ability: UnitAbility
var delay: float = 0.0


func _init(ability_object: UnitAbility, target_object: AbstractMapTile) -> void:
	ability = ability_object
	target = target_object


func perform(board: GameBoard) -> void:
	board.selected_tile = ability.active_source_tile
	if board.selected_tile.building.is_present():
		board._activate_production_ability(ability)
	else:
		board._activate_ability(ability)
	board.selected_tile = null
	board.select_tile(target.position)
	board.unselect_tile()
	if delay > 0:
		await board.get_tree().create_timer(delay).timeout


func _to_string() -> String:
	return str(ability.active_source_tile.position) + " uses ability on " + str(target.position)
