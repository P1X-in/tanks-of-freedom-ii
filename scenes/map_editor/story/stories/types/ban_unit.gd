class_name BanUnitActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"where/x".set_text("")
	$"where/y".set_text("")
	$"ability/id".set_text("")
	$"ban/ban_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("where"):
			$"where/x".set_text(str(int(step_data["details"]["where"][0])))
			$"where/y".set_text(str(int(step_data["details"]["where"][1])))

		if step_data["details"].has("ability_id"):
			$"ability/id".set_text(str(int(step_data["details"]["ability_id"])))

		if step_data["details"].has("ban"):
			if step_data["details"]["ban"]:
				$"ban/ban_button/label".set_text("TR_ON")
			else:
				$"ban/ban_button/label".set_text("TR_OFF")

func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x: String = $"where/x".get_text()
	var y: String = $"where/y".get_text()
	var ability_id: String = $"ability/id".get_text()
	var ban: bool = false

	if step_data["details"].has("ban"):
		ban = step_data["details"]["ban"]

	step_data["details"] = {
		"ban": ban
	}

	if x != "" and y != "":
		step_data["details"]["where"] = [int(x), int(y)]
	if ability_id != "":
		step_data["details"]["ability_id"] = int(ability_id)

	return step_data


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")

	var vip_position: Array[int] = []
	if step_data["details"].has("where"):
		vip_position = step_data["details"]["where"]

	picker_requested.emit({
		"type": "position",
		"position": vip_position,
		"step_no": step_no
	})

func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"where/x".set_text(str(response.x))
		$"where/y".set_text(str(response.y))
	_emit_updated_signal()


func _on_ban_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("ban"):
		step_data["details"]["ban"] = false
	step_data["details"]["ban"] = not step_data["details"]["ban"]
	if step_data["details"]["ban"]:
		$"ban/ban_button/label".set_text("TR_ON")
	else:
		$"ban/ban_button/label".set_text("TR_OFF")
	_emit_updated_signal()
