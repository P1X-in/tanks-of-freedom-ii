class_name TriggerGroupOutcome
extends BaseStoryOutcome


var name: String
var group: String
var action: String


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	if action == "add":
		board.scripting.add_to_group(group, name)
	elif action == "remove":
		board.scripting.remove_from_group(group, name)


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	name = details['name']
	group = details['group']
	action = details['action']
