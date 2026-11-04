class_name TriggerActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"trigger/trigger".set_text("")
	$"suspended/suspended_button/label".set_text("TR_OFF")
	$"group/group".set_text("")
	$"turns/turns".set_text("")

	if step_data.has("details"):
		if step_data["details"].has("name"):
			$"trigger/trigger".set_text(step_data["details"]["name"])

		if step_data["details"].has("suspended"):
			if step_data["details"]["suspended"]:
				$"suspended/suspended_button/label".set_text("TR_ON")
			else:
				$"suspended/suspended_button/label".set_text("TR_OFF")

		if step_data["details"].has("group"):
			$"group/group".set_text(step_data["details"]["group"])
		if step_data["details"].has("turns"):
			$"turns/turns".set_text(str(step_data["details"]["turns"]))


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var trigger: String = $"trigger/trigger".get_text()
	var group: String = $"group/group".get_text()
	var turns: String = $"turns/turns".get_text()
	var suspended: bool = false

	if not step_data.has("details"):
		step_data["details"] = {}

	if step_data["details"].has("suspended"):
		suspended = step_data["details"]["suspended"]

	step_data["details"] = {
		"suspended": suspended
	}

	if trigger != "":
		step_data["details"]["name"] = trigger
	if group != "":
		step_data["details"]["group"] = group
	if turns != "":
		step_data["details"]["turns"] = int(turns)

	return step_data


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "trigger":
		$"trigger/trigger".set_text(response)
	_emit_updated_signal()


func _on_trigger_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "trigger",
		"step_no": step_no
	})


func _on_suspended_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data.has("details"):
		step_data["details"] = {}
	if not step_data["details"].has("suspended"):
		step_data["details"]["suspended"] = false
	step_data["details"]["suspended"] = not step_data["details"]["suspended"]
	if step_data["details"]["suspended"]:
		$"suspended/suspended_button/label".set_text("TR_ON")
	else:
		$"suspended/suspended_button/label".set_text("TR_OFF")
	_emit_updated_signal()
