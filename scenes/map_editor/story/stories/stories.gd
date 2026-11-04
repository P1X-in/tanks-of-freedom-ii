class_name StoriesPanel
extends Control


signal picker_requested(context: Dictionary[String, Variant])
@warning_ignore("unused_signal")
signal edit_requested(story_name: String)


@onready var listing_panel: StoriesListing = $Listing
@onready var story_panel: StoryPanel = $Story

var stories_data: Dictionary[String, Array] = {}


func _ready() -> void:
	listing_panel.story_created.connect(_on_new_story_created)
	listing_panel.page_load_requested.connect(_on_stories_page_load_request)
	listing_panel.edit_requested.connect(_on_story_edit_requested)
	listing_panel.story_removal_requested.connect(_on_story_removal_requested)

	story_panel.step_created.connect(_on_new_story_step_created)
	story_panel.page_load_requested.connect(_on_step_page_load_requested)
	story_panel.edit_requested.connect(_on_step_edit_requested)
	story_panel.step_data_updated.connect(_on_step_data_updated)
	story_panel.step_move_requested.connect(_on_step_move_requested)
	story_panel.step_removal_requested.connect(_on_story_step_removal_requested)
	story_panel.picker_requested.connect(_on_picker_requested)


func _switch_to_panel(panel: Node) -> void:
	listing_panel.hide()
	story_panel.hide()
	panel.show_panel()


func show_panel() -> void:
	show()


func ingest_stories_data(data: Dictionary[String, Array]) -> void:
	stories_data = data
	_on_stories_page_load_request(0)
	_switch_to_panel(listing_panel)


func compile_stories_data() -> Dictionary[String, Array]:
	return stories_data


func _on_back_button_pressed() -> bool:
	if story_panel.is_visible():
		_switch_to_panel(listing_panel)
		return true
	return false


func _get_sorted_stories_names() -> Array[String]:
	var stories_names: Array[String] = stories_data.keys()
	stories_names.sort()
	return stories_names


func _on_new_story_created(new_story_name: String) -> void:
	if new_story_name == "":
		return
	if not stories_data.has(new_story_name):
		stories_data[new_story_name] = []
	listing_panel.refresh_page(_get_sorted_stories_names())


func _on_stories_page_load_request(page_no: int) -> void:
	_switch_to_panel(listing_panel)
	listing_panel.show_page(_get_sorted_stories_names(), page_no)


func _on_story_edit_requested(story_name: String) -> void:
	_switch_to_panel(story_panel)
	_on_step_page_load_requested(story_name, 0)
	story_panel.clear_editor()


func _on_story_removal_requested(story_name: String) -> void:
	stories_data.erase(story_name)
	_switch_to_panel(listing_panel)
	listing_panel.refresh_page(_get_sorted_stories_names())


func _on_new_story_step_created(story_name: String) -> void:
	if not stories_data.has(story_name):
		return
	var new_step_no: int = stories_data[story_name].size()
	stories_data[story_name].append({
		"action": null,
		"delay": 0
	})
	story_panel.show_step_page(story_name, stories_data[story_name], new_step_no)
	story_panel.edit_step(new_step_no, stories_data[story_name][new_step_no])


func _on_step_page_load_requested(story_name: String, page_no: int) -> void:
	if stories_data.has(story_name):
		story_panel.show_page(story_name, Dict.arr_dict(stories_data[story_name]), page_no)


func _on_step_edit_requested(story_name: String, step_no: int) -> void:
	if stories_data.has(story_name):
		story_panel.edit_step(step_no, Dict.map_variant(stories_data[story_name][step_no]))


func _on_step_data_updated(story_name: String, step_no: int, step_data: Dictionary[String, Variant]) -> void:
	if stories_data.has(story_name):
		stories_data[story_name][step_no] = step_data
		story_panel.refresh_page(story_name, Dict.arr_dict(stories_data[story_name]), false)


func _on_step_move_requested(story_name: String, step_no: int, new_step_no: int) -> void:
	if stories_data.has(story_name):
		var step_data: Dictionary[String, Variant] = stories_data[story_name].pop_at(step_no)
		new_step_no = clamp(new_step_no, 0, stories_data[story_name].size())
		stories_data[story_name].insert(new_step_no, step_data)
		story_panel.show_step_page(story_name, stories_data[story_name], new_step_no)
		story_panel.edit_step(new_step_no, stories_data[story_name][new_step_no])


func _on_story_step_removal_requested(story_name: String, step_no: int) -> void:
	if stories_data.has(story_name):
		stories_data[story_name].remove_at(step_no)
		story_panel.refresh_page(story_name, stories_data[story_name])


func _on_picker_requested(context: Dictionary[String, Variant]) -> void:
	context["tab"] = "stories"
	if context.has("story_name"):
		if stories_data.has(context["story_name"]):
			context["step_action"] = stories_data[context["story_name"]][context["step_no"]]["action"]
	picker_requested.emit(context)


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	story_panel._handle_picker_response(response, context)
