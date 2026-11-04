class_name ClaimTriggerEditor
extends BaseTriggerTypeEditor


var current_index: int = 0
var tmp_x: String = ""
var tmp_y: String = ""


func fill_trigger_data(new_trigger_name: String, new_trigger_data: Dictionary[String, Variant]) -> void:
	super.fill_trigger_data(new_trigger_name, new_trigger_data)

	$"player_id/id".set_text("")
	$"player_side/side".set_text("")
	$"amount/amount".set_text("1")
	$"list/x".set_text("")
	$"list/y".set_text("")

	current_index = 0
	tmp_x = ""
	tmp_y = ""

	if trigger_data.has("details"):
		if trigger_data["details"].has("player"):
			$"player_id/id".set_text(str(int(trigger_data["details"]["player"])))

		if trigger_data["details"].has("player_side"):
			var side: Variant = trigger_data["details"]["player_side"]
			if side is Array:
				side = ",".join(side)
			$"player_side/side".set_text(side)

		if trigger_data["details"].has("amount"):
			$"amount/amount".set_text(str(int(trigger_data["details"]["amount"])))

		if trigger_data["details"].has("list"):
			if trigger_data["details"]["list"].size() > 0:
				_fill_list_item(0)
	_manage_list_buttons()


func _fill_list_item(index: int) -> void:
	var list_size: int = 0
	if trigger_data["details"].has("list"):
		list_size = trigger_data["details"]["list"].size()

	current_index = index
	if index < list_size:
		$"list/x".set_text(str(int(trigger_data["details"]["list"][index][0])))
		$"list/y".set_text(str(int(trigger_data["details"]["list"][index][1])))
	else:
		$"list/x".set_text(tmp_x)
		$"list/y".set_text(tmp_y)
	_manage_list_buttons()


func _compile_trigger_data() -> Dictionary[String, Variant]:
	var current_list: Array[Array] = []
	if trigger_data.has("details") and trigger_data["details"].has("list"):
		current_list = Dict.arr_arr(trigger_data["details"]["list"])

	var player_id: String = $"player_id/id".get_text()
	var player_side: Array[String] = Dict.arr_str(Array($"player_side/side".get_text().split(",")))
	var amount: String = $"amount/amount".get_text()


	var x: String = $"list/x".get_text()
	var y: String = $"list/y".get_text()

	trigger_data["details"] = {}

	if player_id != "":
		trigger_data["details"]["player"] = int(player_id)
	if player_side.size() > 0:
		if trigger_data["type"] == null or trigger_data["type"] == "":
			trigger_data["details"]["player_side"] = $"player_side/side".get_text()
		else:
			trigger_data["details"]["player_side"] = player_side
	if amount != "":
		trigger_data["details"]["amount"] = int(amount)

	trigger_data["details"]["list"] = current_list
	if x != "" and y != "":
		if current_index == trigger_data["details"]["list"].size():
			tmp_x = ""
			tmp_y = ""
			trigger_data["details"]["list"].append([int(x), int(y)])
		trigger_data["details"]["list"][current_index] = [int(x), int(y)]
		_manage_list_buttons()
	else:
		if current_index == trigger_data["details"]["list"].size():
			tmp_x = x
			tmp_y = y

	return trigger_data


func _on_text_changed(_new_text: String) -> void:
	_emit_updated_signal()


func _manage_list_buttons() -> void:
	var list_size: int = 0
	if trigger_data["details"].has("list"):
		list_size = trigger_data["details"]["list"].size()
	$"list/no".set_text(str(current_index + 1) + "/" + str(list_size))
	if current_index > 0:
		$"list/prev_button".show()
	else:
		$"list/prev_button".hide()
	if current_index < list_size:
		$"list/next_button".show()
	else:
		$"list/next_button".hide()


func _handle_element_removal() -> bool:
	var x: String = $"list/x".get_text()
	var y: String = $"list/y".get_text()

	var list_size: int = 0
	if trigger_data["details"].has("list"):
		list_size = trigger_data["details"]["list"].size()

	if x == "" or y == "":
		if current_index < list_size:
			trigger_data["details"]["list"].pop_at(current_index)
			return true
	return false


func _on_prev_button_pressed() -> void:
	audio.play("menu_click")
	_handle_element_removal()
	_fill_list_item(current_index - 1)


func _on_next_button_pressed() -> void:
	audio.play("menu_click")
	if _handle_element_removal():
		_fill_list_item(current_index)
	else:
		_fill_list_item(current_index + 1)


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")

	var x: String = $"list/x".get_text()
	var y: String = $"list/y".get_text()

	var building_position: Array[int] = []
	if x != "" and y != "":
		building_position = [int(x), int(y)]

	picker_requested.emit({
		"type": "position",
		"position": building_position,
		"trigger_name": trigger_name
	})


func _handle_picker_response(response: Dictionary[String, Variant], context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		$"list/x".set_text(str(response.x))
		$"list/y".set_text(str(response.y))
	if context["type"] == "side":
		$"player_side/side".set_text(response)
	_emit_updated_signal()


func _on_side_picker_button_pressed() -> void:
	audio.play("menu_click")

	picker_requested.emit({
		"type": "side",
		"trigger_name": trigger_name
	})
