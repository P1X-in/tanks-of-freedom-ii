class_name TargetVipOutcome
extends BaseStoryOutcome


var trigger_id: String
var vip: Array[int]


func _execute(_metadata: Dictionary[String, Variant]) -> void:
	board.scripting.triggers[trigger_id].set_vip(vip[0], vip[1])


func _ingest_details(details: Dictionary[String, Variant]) -> void:
	trigger_id = details['trigger_id']
	vip = details['vip']
