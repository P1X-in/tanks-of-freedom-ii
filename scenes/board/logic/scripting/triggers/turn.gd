class_name TurnTrigger
extends BaseScriptingTrigger


var turn_no: int = -1
var player_id: int = -1


func _init() -> void:
	observed_event_type = ['turn_started']


func _observe(event: BaseAILogicEvent) -> void:
	if turn_no != -1 and turn_no == event.turn_no:
		if player_id == -1 or player_id == event.player_id:
			execute_outcome(event)
	elif turn_no == -1 and player_id != -1 and player_id == event.player_id:
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'turn_no' : event.turn_no,
		'player_id' : event.player_id
	}


func ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('turn'):
		turn_no = details['turn']
	if details.has('player'):
		player_id = details['player']
	if details.has('player_side'):
		player_id = board.state.get_player_id_by_side(details['player_side'])


func get_save_data() -> Dictionary[String, Variant]:
	var save_data: Dictionary[String, Variant] = super.get_save_data()
	save_data["turn_no"] = turn_no
	return save_data


func restore_from_state(state: Dictionary[String, Variant]) -> void:
	super.restore_from_state(state)
	turn_no = state["turn_no"]
