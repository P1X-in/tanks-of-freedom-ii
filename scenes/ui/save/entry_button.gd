class_name SaveListEntry
extends TextureButton


@onready var label: Label = $"label"
@onready var stars: Node2D = $"stars"

var save_id: int
var map_name: String
var turn_no: int
var created_at: Dictionary[String, int]

var bound_object: Object = null
var bound_method: String = ""


func _ready() -> void:
	hide_stars()
	label.set_message_translation(false)
	label.notification(NOTIFICATION_TRANSLATION_CHANGED)


func fill_data(fill_name: String, map_save_id: int, map_turn_no: int, map_created_at: Dictionary[String, int]) -> void:
	map_name = fill_name
	save_id = map_save_id
	turn_no = map_turn_no
	created_at = map_created_at

	refresh_label()


func refresh_label() -> void:
	var new_text: String = map_name + " - " + tr("TR_TURN") + " " + str(turn_no) + " - "
	new_text += str(created_at["year"]) + "-" + str(created_at["month"]) + "-" + str(created_at["day"])
	new_text += " " + str(created_at["hour"]) + ":"
	if created_at["minute"] < 10:
		new_text += "0"
	new_text += str(created_at["minute"])
	label.set_text(new_text)


func bind_method(new_object: Object, new_method: String) -> void:
	bound_object = new_object
	bound_method = new_method


func _on_button_pressed() -> void:
	if bound_object != null:
		bound_object.call_deferred(bound_method, save_id, self)
		show_stars()


func show_stars() -> void:
	stars.show()


func hide_stars() -> void:
	stars.hide()
