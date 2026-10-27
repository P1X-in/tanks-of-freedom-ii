class_name ScriptingManager


var board: GameBoard
var scripts: Dictionary[String, Dictionary]


var triggers: Dictionary[String, BaseScriptingTrigger] = {}
var trigger_groups: Dictionary[String, Dictionary] = {}


var trigger_templates: TriggerTempaltes = TriggerTempaltes.new()
var outcome_templates: OutcomesTemplates = OutcomesTemplates.new()


func ingest_scripts(board_object: GameBoard, incoming_scripts: Dictionary[String, Dictionary]) -> void:
	board = board_object
	scripts = incoming_scripts

	if scripts == null or scripts.is_empty() or scripts['triggers'].is_empty():
		_setup_basic_win_condition()
	else:
		for trigger_name: String in scripts['triggers']:
			if _is_trigger_valid(Dict.map_variant(scripts['triggers'][trigger_name])):
				triggers[trigger_name] = _setup_trigger(Dict.map_variant(scripts['triggers'][trigger_name]))
			else:
				print("Invalid trigger: ", trigger_name)


func _setup_basic_win_condition() -> void:
	_build_hq_lost_event(board.map.templates.MODERN_HQ)
	_build_hq_lost_event(board.map.templates.STEAMPUNK_HQ)
	_build_hq_lost_event(board.map.templates.FUTURISTIC_HQ)
	_build_hq_lost_event(board.map.templates.FEUDAL_HQ)
	board.ui.objectives.set_objective_slot(0, "Capture enemy HQ")


func _build_hq_lost_event(hq_type: String) -> void:
	var trigger: BuildingLostTrigger = trigger_templates.get_trigger('building_lost')
	var outcome: EliminatePlayerOutcome = outcome_templates.get_outcome('eliminate_player')

	trigger.outcome = outcome
	trigger.building_type = hq_type

	outcome.board = board

	board.events.register_observer(board.events.types.BUILDING_CAPTURED, trigger, 'observe')


func _is_trigger_valid(trigger_definition: Dictionary[String, Variant]) -> bool:
	if trigger_definition['type'] == null or trigger_definition['story'] == null:
		return false
	return true


func _setup_trigger(trigger_definition: Dictionary[String, Variant]) -> BaseScriptingTrigger:
	var new_trigger: BaseScriptingTrigger = trigger_templates.get_trigger(trigger_definition['type'])
	new_trigger.outcome = _build_outcome_story(trigger_definition['story'])

	new_trigger.board = board
	new_trigger.ingest_details(Dict.map_variant(trigger_definition['details']))

	if trigger_definition.has('one_off'):
		new_trigger.one_off = trigger_definition['one_off']

	for event_type: String in new_trigger.observed_event_type:
		board.events.register_observer(event_type, new_trigger, 'observe')

	return new_trigger


func _build_outcome_story(story_name: String) -> StoryOutcome:
	var story_definition: Array[Dictionary] = Dict.arr_dict(scripts['stories'][story_name])
	var new_story: StoryOutcome = outcome_templates.get_outcome('story')
	new_story.board = board

	for step: Dictionary[String, Variant] in story_definition:
		new_story.add_step(_build_outcome_story_step(Dict.map_variant(step)))

	return new_story


func _build_outcome_story_step(step_definition: Dictionary[String, Variant]) -> BaseStoryOutcome:
	var new_step: BaseStoryOutcome = outcome_templates.get_outcome(step_definition['action'])
	new_step.board = board
	if step_definition.has('details'):
		new_step.ingest_details(Dict.map_variant(step_definition['details']))
	if step_definition.has('delay'):
		new_step.delay = step_definition['delay']

	return new_step


func suspend_trigger(name: String, state: bool) -> void:
	if triggers.has(name):
		triggers[name].suspended = state


func add_to_group(group_name: String, trigger_name: String) -> void:
	if not trigger_groups.has("group_name"):
		trigger_groups[group_name] = {}

	trigger_groups[group_name][trigger_name] = true


func remove_from_group(group_name: String, trigger_name: String) -> void:
	if not trigger_groups.has("group_name"):
		trigger_groups[group_name] = {}

	trigger_groups[group_name][trigger_name] = false


func suspend_group(group_name: String, state: bool) -> void:
	if not trigger_groups.has("group_name"):
		return

	for trigger_name: String in trigger_groups[group_name].keys():
		if trigger_groups[group_name][trigger_name]:
			suspend_trigger(trigger_name, state)


func get_save_data() -> Dictionary[String, Variant]:
	var trigger_data: Dictionary[String, Variant] = {}

	for trigger_name: String in triggers.keys():
		trigger_data[trigger_name] = triggers[trigger_name].get_save_data()

	return {
		"triggers": trigger_data,
		"groups": trigger_groups
	}


func restore_from_state(state: Dictionary[String, Variant]) -> void:
	trigger_groups = Dict.map_dict(state["groups"])

	for trigger_name: String in state["triggers"].keys():
		triggers[trigger_name].restore_from_state(Dict.map_variant(state["triggers"][trigger_name]))
