class_name UseAbilityActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"who/x".set_text("")
	$"who/y".set_text("")
	$"which/which".set_text("")
	$"where/x".set_text("")
	$"where/y".set_text("")
	$"cooldown/cooldown_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("who"):
			$"who/x".set_text(str(step_data["details"]["who"][0]))
			$"who/y".set_text(str(step_data["details"]["who"][1]))

		if step_data["details"].has("which"):
			$"which/which".set_text(step_data["details"]["which"])

		if step_data["details"].has("where"):
			$"where/x".set_text(str(step_data["details"]["where"][0]))
			$"where/y".set_text(str(step_data["details"]["where"][1]))

		if step_data["details"].has("cooldown"):
			if step_data["details"]["cooldown"]:
				$"cooldown/cooldown_button/label".set_text("TR_ON")
			else:
				$"cooldown/cooldown_button/label".set_text("TR_OFF")


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x1: String = $"who/x".get_text()
	var y1: String = $"who/y".get_text()
	var which: String = $"which/which".get_text()
	var x2: String = $"where/x".get_text()
	var y2: String = $"where/y".get_text()
	var cooldown: bool = false

	if step_data["details"].has("cooldown"):
		cooldown = step_data["details"]["cooldown"]

	step_data["details"] = {
		"cooldown": cooldown
	}

	if x1 != "" and y1 != "":
		step_data["details"]["who"] = [int(x1), int(y1)]
	if which != "":
		step_data["details"]["which"] = which
	if x2 != "" and y2 != "":
		step_data["details"]["where"] = [int(x2), int(y2)]

	return step_data


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		if context.has("field_id"):
			if context["field_id"] == "who":
				_handle_picker_response_for_fields($"who/x", $"who/y", response)
			if context["field_id"] == "where":
				_handle_picker_response_for_fields($"where/x", $"where/y", response)


func _handle_picker_response_for_fields(input_x: LineEdit, input_y: LineEdit, response: Vector2i) -> void:
	input_x.set_text(str(response.x))
	input_y.set_text(str(response.y))
	_emit_updated_signal()


func _on_who_picker_button_pressed() -> void:
	_request_picker_for_fields("who", $"who/x", $"who/y")


func _on_where_picker_button_pressed() -> void:
	_request_picker_for_fields("where", $"where/x", $"where/y")

func _request_picker_for_fields(identifier: String, input_x: LineEdit, input_y: LineEdit) -> void:
	var x: String = input_x.get_text()
	var y: String = input_y.get_text()

	var current_position: Array[int] = []
	if x != "" and y != "":
		current_position = [int(x), int(y)]

	picker_requested.emit({
		"type": "position",
		"position": current_position,
		"step_no": step_no,
		"field_id": identifier
	})


func _on_cooldown_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("cooldown"):
		step_data["details"]["cooldown"] = false
	step_data["details"]["cooldown"] = not step_data["details"]["cooldown"]
	if step_data["details"]["cooldown"]:
		$"cooldown/cooldown_button/label".set_text("TR_ON")
	else:
		$"cooldown/cooldown_button/label".set_text("TR_OFF")
	_emit_updated_signal()
