class_name DeployTrigger
extends BaseScriptingTrigger


var amount: int
var player_id: int = -1
var player_side: String = ""
var unit_type: String = ""


func _init() -> void:
	observed_event_type = ['unit_spawned']


func _observe(event: BaseAILogicEvent) -> void:
	var units: Array[BaseUnit]
	var side: String

	if player_id != -1:
		side = board.state.get_player_side_by_id(player_id)
	if player_side != "":
		side = player_side

	if event.unit.side == side:
		units = board.map.model.get_player_units(side)

		if _count_units(units) >= amount:
			execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'amount' : amount,
		'player_id' : board.state.get_player_id_by_side(event.unit.side),
		'side' : event.unit.side,
		'unit' : event.unit,
		'source' : event.source,
		'type' : event.unit.template_name
	}


func ingest_details(details: Dictionary[String, Variant]) -> void:
	amount = details['amount']
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_side = details['player_side']
	if details.has('type'):
		unit_type = details['type']


func _count_units(units: Array[BaseUnit]) -> int:
	if unit_type == "":
		return units.size()

	var counted: int = 0
	for unit: BaseUnit in units:
		if unit.template_name == unit_type:
			counted += 1
	return counted
