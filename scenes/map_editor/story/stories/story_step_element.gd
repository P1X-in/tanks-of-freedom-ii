class_name StoryStepElement
extends Control


signal edit_requested(step_no: int)


var step_no: int = -1


func set_step_name(new_step_no: int, label: String) -> void:
	step_no = new_step_no
	$"Label".set_text(str(new_step_no) + " - " + str(label))


func _on_edit_button_pressed() -> void:
	edit_requested.emit(step_no)
