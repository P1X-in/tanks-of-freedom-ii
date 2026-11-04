class_name SettingSlider
extends BaseSetting


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var settings: GameSettings = $"/root/Settings"

@onready var label: Label = $"label"
@onready var slider_value: Label = $"slider_value"
@onready var slider: HSlider = $"slider"

@export var option_name: String = ""
@export var option_key: String = ""
@export var help_tip: String = ""

@export var step: int = 1
@export var min_value: int = 0
@export var max_value: int = 10

var prepared: bool = false


func _ready() -> void:
	$slider.step = step
	$slider.max_value = max_value - min_value
	label.set_text(option_name)
	_read_setting()
	prepared = true


func _read_setting() -> void:
	var value: int = settings.get_option(option_key)
	value = maxi(0, value - min_value)

	slider_value.set_text(str(value + min_value))
	slider.set_value(value)


func _on_slider_value_changed(value: int) -> void:
	settings.set_option(option_key, int(value + min_value))
	if prepared:
		audio.play("menu_click")
	slider_value.set_text(str(int(value + min_value)))


func _show_help() -> void:
	if help_tip != "":
		help_requested.emit(help_tip)
	else:
		_clear_help()


func _clear_help() -> void:
	clear_help_requested.emit()
