class_name MapButton
extends TextureButton


@onready var label: Label = $"label"
@onready var downloads_label: Label = $"downloads"

var map_name: String
var online_id: String
var downloads: int

var bound_object: Object = null
var bound_method: String = ""

var focus_object: Object = null
var focus_method: String = ""


func _ready() -> void:
	var _error: Error = connect("pressed", _on_button_pressed)
	label.set_message_translation(false)
	label.notification(NOTIFICATION_TRANSLATION_CHANGED)


func fill_data(fill_name: String, map_online_id: String, downloads_amount: int = -1) -> void:
	map_name = fill_name
	online_id = map_online_id
	downloads = downloads_amount

	refresh_label()


func refresh_label() -> void:
	var new_text: String = map_name

	if online_id != null and online_id != "":
		new_text = online_id + " - " + new_text

	label.set_text(new_text)
	if downloads != null and downloads != -1:
		downloads_label.show()
		downloads_label.set_text(str(downloads))
	else:
		downloads_label.hide()


func bind_method(new_object: Object, new_method: String) -> void:
	bound_object = new_object
	bound_method = new_method


func bind_focus(new_object: Object, new_method: String) -> void:
	focus_object = new_object
	focus_method = new_method


func _get_map_id() -> String:
	if online_id == null or online_id == "":
		return map_name
	return online_id


func _on_button_pressed() -> void:
	if bound_object != null:
		bound_object.call_deferred(bound_method, _get_map_id())


func _on_focus_entered() -> void:
	if focus_object != null:
		focus_object.call_deferred(focus_method, _get_map_id())


func _on_mouse_entered() -> void:
	_on_focus_entered()
