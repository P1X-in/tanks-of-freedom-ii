class_name AssassinationTrigger
extends BaseScriptingTrigger


var vip_id: int = -1
var vip: BaseUnit = null
var unit_type: String = ""


func _init() -> void:
	observed_event_type = ['unit_destroyed']


func _observe(event: BaseAILogicEvent) -> void:
	if vip_id != -1 and event.unit_id == vip_id:
		vip = null
		execute_outcome(event)
	elif vip_id == -1 and event.unit_type == unit_type:
		execute_outcome(event)


func _get_outcome_metadata(event: BaseAILogicEvent) -> Dictionary[String, Variant]:
	return {
		'player_id' : board.state.get_player_id_by_side(event.unit_side),
		'side' : event.unit_side,
		'attacker' : event.attacker
	}


func set_vip(x: int, y: int) -> void:
	vip = board.map.model.get_tile2(x, y).unit.tile
	vip_id = vip.get_instance_id()


func ingest_details(details: Dictionary[String, Variant]) -> void:
	if details.has("vip"):
		set_vip(details['vip'][0], details['vip'][1])
	if details.has("type"):
		unit_type = details["type"]


func get_save_data() -> Dictionary[String, Variant]:
	var save_data: Dictionary[String, Variant] = super.get_save_data()
	if vip != null and not is_instance_valid(vip):
		vip = null
	save_data["vip"] = board.map.model.get_unit_position(vip)
	return save_data

func restore_from_state(state: Dictionary[String, Variant]) -> void:
	super.restore_from_state(state)
	if not state["vip"].is_empty():
		set_vip(state["vip"][0], state["vip"][1])
