class_name EndGameOutcome
extends BaseStoryOutcome


var winner: String = ""


func _execute(metadata: Dictionary[String, Variant]) -> void:
	if winner == "":
		winner = metadata['new_side']

	board.end_game(winner)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('winner'):
		winner = details['winner']
