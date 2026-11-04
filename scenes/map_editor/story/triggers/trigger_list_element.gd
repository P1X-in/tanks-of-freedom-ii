class_name TriggerListElement
extends Control


signal edit_requested(trigger_name: String)


var trigger_name: String = ""


func set_trigger_name(new_trigger_name: String) -> void:
	trigger_name = new_trigger_name
	$"Label".set_text(new_trigger_name)


func _on_edit_button_pressed() -> void:
	edit_requested.emit(trigger_name)
