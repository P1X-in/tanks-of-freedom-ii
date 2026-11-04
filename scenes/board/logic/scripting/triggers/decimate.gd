class_name DecimateTrigger
extends BaseScriptingTrigger


var player_id: int = -1
var player_side: String = ""


func _init() -> void:
	observed_event_type = ['unit_destroyed']


func _observe(event: BaseAILogicEvent) -> void:
	var units: Array[BaseUnit]
	var side: String

	if player_id != -1:
		side = board.state.get_player_side_by_id(player_id)
	if player_side != "":
		side = player_side

	if event.unit_side == side:
		units = board.map.model.get_player_units(side)

		if units.size() == 0:
			execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'player_id' : board.state.get_player_id_by_side(event.unit_side),
		'side' : event.unit_side,
		'attacker' : event.attacker
	}


func ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_side = details['player_side']
