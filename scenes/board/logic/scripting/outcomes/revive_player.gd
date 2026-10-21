class_name RevivePlayerOutcome
extends BaseStoryOutcome


var side: String


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	board.state.revive_player(side)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	side = details['side']
