class_name BaseScriptingTrigger


var board: GameBoard = null
var outcome: BaseStoryOutcome = null
var suspended: bool = false
var observed_event_type: Array[String] = []
var one_off: bool = false


func observe(event: BaseAILogicEvent) -> void:
	if suspended:
		return

	_observe(event)

func _observe(_event: BaseAILogicEvent) -> void:
	return


func execute_outcome(event: BaseAILogicEvent) -> void:
	_execute_outcome(event)
	if one_off:
		deactivate()


func _execute_outcome(event: BaseAILogicEvent) -> void:
	outcome.execute(_get_outcome_metadata(event))


func _get_outcome_metadata(_event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {}


func ingest_details(_details: Dictionary[String, Variant]) -> void:
	return


func activate() -> void:
	suspended = false


func deactivate() -> void:
	suspended = true


func get_save_data() -> Dictionary[String, Variant]:
	return {
		"suspended": suspended
	}


func restore_from_state(state: Dictionary[String, Variant]) -> void:
	suspended = state["suspended"]
