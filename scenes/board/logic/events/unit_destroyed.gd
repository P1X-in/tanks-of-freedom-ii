class_name UnitDestroyedAILogicEvent
extends BaseAILogicEvent

func _init(new_type: String) -> void:
	super(new_type)


var unit_id: String
var unit_type: String
var unit_side: String
var attacker: BaseUnit
