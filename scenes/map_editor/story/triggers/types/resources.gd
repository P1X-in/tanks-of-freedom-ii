class_name ResourcesTriggerEditor
extends BaseTriggerTypeEditor


func fill_trigger_data(new_trigger_name: String, new_trigger_data: Dictionary[String, Variant]) -> void:
	super.fill_trigger_data(new_trigger_name, new_trigger_data)

	$"player_id/id".set_text("")
	$"player_side/side".set_text("")
	$"amount/amount".set_text("1")

	if trigger_data.has("details"):
		if trigger_data["details"].has("player"):
			$"player_id/id".set_text(str(int(trigger_data["details"]["player"])))

		if trigger_data["details"].has("player_side"):
			$"player_side/side".set_text(trigger_data["details"]["player_side"])

		if trigger_data["details"].has("amount"):
			$"amount/amount".set_text(str(int(trigger_data["details"]["amount"])))


func _compile_trigger_data() -> Dictionary[String, Variant]:
	var player_id: String = $"player_id/id".get_text()
	var player_side: String = $"player_side/side".get_text()
	var amount: String = $"amount/amount".get_text()

	trigger_data["details"] = {}

	if player_id != "":
		trigger_data["details"]["player"] = int(player_id)
	if player_side != "":
		trigger_data["details"]["player_side"] = player_side
	if amount != "":
		trigger_data["details"]["amount"] = int(amount)

	return trigger_data


func _on_text_changed(_new_text: String) -> void:
	_emit_updated_signal()


func _handle_picker_response(response: Dictionary[String, Variant], context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"trigger_name": trigger_name
	})
