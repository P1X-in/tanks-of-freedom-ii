class_name HeroAbilityActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"player_side/side".set_text("")
	$"ban/ban_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("side"):
			$"player_side/side".set_text(step_data["details"]["side"])

		if step_data["details"].has("suspended"):
			if step_data["details"]["suspended"]:
				$"ban/ban_button/label".set_text("TR_ON")
			else:
				$"ban/ban_button/label".set_text("TR_OFF")


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("side"):
			label += " " + requested_step_data["details"]["side"]
	return label


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var player_side: String = $"player_side/side".get_text()
	var ban: bool = false

	if step_data["details"].has("suspended"):
		ban = step_data["details"]["suspended"]

	step_data["details"] = {
		"suspended": ban
	}

	if player_side != "":
		step_data["details"]["side"] = player_side

	return step_data


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()


func _on_ban_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("suspended"):
		step_data["details"]["suspended"] = false
	step_data["details"]["suspended"] = not step_data["details"]["suspended"]
	if step_data["details"]["suspended"]:
		$"ban/ban_button/label".set_text("TR_ON")
	else:
		$"ban/ban_button/label".set_text("TR_OFF")
	_emit_updated_signal()
