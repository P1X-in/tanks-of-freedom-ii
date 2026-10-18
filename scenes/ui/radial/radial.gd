class_name RadialView
extends Node2D

signal close_requested

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var animations: AnimationPlayer = $"animations"
@onready var label_node: Node2D = $"label"
@onready var label_text: Label = $"label/label"

@export var analog_axis_x: JoyAxis = JOY_AXIS_LEFT_X
@export var analog_axis_y: JoyAxis = JOY_AXIS_LEFT_Y
@export var device_id: int = 0

var fields: Array[RadialFieldView] = []
var focused_field: RadialFieldView = null

var mouse_mode: bool = false
var opening: bool = false

func _ready() -> void:
	fields = [
		$"fields/field1",
		$"fields/field2",
		$"fields/field3",
		$"fields/field4",
		$"fields/field5",
		$"fields/field6",
		$"fields/field7",
		$"fields/field8",
	]
	set_process_input(false)

	var index: int = 0
	while index < fields.size():
		fields[index].bind_radial(self, index)
		index += 1


func _input(event: InputEvent) -> void:
	if not get_window().has_focus():
		return

	var axis_value: Vector2 = Vector2()

	axis_value.x = Input.get_joy_axis(device_id, analog_axis_x)
	axis_value.y = Input.get_joy_axis(device_id, analog_axis_y)

	if axis_value.length() > 0.5:
		mouse_mode = false
		var angle: float = rad_to_deg(axis_value.angle()) + 112.5
		if angle < 0.0:
			angle += 360

		angle = int(round(angle))

		@warning_ignore("integer_division")
		var option: int = (int(angle) - (int(angle) % 45)) / 45

		focus_field(option)

		if event.is_action_pressed("ui_accept"):
			execute_focused_field()

	else:
		if not mouse_mode:
			unfocus_field()

	if event.is_action_released("mouse_click"):
		if is_field_focused():
			execute_focused_field()
		else:
			close_requested.emit()


func show_menu() -> void:
	opening = true
	animations.play("show")
	set_process_input(true)


func _show_menu_done() -> void:
	opening = false
	set_process_input(true)


func hide_menu() -> void:
	animations.play("hide")
	set_process_input(false)
	unfocus_field()


func set_field(icon: Node2D, new_label: String, index: int, new_bound_object: Object = null, new_bound_method: String = "", new_bound_args: Array[Variant] = []) -> void:
	fields[index].set_field(icon, new_label, new_bound_object, new_bound_method, new_bound_args)


func set_field_disabled(index: int, cooldown: String = "", ignore_disabled_state: bool = false) -> void:
	fields[index].set_disabled(cooldown)
	fields[index].ignore_disabled = ignore_disabled_state


func clear_field_disabled(index: int) -> void:
	fields[index].clear_disabled()


func clear_fields() -> void:
	for field: RadialFieldView in fields:
		field.clear()


func clear_field(index: int) -> void:
	fields[index].clear()


func focus_field(index: int) -> void:
	if index >= fields.size():
		return
	if fields[index].focused:
		return

	unfocus_field()

	if not fields[index].is_assigned():
		return

	fields[index].focus()
	show_label(fields[index].label)
	focused_field = fields[index]


func unfocus_field() -> void:
	if focused_field != null:
		focused_field.unfocus()
	hide_label()
	focused_field = null


func show_label(new_label: String) -> void:
	label_node.show()
	label_text.set_text(new_label)


func hide_label() -> void:
	label_node.hide()


func is_field_focused() -> bool:
	return focused_field != null


func execute_focused_field() -> void:
	if not is_field_focused():
		return

	if not is_visible():
		return

	audio.play("menu_click")
	focused_field.execute_bound_method()
