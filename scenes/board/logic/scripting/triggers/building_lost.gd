class_name BuildingLostTrigger
extends BaseScriptingTrigger


var building: BaseBuilding = null
var building_type: String = ""


func _observe(event: BaseAILogicEvent) -> void:
	if building != null and event.building == building:
		execute_outcome(event)
	elif building_type != "" and event.building.template_name == building_type:
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'old_side' : event.old_side,
		'new_side' : event.new_side
	}
