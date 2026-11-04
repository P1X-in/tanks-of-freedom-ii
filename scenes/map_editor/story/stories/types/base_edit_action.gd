extends Control
class_name BaseStepActionEditor


var step_no: int
var step_data: Dictionary[String, Variant]

@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

signal step_data_updated(step_no: int, step_data: Dictionary[String, Variant])
signal step_move_requested(step_no: int, new_step_no: int)
signal step_removal_requested(step_no: int)
@warning_ignore("unused_signal")
signal picker_requested(context: Dictionary[String, Variant])


func show_panel() -> void:
	show()


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	step_no = new_step_no
	step_data = new_step_data

	if not step_data.has("delay"):
		step_data["delay"] = 0.0

	$"delay/delay".set_text(str(step_data["delay"]))
	$"step_no/no".set_text(str(step_no))
	$"action".set_text(step_data["action"])


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	return requested_step_data["action"]


func _emit_updated_signal() -> void:
	step_data_updated.emit(step_no, _compile_step_data())


func _compile_step_data() -> Dictionary[String, Variant]:
	var delay: String = $"delay/delay".get_text()

	if delay != "":
		step_data["delay"] = float(delay)

	return step_data


func _on_text_changed(_new_text: String) -> void:
	_emit_updated_signal()

func _on_delete_button_pressed() -> void:
	audio.play("menu_click")
	step_removal_requested.emit(step_no)


func _on_change_button_pressed() -> void:
	audio.play("menu_click")
	step_data["action"] = null
	_emit_updated_signal()


func _handle_picker_response(_response: Variant, _context: Dictionary[String, Variant]) -> void:
	return


func _on_move_button_pressed() -> void:
	audio.play("menu_click")
	var new_step_no: String = $"step_no/no".get_text()
	if new_step_no != "":
		var new_step_i: int = int(new_step_no)
		if step_no != new_step_i:
			step_move_requested.emit(step_no, new_step_i)
