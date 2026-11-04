class_name TriggersListing
extends Control


const PAGE_SIZE: int = 10


signal trigger_created(new_trigger_name: String)
signal page_load_requested(page_no: int)
signal edit_requested(trigger_name: String)
signal trigger_data_updated(trigger_name: String, trigger_data: Dictionary[String, Variant])
signal trigger_removal_requested(trigger_name: String)
signal picker_requested(context: Dictionary[String, Variant])


@onready var prev_button: TextureButton = $"list_prev"
@onready var next_button: TextureButton = $"list_next"
@onready var add_button: TextureButton = $"new_trigger/add_button"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

var list_elements: Array[TriggerListElement] = []
var current_page: int = 0

var edit_panels: Dictionary[String, Control] = {}


func _ready() -> void:
	for element: TriggerListElement in $"elements".get_children():
		list_elements.append(element)
		element.edit_requested.connect(_on_edit_requested)
	for edit_panel: Control in $"edit_panels".get_children():
		edit_panels[str(edit_panel.name)] = edit_panel
		edit_panel.hide()
		edit_panel.trigger_data_updated.connect(_on_trigger_data_updated)
		edit_panel.trigger_removal_requested.connect(_on_trigger_removal_requested)
		edit_panel.picker_requested.connect(_on_picker_requested)


func _hide_edit_panels() -> void:
	for edit_panel: Control in edit_panels.values():
		edit_panel.hide()


func _switch_to_edit_panel(panel_name: String, trigger_name: String, trigger_data: Dictionary[String, Variant]) -> void:
	_hide_edit_panels()
	if edit_panels.has(panel_name):
		edit_panels[panel_name].show_panel()
		edit_panels[panel_name].fill_trigger_data(trigger_name, trigger_data)
	else:
		print("Unsupported trigger type: " + panel_name + " for " + trigger_name)


func show_panel() -> void:
	show()


func _clear_page() -> void:
	for element: TriggerListElement in list_elements:
		element.hide()


func _slice_page(names_list: Array[String], page_no: int) -> Array[String]:
	var paging: Array[Variant] = _normalize_page_no(names_list.size(), page_no)
	page_no = paging[0]

	return names_list.slice(page_no * PAGE_SIZE, (page_no + 1) * PAGE_SIZE)


func _fill_page(list_slice: Array[String]) -> void:
	var range_size: int = min(PAGE_SIZE, list_slice.size())
	for index: int in range(range_size):
		list_elements[index].set_trigger_name(list_slice[index])
		list_elements[index].show()


func _manage_buttons(list_size: int, page_no: int) -> void:
	var paging: Array[Variant] = _normalize_page_no(list_size, page_no)
	current_page = paging[0]
	if paging[0] == 0:
		prev_button.hide()
	else:
		prev_button.show()
	if paging[1]:
		next_button.hide()
	else:
		next_button.show()


func _normalize_page_no(list_size: int, page_no: int, index_search: int = -1) -> Array[Variant]:
	if list_size == 0:
		return [0, true]
	var page_overflow: int = list_size % PAGE_SIZE
	@warning_ignore("integer_division")
	var full_pages: int = (list_size - page_overflow) / PAGE_SIZE
	var all_pages: int = full_pages
	if (page_overflow > 0):
		all_pages += 1

	if index_search >= 0:
		@warning_ignore("integer_division")
		page_no = index_search / PAGE_SIZE

	page_no = max(page_no, 0)
	page_no = min(page_no, all_pages - 1)

	return [page_no, page_no == all_pages - 1]


func _find_trigger_page(names_list: Array[String], trigger_name: String) -> int:
	var index: int = names_list.find(trigger_name)
	var paging: Array[Variant] = _normalize_page_no(names_list.size(), 0, index)
	return paging[0]


func show_page(names_list: Array[String], page_no: int) -> void:
	_clear_page()
	_fill_page(_slice_page(names_list, page_no))
	_manage_buttons(names_list.size(), page_no)


func refresh_page(names_list: Array[String]) -> void:
	show_page(names_list, current_page)
	_switch_to_edit_panel("none", "", {})


func show_trigger_page(names_list: Array[String], trigger_name: String) -> void:
	show_page(names_list, _find_trigger_page(names_list, trigger_name))


func edit_trigger(trigger_name: String, trigger_data: Dictionary[String, Variant]) -> void:
	var edit_panel: String = "type_selector"
	if trigger_data["type"] != null and trigger_data["type"] != "":
		edit_panel = trigger_data["type"]
	_switch_to_edit_panel(edit_panel, trigger_name, trigger_data)


func _on_edit_requested(trigger_name: String) -> void:
	audio.play("menu_click")
	edit_requested.emit(trigger_name)


func _on_list_prev_pressed() -> void:
	audio.play("menu_click")
	page_load_requested.emit(current_page - 1)


func _on_list_next_pressed() -> void:
	audio.play("menu_click")
	page_load_requested.emit(current_page + 1)


func _on_add_button_pressed() -> void:
	audio.play("menu_click")
	trigger_created.emit($"new_trigger/name".get_text())


func _on_trigger_data_updated(trigger_name: String, trigger_data: Dictionary[String, Variant]) -> void:
	trigger_data_updated.emit(trigger_name, trigger_data)

	if edit_panels["type_selector"].is_visible() or trigger_data["type"] == null or trigger_data["type"] == "":
		edit_trigger(trigger_name, trigger_data)
		add_button.grab_focus()


func _on_trigger_removal_requested(trigger_name: String) -> void:
	trigger_removal_requested.emit(trigger_name)
	add_button.grab_focus()


func _on_picker_requested(context: Dictionary[String, Variant]) -> void:
	picker_requested.emit(context)


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	if context.has("trigger_type"):
		edit_panels[context["trigger_type"]]._handle_picker_response(response, context)
