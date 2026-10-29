class_name AssassinationTriggerEditor
extends BaseTriggerTypeEditor

func fill_trigger_data(new_trigger_name: String, new_trigger_data: Dictionary[String, Variant]) -> void:
	super.fill_trigger_data(new_trigger_name, new_trigger_data)

	$"vip/x".set_text("")
	$"vip/y".set_text("")
	$"unit_type/unit_type_input".set_text("")

	if trigger_data.has("details"):
		if trigger_data["details"].has("vip"):
			$"vip/x".set_text(str(int(trigger_data["details"]["vip"][0])))
			$"vip/y".set_text(str(int(trigger_data["details"]["vip"][1])))

		if trigger_data["details"].has("type"):
			$"unit_type/unit_type_input".set_text(trigger_data["details"]["type"])


func _compile_trigger_data() -> Dictionary[String, Variant]:
	var x: String = $"vip/x".get_text()
	var y: String = $"vip/y".get_text()
	var unit_type: String = $"unit_type/unit_type_input".get_text()

	trigger_data["details"] = {}

	if x != "" and y != "":
		trigger_data["details"]["vip"] = [int(x), int(y)]
	if unit_type != "":
		trigger_data["details"]["type"] = unit_type

	return trigger_data


func _on_text_changed(_new_text: String) -> void:
	_emit_updated_signal()


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")

	var vip_position: Array[int] = []
	if trigger_data["details"].has("vip"):
		vip_position = trigger_data["details"]["vip"]

	picker_requested.emit({
		"type": "position",
		"position": vip_position,
		"trigger_name": trigger_name
	})


func _handle_picker_response(response: Dictionary[String, Variant], context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"vip/x".set_text(str(int(response.x)))
		$"vip/y".set_text(str(int(response.y)))
	if context["type"] == "unit_type":
		$"unit_type/unit_type_input".set_text(response)
	_emit_updated_signal()


func _on_unit_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "unit_type",
		"trigger_name": trigger_name
	})
