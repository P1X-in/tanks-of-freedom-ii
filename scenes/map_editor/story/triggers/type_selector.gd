class_name TypeSelector
extends Control


var trigger_name: String
var trigger_data: Dictionary[String, Variant]

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"


signal trigger_data_updated(trigger_name: String, trigger_data: Dictionary[String, Variant])
@warning_ignore("unused_signal")
signal trigger_removal_requested(trigger_name: String)
@warning_ignore("unused_signal")
signal picker_requested(context: Dictionary[String, Variant])


func _ready() -> void:
	for button: TextureButton in $"buttons".get_children():
		button.pressed.connect(_on_type_pressed.bind(button))


func show_panel() -> void:
	show()

func _on_type_pressed(button: TextureButton) -> void:
	audio.play("menu_click")
	trigger_data["type"] = str(button.name)
	trigger_data_updated.emit(trigger_name, trigger_data)


func fill_trigger_data(new_trigger_name: String, new_trigger_data: Dictionary[String, Variant]) -> void:
	trigger_name = new_trigger_name
	trigger_data = new_trigger_data
