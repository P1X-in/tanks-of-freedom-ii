class_name TriggersPanel
extends Control


signal picker_requested(context: Dictionary[String, Variant])


@onready var listing_panel: TriggersListing = $Listing

var triggers_data: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	listing_panel.trigger_created.connect(_on_new_trigger_created)
	listing_panel.page_load_requested.connect(_on_triggers_page_load_request)
	listing_panel.edit_requested.connect(_on_trigger_edit_requested)
	listing_panel.trigger_data_updated.connect(_on_trigger_data_updated)
	listing_panel.trigger_removal_requested.connect(_on_trigger_removal_requested)
	listing_panel.picker_requested.connect(_on_picker_requested)


func _switch_to_panel(panel: Node) -> void:
	listing_panel.hide()
	panel.show_panel()


func show_panel() -> void:
	show()


func ingest_triggers_data(data: Dictionary[String, Dictionary]) -> void:
	triggers_data = data
	_on_triggers_page_load_request(0)
	_switch_to_panel(listing_panel)
	listing_panel._hide_edit_panels()


func compile_triggers_data() -> Dictionary[String, Dictionary]:
	return triggers_data


func _get_sorted_trigger_names() -> Array[String]:
	var trigger_names: Array[String] = triggers_data.keys()
	trigger_names.sort()
	return trigger_names


func _on_new_trigger_created(new_trigger_name: String) -> void:
	if new_trigger_name == "":
		return
	if not triggers_data.has(new_trigger_name):
		triggers_data[new_trigger_name] = {
			"details": {},
			"one_off": true,
			"story": null,
			"type": null
		}
	listing_panel.show_trigger_page(_get_sorted_trigger_names(), new_trigger_name)
	listing_panel.edit_trigger(new_trigger_name, Dict.map_variant(triggers_data[new_trigger_name]))


func _on_triggers_page_load_request(page_no: int) -> void:
	listing_panel.show_page(_get_sorted_trigger_names(), page_no)


func _on_trigger_edit_requested(trigger_name: String) -> void:
	listing_panel.edit_trigger(trigger_name, Dict.map_variant(triggers_data[trigger_name]))


func _on_trigger_data_updated(trigger_name: String, trigger_data: Dictionary[String, Variant]) -> void:
	triggers_data[trigger_name] = trigger_data


func _on_trigger_removal_requested(trigger_name: String) -> void:
	triggers_data.erase(trigger_name)
	listing_panel.refresh_page(_get_sorted_trigger_names())


func _on_picker_requested(context: Dictionary[String, Variant]) -> void:
	context["tab"] = "triggers"
	if context.has("trigger_name"):
		if triggers_data.has(context["trigger_name"]):
			context["trigger_type"] = triggers_data[context["trigger_name"]]["type"]
	picker_requested.emit(context)


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	listing_panel._handle_picker_response(response, context)
