class_name SettingText
extends BaseSetting


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var settings: GameSettings = $"/root/Settings"

@onready var label: Label = $"label"
@onready var text_input: LineEdit = $"text"

@export var unavailable: bool = false
@export var option_name: String = ""
@export var option_key: String = ""
@export var help_tip: String = ""
@export var placeholder: String = ""
@export var is_int: bool = true

func _ready() -> void:
	label.set_text(option_name)
	_read_setting()
	text_input.set_editable(not unavailable)
	text_input.set_placeholder(placeholder)


func _read_setting() -> void:
	var value: Variant = settings.get_option(option_key)

	if is_int:
		value = int(value)

	text_input.set_text(str(value))


func _on_text_text_changed(_text: String) -> void:
	var new_value: String = text_input.get_text()
	if is_int:
		settings.set_option(option_key, new_value.to_int())
	else:
		settings.set_option(option_key, new_value)
	audio.play("menu_click")


func _show_help() -> void:
	if help_tip != "":
		help_requested.emit(help_tip)
	else:
		_clear_help()


func _clear_help() -> void:
	clear_help_requested.emit()
