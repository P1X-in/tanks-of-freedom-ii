class_name SettingOption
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


func _ready() -> void:
	label.set_text(option_name)
	_read_setting()
	button.set_disabled(unavailable)


func _read_setting() -> void:
	var value: Variant = settings.get_option(option_key)

	match value:
		null:
			button_label.set_text("???")
			button.set_disabled(true)
		true:
			button_label.set_text("TR_ON")
		false:
			button_label.set_text("TR_OFF")


func _on_toggle_button_pressed() -> void:
	settings.set_option(option_key, not settings.get_option(option_key))
	audio.play("menu_click")
	_read_setting()


func _show_help() -> void:
	if help_tip != "":
		help_requested.emit(help_tip)
	else:
		_clear_help()


func _clear_help() -> void:
	clear_help_requested.emit()
