class_name TriggerOutcome
extends BaseStoryOutcome


var name: String = ""
var group: String = ""
var suspended: bool
var turns: int = -1


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	if group != "":
		board.scripting.suspend_group(group, suspended)
	elif name != "":
		board.scripting.suspend_trigger(name, suspended)

		if turns != -1:
			board.scripting.triggers[name].turn_no = board.state.turn + turns


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	suspended = details['suspended']
	if details.has("name"):
		name = details["name"]
	if details.has("group"):
		group = details["group"]
	if details.has("turns"):
		turns = details["turns"]
