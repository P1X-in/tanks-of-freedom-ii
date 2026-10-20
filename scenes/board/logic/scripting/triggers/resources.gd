class_name ResourcesTrigger
extends BaseScriptingTrigger


var amount: int = 0
var player_id: int = -1
var player_side: String = ""


func _init() -> void:
	observed_event_type = ['turn_started']


func _observe(event: BaseAILogicEvent) -> void:
	if player_side != "":
		player_id = board.state.get_player_id_by_side(player_side)

	if player_id == event.player_id and amount <= board.state.get_player_ap(player_id):
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'turn_no' : event.turn_no,
		'player_id' : event.player_id
	}


func ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('amount'):
		amount = details['amount']
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_side = details['player_side']
