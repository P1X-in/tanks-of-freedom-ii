class_name TypeSelectorClass
extends Control


var step_no: int
var step_data: Dictionary[String, Variant]

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

signal step_data_updated(step_no: int, step_data: Dictionary[String, Variant])
@warning_ignore("unused_signal")
signal step_move_requested(step_no: int, new_step_no: int)
@warning_ignore("unused_signal")
signal step_removal_requested(step_no: int)
@warning_ignore("unused_signal")
signal picker_requested(context: Dictionary[String, Variant])


func _ready() -> void:
	for button: TextureButton in $"buttons".get_children():
		button.pressed.connect(_on_type_pressed.bind(button))


func show_panel() -> void:
	show()


func _on_type_pressed(button: TextureButton) -> void:
	audio.play("menu_click")
	step_data["action"] = str(button.name)
	step_data_updated.emit(step_no, step_data)


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	step_no = new_step_no
	step_data = new_step_data
