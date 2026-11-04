class_name ObjectiveOutcome
extends BaseStoryOutcome


var slot: int = -1
var text: String = ""
var clear: bool = false


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	if clear:
		if slot != null:
			board.ui.objectives.clear_objective_slot(slot)
		else:
			board.ui.objectives.clear()
	else:
		board.ui.objectives.set_objective_slot(slot, text)
		board.ui.objectives.flash()

func _ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has('slot'):
		slot = details['slot']
	if details.has('text'):
		text = details['text']
	if details.has('clear'):
		clear = details['clear']
