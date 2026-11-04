class_name StoryElementPickerListElement
extends Control


signal value_selected(element_value: String)


var element_value: String = ""


func set_element_value(new_element_value: String) -> void:
	element_value = new_element_value
	$"button/label".set_text(new_element_value)


func _on_button_pressed() -> void:
	value_selected.emit(element_value)
