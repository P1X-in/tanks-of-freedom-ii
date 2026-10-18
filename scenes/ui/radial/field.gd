class_name RadialFieldView
extends Node2D

@onready var background: Sprite2D = $"background"
@onready var white_outline: Sprite2D = $"white"
@onready var disabled: Sprite2D = $"disabled"
@onready var cd_label: Label = $"disabled/cd"

var default_background: Color
var full_background: Color

var icon: Node2D = null
var label: String = ""

var focused: bool = false

var bound_object: Object = null
var bound_method: String = ""
var bound_args: Array[Variant] = []
var ignore_disabled: bool = false

var radial: RadialView
var index: int


func _ready() -> void:
	default_background = background.get_modulate()
	full_background = Color(1, 1, 1, 1)


func bind_radial(_radial: RadialView, _index: int) -> void:
	radial = _radial
	index = _index


func set_field(new_icon: Node2D, new_label: String, new_bound_object: Object = null, new_bound_method: String = "", new_bound_args: Array[Variant] = []) -> void:
	icon = new_icon
	label = new_label
	set_visible(true)

	if icon != null:
		$"icon_anchor".add_child(icon)

	bound_object = new_bound_object
	bound_method = new_bound_method
	bound_args = new_bound_args


func set_disabled(cooldown: String = "") -> void:
	disabled.show()

	if cooldown != "":
		cd_label.set_text(cooldown)
	else:
		cd_label.set_text("")


func clear_disabled() -> void:
	disabled.hide()


func clear() -> void:
	if icon != null:
		icon.queue_free()

	icon = null
	label = ""
	set_visible(false)
	disabled.hide()

	bound_object = null
	bound_method = ""
	bound_args = []
	ignore_disabled = false


func focus() -> void:
	background.set_modulate(full_background)
	white_outline.show()
	focused = true


func unfocus() -> void:
	background.set_modulate(default_background)
	white_outline.hide()
	focused = false


func is_assigned() -> bool:
	return label != ""


func execute_bound_method() -> void:
	if disabled.is_visible() and not ignore_disabled:
		return

	if bound_object != null:
		if bound_args.size() > 0:
			bound_object.call_deferred(bound_method, bound_args)
		else:
			bound_object.call_deferred(bound_method)


func _on_mouse_click_mouse_entered() -> void:
	radial.focus_field(index)
	radial.mouse_mode = true


func _on_mouse_click_mouse_exited() -> void:
	radial.unfocus_field()
