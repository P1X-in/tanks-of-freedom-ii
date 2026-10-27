class_name TerrainAddActionEditor
extends BaseStepActionEditor


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"where/x".set_text("")
	$"where/y".set_text("")
	$"tile_type/tile_type".set_text("")
	$"template/template".set_text("")
	$"player_side/side".set_text("")
	$"rotation/rotation".set_text("")
	$"smoke/smoke_button/label".set_text("TR_OFF")

	if step_data.has("details"):
		if step_data["details"].has("where"):
			$"where/x".set_text(str(step_data["details"]["where"][0]))
			$"where/y".set_text(str(step_data["details"]["where"][1]))

		if step_data["details"].has("type"):
			$"tile_type/tile_type".set_text(step_data["details"]["type"])

		if step_data["details"].has("template"):
			$"template/template".set_text(step_data["details"]["template"])

		if step_data["details"].has("side"):
			$"player_side/side".set_text(step_data["details"]["side"])

		if step_data["details"].has("rotation"):
			$"rotation/rotation".set_text(str(step_data["details"]["rotation"]))

		if step_data["details"].has("smoke"):
			if step_data["details"]["smoke"]:
				$"smoke/smoke_button/label".set_text("TR_ON")
			else:
				$"smoke/smoke_button/label".set_text("TR_OFF")

func build_step_label(requested_step_data: Dictionary[String, Variant]) -> String:
	var label: String = requested_step_data["action"]
	if requested_step_data.has("details"):
		if requested_step_data["details"].has("template"):
			label += " " + requested_step_data["details"]["template"]
	return label

func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var x: String = $"where/x".get_text()
	var y: String = $"where/y".get_text()
	var tile_type: String = $"tile_type/tile_type".get_text()
	var template: String = $"template/template".get_text()
	var player_side: String = $"player_side/side".get_text()
	var unit_rotation: String = $"rotation/rotation".get_text()
	var smoke: bool = false

	if step_data["details"].has("smoke"):
		smoke = step_data["details"]["smoke"]

	step_data["details"] = {
		"smoke": smoke
	}

	if x != "" and y != "":
		step_data["details"]["where"] = [int(x), int(y)]
	if tile_type != "":
		step_data["details"]["type"] = tile_type
	if template != "":
		step_data["details"]["template"] = template
	if player_side != "":
		step_data["details"]["side"] = player_side
	if unit_rotation != "":
		step_data["details"]["rotation"] = int(unit_rotation)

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


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"step_no": step_no
	})

func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"where/x".set_text(str(response.x))
		$"where/y".set_text(str(response.y))
	if context["type"] == "tile_type":
		$"tile_type/tile_type".set_text(response)
	if context["type"] == "template":
		$"template/template".set_text(response)
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()


func _on_type_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "tile_type",
		"step_no": step_no
	})


func _on_template_picker_button_pressed() -> void:
	audio.play("menu_click")

	var type: String = ""
	if step_data["details"].has("type"):
		type =  step_data["details"]["type"]
	picker_requested.emit({
		"type": "template",
		"tile_type": type,
		"step_no": step_no
	})


func _on_smoke_button_pressed() -> void:
	audio.play("menu_click")
	if not step_data["details"].has("smoke"):
		step_data["details"]["smoke"] = false
	step_data["details"]["smoke"] = not step_data["details"]["smoke"]
	if step_data["details"]["smoke"]:
		$"smoke/smoke_button/label".set_text("TR_ON")
	else:
		$"smoke/smoke_button/label".set_text("TR_OFF")
	_emit_updated_signal()
