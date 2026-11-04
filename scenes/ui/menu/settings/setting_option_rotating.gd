class_name SettingOptionRotating
extends BaseSetting


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var settings: GameSettings = $"/root/Settings"

@onready var label: Label = $"label"
@onready var button: TextureButton = $"toggle"
@onready var button_label: Label = $"toggle/label"

@export var unavailable: bool = false
@export var option_name: String = ""
@export var option_key: String = ""
@export var help_tip: String = ""
@export var available_values: Array[Variant] = ["first", "second"]


func _ready() -> void:
	label.set_text(option_name)
	_read_setting()
	button.set_disabled(unavailable)


func _read_setting() -> void:
	var value: Variant = settings.get_option(option_key)

	for known_value: Variant in available_values:
		if value == known_value:
			if known_value is String:
				button_label.set_text(known_value)
			else:
				button_label.set_text(str(int(known_value)))
			return

	button_label.set_text("???")
	button.set_disabled(true)


func _on_toggle_button_pressed() -> void:
	var value: Variant = settings.get_option(option_key)

	var index: int = available_values.find(value)

	if index < 0:
		return

	if (index + 1) < available_values.size():
		value = available_values[index + 1]
	else:
		value = available_values[0]

	settings.set_option(option_key, value)
	audio.play("menu_click")
	_read_setting()


func _show_help() -> void:
	if help_tip != "":
		help_requested.emit(help_tip)
	else:
		_clear_help()


func _clear_help() -> void:
	clear_help_requested.emit()
