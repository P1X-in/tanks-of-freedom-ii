class_name AbilityTrigger
extends BaseScriptingTrigger


func _init() -> void:
	observed_event_type = ['ability_used']


func _observe(event: BaseAILogicEvent) -> void:
	if not event.consumed:
		event.consumed = true
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'ability' : event.ability,
		'target' : event.target
	}
