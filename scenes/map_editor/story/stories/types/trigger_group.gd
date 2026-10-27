class_name TriggerGroupActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"trigger/trigger".set_text("")
	$"group/group".set_text("")
	$"trigger_action/trigger_action".set_text("")

	if step_data.has("details"):
		if step_data["details"].has("name"):
			$"trigger/trigger".set_text(step_data["details"]["name"])

		if step_data["details"].has("group"):
			$"group/group".set_text(step_data["details"]["group"])
		if step_data["details"].has("action"):
			$"trigger_action/trigger_action".set_text(str(step_data["details"]["action"]))


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var trigger: String = $"trigger/trigger".get_text()
	var group: String = $"group/group".get_text()
	var trigger_action: String = $"trigger_action/trigger_action".get_text()

	step_data["details"] = {}

	if trigger != "":
		step_data["details"]["name"] = trigger
	if group != "":
		step_data["details"]["group"] = group
	if trigger_action != "":
		step_data["details"]["action"] = trigger_action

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
