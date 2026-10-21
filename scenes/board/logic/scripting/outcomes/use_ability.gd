class_name UseAbilityOutcome
extends BaseStoryOutcome


var who: Vector2i
var which: String
var where: Vector2i
var cooldown: bool = false


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var unit_tile: AbstractMapTile = board.map.model.get_tile(who)
	var ability: UnitAbility = unit_tile.unit.tile.get_node(which)

	board.selected_tile = unit_tile
	ability.active_source_tile = unit_tile
	ability._execute(board, where)
	board.unselect_tile()

	if cooldown:
		ability.activate_cooldown(board)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	who = Vector2(details['who'][0], details['who'][1])
	which = details['which']
	where = Vector2(details['where'][0], details['where'][1])
	if details.has('cooldown'):
		cooldown = details['cooldown']
