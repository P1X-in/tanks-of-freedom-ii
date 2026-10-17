class_name AbilityUsedAILogicEvent
extends BaseAILogicEvent

var consumed: bool = false

func _init(new_type: String) -> void:
	super(new_type)


var ability: UnitAbility
var target: Vector2i
