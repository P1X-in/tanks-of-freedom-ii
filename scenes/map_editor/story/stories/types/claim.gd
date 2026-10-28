class_name ClaimActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"what/x".set_text("")
	$"what/y".set_text("")
	$"player_side/side".set_text("")

	if step_data.has("details"):
		if step_data["details"].has("what"):
			$"what/x".set_text(str(step_data["details"]["what"][0]))
			$"what/y".set_text(str(step_data["details"]["what"][1]))
		if step_data["details"].has("side"):
			$"player_side/side".set_text(step_data["details"]["side"])


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x: String = $"what/x".get_text()
	var y: String = $"what/y".get_text()
	var player_side: String = $"player_side/side".get_text()

	step_data["details"] = {}

	if x != "" and y != "":
		step_data["details"]["what"] = [int(x), int(y)]
	if player_side != "":
		step_data["details"]["side"] = player_side

	return step_data


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")

	var vip_position: Array[int] = []
	if step_data["details"].has("what"):
		vip_position = step_data["details"]["what"]

	picker_requested.emit({
		"type": "position",
		"position": vip_position,
		"step_no": step_no
	})


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"what/x".set_text(str(response.x))
		$"what/y".set_text(str(response.y))
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()
