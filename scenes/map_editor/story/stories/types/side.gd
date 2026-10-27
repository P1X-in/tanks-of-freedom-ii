class_name SideActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"vip/x".set_text("")
	$"vip/y".set_text("")
	$"player_side/side".set_text("")

	if step_data.has("details"):
		if step_data["details"].has("who"):
			$"vip/x".set_text(str(step_data["details"]["who"][0]))
			$"vip/y".set_text(str(step_data["details"]["who"][1]))

		if step_data["details"].has("side"):
			$"player_side/side".set_text(step_data["details"]["side"])


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("side"):
			label += " " + requested_step_data["details"]["side"]
	return label


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x: String = $"vip/x".get_text()
	var y: String = $"vip/y".get_text()
	var player_side: String = $"player_side/side".get_text()

	step_data["details"] = {}

	if x != "" and y != "":
		step_data["details"]["who"] = [int(x), int(y)]
	if player_side != "":
		step_data["details"]["side"] = player_side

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


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"vip/x".set_text(str(response.x))
		$"vip/y".set_text(str(response.y))
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()
