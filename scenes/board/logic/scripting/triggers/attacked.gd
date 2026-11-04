class_name AttackedTrigger
extends BaseScriptingTrigger


var unit: BaseUnit = null


func _init() -> void:
	observed_event_type = ['unit_attacked']


func _observe(event: BaseAILogicEvent) -> void:
	if event.unit == unit:
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'unit' : event.unit,
		'attacker' : event.attacker
	}


func set_vip(x: int, y: int) -> void:
	unit = board.map.model.get_tile2(x, y).unit.tile


func ingest_details(details: Dictionary[String, Variant]) -> void:
	set_vip(details['vip'][0], details['vip'][1])


func get_save_data() -> Dictionary[String, Variant]:
	var save_data: Dictionary[String, Variant] = super.get_save_data()
	save_data["unit"] = board.map.model.get_unit_position(unit)
	return save_data


func restore_from_state(state: Dictionary[String, Variant]) -> void:
	super.restore_from_state(state)
	if state["unit"] != null:
		set_vip(state["unit"][0], state["unit"][1])
