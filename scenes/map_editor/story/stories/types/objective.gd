class_name ObjectiveActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"slot/slot".set_text("")
	$"text".set_text("")
	$"clear/clear_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("slot"):
			$"slot/slot".set_text(str(int(step_data["details"]["slot"])))

		if step_data["details"].has("clear"):
			if step_data["details"]["clear"]:
				$"clear/clear_button/label".set_text("TR_ON")
			else:
				$"clear/clear_button/label".set_text("TR_OFF")

		if step_data["details"].has("text"):
			$"text".set_text(step_data["details"]["text"])


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("slot"):
			label += " " + str(int(requested_step_data["details"]["slot"]))
	return label


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var slot: String = $"slot/slot".get_text()
	var text: String = $"text".get_text()
	var clear: bool = false

	if step_data["details"].has("clear"):
		clear = step_data["details"]["clear"]

	step_data["details"] = {
		"clear": clear
	}

	if slot != "":
		step_data["details"]["slot"] = slot
	if text != "":
		step_data["details"]["text"] = text

	return step_data


func _on_clear_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("clear"):
		step_data["details"]["clear"] = false
	step_data["details"]["clear"] = not step_data["details"]["clear"]
	if step_data["details"]["clear"]:
		$"ban/ban_button/label".set_text("TR_ON")
	else:
		$"ban/ban_button/label".set_text("TR_OFF")
	_emit_updated_signal()


func _on_text_area_changed() -> void:
	_emit_updated_signal()
