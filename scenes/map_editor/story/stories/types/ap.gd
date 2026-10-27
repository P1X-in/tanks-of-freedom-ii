class_name ApActionEditor
extends BaseStepActionEditor

var set_amount: bool = false
var cap_amount: bool = false


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"player_side/side".set_text("")
	$"amount/amount".set_text("0")
	$"set/set_button/label".set_text("TR_OFF")
	$"cap/cap_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("side"):
			$"player_side/side".set_text(step_data["details"]["side"])

		if step_data["details"].has("amount"):
			$"amount/amount".set_text(str(step_data["details"]["amount"]))

		if step_data["details"].has("set"):
			set_amount = step_data["details"]["set"]
			if set_amount:
				$"set/set_button/label".set_text("TR_ON")
			else:
				$"set/set_button/label".set_text("TR_OFF")
		if step_data["details"].has("cap"):
			cap_amount = step_data["details"]["cap"]
			if cap_amount:
				$"cap/cap_button/label".set_text("TR_ON")
			else:
				$"cap/cap_button/label".set_text("TR_OFF")


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("side"):
			label += " " + requested_step_data["details"]["side"]
	return label


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var player_side: String = $"player_side/side".get_text()
	var amount: String = $"amount/amount".get_text()

	step_data["details"] = {}

	if player_side != "":
		step_data["details"]["side"] = player_side
	if amount != "":
		step_data["details"]["amount"] = int(amount)

	step_data["details"]["set"] = set_amount
	step_data["details"]["cap"] = cap_amount

	return step_data


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})


func _on_set_button_pressed() -> void:
	audio.play("menu_click")
	set_amount = not set_amount
	if set_amount:
		$"set/set_button/label".set_text("TR_ON")
	else:
		$"set/set_button/label".set_text("TR_OFF")
	_emit_updated_signal()


func _on_cap_button_pressed() -> void:
	audio.play("menu_click")
	cap_amount = not cap_amount
	if cap_amount:
		$"cap/cap_button/label".set_text("TR_ON")
	else:
		$"cap/cap_button/label".set_text("TR_OFF")
	_emit_updated_signal()
