class_name UnitAttackedAILogicEvent
extends BaseAILogicEvent


func _init(new_type: String) -> void:
	super(new_type)

var unit: BaseUnit
var attacker: BaseUnit
