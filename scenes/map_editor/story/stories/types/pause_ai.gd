class_name PauseAiActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"vip/x".set_text("")
	$"vip/y".set_text("")
	$"pause/pause_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("who"):
			$"vip/x".set_text(str(step_data["details"]["who"][0]))
			$"vip/y".set_text(str(step_data["details"]["who"][1]))

		if step_data["details"].has("pause"):
			if step_data["details"]["pause"]:
				$"pause/pause_button/label".set_text("TR_ON")
			else:
				$"pause/pause_button/label".set_text("TR_OFF")


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x: String = $"vip/x".get_text()
	var y: String = $"vip/y".get_text()
	var pause: bool = false

	if step_data["details"].has("pause"):
		pause = step_data["details"]["pause"]

	step_data["details"] = {
		"pause": pause
	}

	if x != "" and y != "":
		step_data["details"]["who"] = [int(x), int(y)]

	return step_data


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")

	var vip_position: Array[int] = []
	if step_data["details"].has("who"):
		vip_position = step_data["details"]["who"]

	picker_requested.emit({
		"type": "position",
		"position": vip_position,
		"step_no": step_no
	})


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"vip/x".set_text(str(response.x))
		$"vip/y".set_text(str(response.y))
	_emit_updated_signal()


func _on_pause_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("pause"):
		step_data["details"]["pause"] = false
	step_data["details"]["pause"] = not step_data["details"]["pause"]
	if step_data["details"]["pause"]:
		$"pause/pause_button/label".set_text("TR_ON")
	else:
		$"pause/pause_button/label".set_text("TR_OFF")
	_emit_updated_signal()
