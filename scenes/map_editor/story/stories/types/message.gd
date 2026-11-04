class_name MessageActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"name/name".set_text("")
	$"portrait/portrait".set_text("")
	$"actor_side/side_button/label".set_text("TR_LEFT")
	$"colour/colour".set_text("")
	$"font/font".set_text("")
	$"sound/sound".set_text("")
	$"text".set_text("")

	if step_data.has("details"):
		if step_data["details"].has("name"):
			$"name/name".set_text(step_data["details"]["name"])
		if step_data["details"].has("portrait"):
			$"portrait/portrait".set_text(step_data["details"]["portrait"])

		if step_data["details"].has("side"):
			if step_data["details"]["side"] == "left":
				$"actor_side/side_button/label".set_text("TR_LEFT")
			if step_data["details"]["side"] == "right":
				$"actor_side/side_button/label".set_text("TR_RIGHT")

		if step_data["details"].has("colour"):
			$"colour/colour".set_text(step_data["details"]["colour"])
		if step_data["details"].has("font"):
			$"font/font".set_text(str(step_data["details"]["font_size"]))
		if step_data["details"].has("sound"):
			$"sound/sound".set_text(step_data["details"]["sound"])
		if step_data["details"].has("text"):
			$"text".set_text(step_data["details"]["text"])


func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("name"):
			label += " " + requested_step_data["details"]["name"]
	return label


func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var actor_name: String = $"name/name".get_text()
	var portrait: String = $"portrait/portrait".get_text()
	var actor_side: String = "left"
	var colour: String = $"colour/colour".get_text()
	var font: String = $"font/font".get_text()
	var sound: String = $"sound/sound".get_text()
	var text: String = $"text".get_text()

	if step_data["details"].has("side"):
		actor_side = step_data["details"]["side"]

	step_data["details"] = {
		"side": actor_side
	}

	if actor_name != "":
		step_data["details"]["name"] = actor_name
	if portrait != "":
		step_data["details"]["portrait"] = portrait
	if colour != "":
		step_data["details"]["colour"] = colour
	if font != "":
		step_data["details"]["font_size"] = int(font)
	if sound != "":
		step_data["details"]["sound"] = sound
	if text != "":
		step_data["details"]["text"] = text

	return step_data


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "side":
		$"colour/colour".set_text(response)
	if context["type"] == "portrait":
		$"portrait/portrait".set_text(response)
	if context["type"] == "sound":
		$"sound/sound".set_text(response)
	_emit_updated_signal()


func _on_portrait_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "portrait",
		"step_no": step_no
	})


func _on_side_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("side"):
		step_data["details"]["side"] = "left"

	if step_data["details"]["side"] == "left":
		step_data["details"]["side"] = "right"
		$"actor_side/side_button/label".set_text("TR_RIGHT")
	else:
		step_data["details"]["side"] = "left"
		$"actor_side/side_button/label".set_text("TR_LEFT")
	_emit_updated_signal()


func _on_colour_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})


func _on_sound_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "sound",
		"step_no": step_no
	})


func _on_text_area_changed() -> void:
	_emit_updated_signal()
