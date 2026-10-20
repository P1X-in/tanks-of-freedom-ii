class_name ApOutcome
extends BaseStoryOutcome


var amount: int
var side: String
var set_ap_value: bool = false
var cap_ap_value: bool = false

func _execute(_metadata: Dictionary[String, Variant]) -> void:
	var player_id: int = board.state.get_player_id_by_side(side)
	if set_ap_value:
		board.state.set_player_ap(player_id, amount)
	elif cap_ap_value:
		if board.state.get_current_ap() > amount:
			board.state.set_player_ap(player_id, amount)
	else:
		board.state.add_player_ap(player_id, amount)
	board.ui.update_resource_value(board.state.get_current_ap())


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	amount = details['amount']
	side = details['side']

	if details.has("set"):
		set_ap_value = details["set"]
	if details.has("cap"):
		cap_ap_value = details["cap"]
