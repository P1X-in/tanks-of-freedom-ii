class_name UnitMovedAILogicEvent
extends BaseAILogicEvent

func _init(new_type: String) -> void:
	super(new_type)


var unit: BaseUnit
var start: AbstractMapTile
var finish: AbstractMapTile
