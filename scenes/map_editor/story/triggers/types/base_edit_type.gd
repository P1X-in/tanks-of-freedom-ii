extends Control
class_name BaseTriggerTypeEditor


var trigger_name: String
var trigger_data: Dictionary[String, Variant]

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"


signal trigger_data_updated(trigger_name: String, trigger_data: Dictionary[String, Variant])
signal trigger_removal_requested(trigger_name: String)
signal picker_requested(context: Dictionary[String, Variant])

func show_panel() -> void:
	show()


func fill_trigger_data(new_trigger_name: String, new_trigger_data: Dictionary[String, Variant]) -> void:
	trigger_name = new_trigger_name
	trigger_data = new_trigger_data

	if not trigger_data.has("one_off"):
		trigger_data["one_off"] = false

	$"name".set_text(trigger_name)
	$"type".set_text(trigger_data["type"])

	if trigger_data["story"] != null:
		$"story".set_text(trigger_data["story"])
	else:
		$"story".set_text("")

	if trigger_data["one_off"]:
		$"oneoff_button/label".set_text("TR_ON")
	else:
		$"oneoff_button/label".set_text("TR_OFF")


func _emit_updated_signal() -> void:
	trigger_data_updated.emit(trigger_name, _compile_trigger_data())


func _compile_trigger_data() -> Dictionary[String, Variant]:
	return trigger_data


func _on_delete_button_pressed() -> void:
	audio.play("menu_click")
	trigger_removal_requested.emit(trigger_name)


func _on_change_button_pressed() -> void:
	audio.play("menu_click")
	trigger_data["type"] = null
	_emit_updated_signal()


func _on_story_button_pressed() -> void:
	audio.play("menu_click")
	picker_requested.emit({
		"type": "story",
		"trigger_name": trigger_name
	})


func _on_oneoff_button_pressed() -> void:
	audio.play("menu_click")
	trigger_data["one_off"] = not trigger_data["one_off"]
	if trigger_data["one_off"]:
		$"oneoff_button/label".set_text("TR_ON")
	else:
		$"oneoff_button/label".set_text("TR_OFF")
	_emit_updated_signal()


func _handle_picker_response(response: Dictionary[String, Variant], context: Dictionary[String, Variant]) -> void:
	if context["type"] == "story":
		trigger_data["story"] = response
		$"story".set_text(response)
		_emit_updated_signal()
