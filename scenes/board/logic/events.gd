
class_name EventsManager

var event_templates: Dictionary[String, Resource] = {
	AILogicEventTypes.BUILDING_CAPTURED : preload("res://scenes/board/logic/events/building_captured.gd"),
	AILogicEventTypes.UNIT_SPAWNED : preload("res://scenes/board/logic/events/unit_spawned.gd"),
	AILogicEventTypes.UNIT_MOVED : preload("res://scenes/board/logic/events/unit_moved.gd"),
	AILogicEventTypes.UNIT_ATTACKED : preload("res://scenes/board/logic/events/unit_attacked.gd"),
	AILogicEventTypes.UNIT_DESTROYED : preload("res://scenes/board/logic/events/unit_destroyed.gd"),
	AILogicEventTypes.TURN_STARTED : preload("res://scenes/board/logic/events/turn_started.gd"),
	AILogicEventTypes.ABILITY_USED : preload("res://scenes/board/logic/events/ability_used.gd")
}

var observers: Dictionary[String, Array] = {}


func get_new_event(type: String) -> BaseAILogicEvent:
	if not event_templates.has(type):
		return null

	var new_event:BaseAILogicEvent = event_templates[type].new(type)
	return new_event


func register_observer(event_type: String, observer_object: BaseUILogicEventObserver, observer_method: String) -> void:
	if not observers.has(event_type):
		observers[event_type] = []

	observers[event_type].append({
		'observer_object' : observer_object,
		'observer_method' : observer_method
	})


func emit_event(event_object: BaseAILogicEvent) -> void:
	if observers.has(event_object.type):
		for observer: BaseUILogicEventObserver in observers[event_object.type]:
			if observer['observer_object'].suspended:
				continue
			observer['observer_object'].call(observer['observer_method'], event_object)


func emit_building_captured(building: BaseBuilding, old_side: String, new_side: String) -> void:
	var event: BuildingCapturedAILogicEvent = get_new_event(AILogicEventTypes.BUILDING_CAPTURED)
	event.building = building
	event.old_side = old_side
	event.new_side = new_side
	emit_event(event)


func emit_unit_attacked(attacker: BaseUnit, defender: BaseUnit) -> void:
	var event: UnitAttackedAILogicEvent = get_new_event(AILogicEventTypes.UNIT_ATTACKED)
	event.unit = defender
	event.attacker = attacker
	emit_event(event)


func emit_unit_destroyed(attacker: BaseUnit, defender_id: String, defender_type: String, defender_side: String) -> void:
	var event: UnitDestroyedAILogicEvent = get_new_event(AILogicEventTypes.UNIT_DESTROYED)
	event.unit_id = defender_id
	event.unit_side = defender_side
	event.unit_type = defender_type
	event.attacker = attacker
	emit_event(event)


func emit_unit_spawned(source: BaseBuilding, unit: BaseUnit) -> void:
	var event: UnitSpawnedAILogicEvent = get_new_event(AILogicEventTypes.UNIT_SPAWNED)
	event.source = source
	event.unit = unit
	emit_event(event)


func emit_ability_used(ability: UnitAbility, target: Vector2i) -> void:
	var event: AbilityUsedAILogicEvent = get_new_event(AILogicEventTypes.ABILITY_USED)
	event.ability = ability
	event.target = target
	emit_event(event)


func emit_turn_started(turn_no: int, player_id: int) -> void:
	var event: TurnStartedAILogicEvent = get_new_event(AILogicEventTypes.TURN_STARTED)
	event.turn_no = turn_no
	event.player_id = player_id
	emit_event(event)

func emit_unit_moved(unit: BaseUnit, start: AbstractMapTile, finish: AbstractMapTile) -> void:
	var event: UnitMovedAILogicEvent = get_new_event(AILogicEventTypes.UNIT_MOVED)
	event.unit = unit
	event.start = start
	event.finish = finish
	emit_event(event)
