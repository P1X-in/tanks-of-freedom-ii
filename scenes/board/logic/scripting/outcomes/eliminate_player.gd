class_name EliminatePlayerOutcome
extends BaseStoryOutcome


var winner: String = ""
var side: String = ""
var force_kill: bool = false


func _execute(metadata: Dictionary[String, Variant]) -> void:
	if side != "":
		board.state.eliminate_player(side)
		return

	var bunkers: Array[HQBuilding] = board.map.model.get_player_bunkers(metadata['old_side'])

	if bunkers.size() > 0 and not force_kill:
		return

	board.state.eliminate_player(metadata['old_side'])

	if board.state.count_alive_players() == 1 or board.state.count_alive_teams() == 1:
		if winner == null:
			winner = metadata['new_side']

		board.end_game(winner)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('winner'):
		winner = details['winner']
	if details.has('side'):
		side = details['side']
	if details.has('force'):
		force_kill = details['force']
