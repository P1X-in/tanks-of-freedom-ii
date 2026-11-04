class_name DespawnActionEditor
extends BaseStepActionEditor


var current_index_fields: int = 0
var tmp_x1: String = ""
var tmp_x2: String = ""
var tmp_y1: String = ""
var tmp_y2: String = ""


func fill_step_data(new_step_no: int, new_step_data: Dictionary[String, Variant]) -> void:
	super.fill_step_data(new_step_no, new_step_data)

	$"vip/x".set_text("")
	$"vip/y".set_text("")
	$"fields/x1".set_text("")
	$"fields/y1".set_text("")
	$"fields/x2".set_text("")
	$"fields/y2".set_text("")

	current_index_fields = 0
	tmp_x1 = ""
	tmp_x2 = ""
	tmp_y1 = ""
	tmp_y2 = ""

	if step_data.has("details"):
		if step_data["details"].has("who"):
			$"vip/x".set_text(str(int(step_data["details"]["who"][0])))
			$"vip/y".set_text(str(int(step_data["details"]["who"][1])))

		if step_data["details"].has("fields"):
			if step_data["details"]["fields"].size() > 0:
				_fill_fields_list_item(0)

func _compile_step_data() -> Dictionary[String, Variant]:
	step_data = super._compile_step_data()

	var current_fields_list: Array[Dictionary] = []
	if step_data.has("details") and step_data["details"].has("fields"):
		current_fields_list = Dict.arr_dict(step_data["details"]["fields"])

	var x: String = $"vip/x".get_text()
	var y: String = $"vip/y".get_text()

	var x1: String = $"fields/x1".get_text()
	var y1: String = $"fields/y1".get_text()
	var x2: String = $"fields/x2".get_text()
	var y2: String = $"fields/y2".get_text()

	step_data["details"] = {}

	if x != "" and y != "":
		step_data["details"]["who"] = [int(x), int(y)]

	step_data["details"]["fields"] = current_fields_list
	if x1 != "" and y1 != "" and x2 != "" and y2 != "":
		if current_index_fields == step_data["details"]["fields"].size():
			tmp_x1 = ""
			tmp_y1 = ""
			tmp_x2 = ""
			tmp_y2 = ""
			step_data["details"]["fields"].append({"x1": int(x1), "y1": int(y1), "x2": int(x2), "y2": int(y2)})
		step_data["details"]["fields"][current_index_fields] = {"x1": int(x1), "y1": int(y1), "x2": int(x2), "y2": int(y2)}
		_manage_list_buttons()
	else:
		if current_index_fields == step_data["details"]["fields"].size():
			tmp_x1 = x1
			tmp_y1 = y1
			tmp_x2 = x2
			tmp_y2 = y2

	return step_data


func _on_picker_button_pressed() -> void:
	audio.play("menu_click")
	_request_picker_for_fields("who", $"vip/x", $"vip/y")


func _handle_picker_response(response: Variant, context: Dictionary[String, Variant]) -> void:
	super._handle_picker_response(response, context)
	if context["type"] == "position":
		if context.has("field_id"):
			if context["field_id"] == "who":
				_handle_picker_response_for_fields($"vip/x", $"vip/y", response)
			if context["field_id"] == "fileds_1":
				_handle_picker_response_for_fields($"fields/x1", $"fields/y1", response)
			if context["field_id"] == "fileds_2":
				_handle_picker_response_for_fields($"fields/x2", $"fields/y2", response)
	_emit_updated_signal()


func _handle_picker_response_for_fields(input_x: LineEdit, input_y: LineEdit, response: Vector2i) -> void:
	input_x.set_text(str(response.x))
	input_y.set_text(str(response.y))
	_emit_updated_signal()


func _handle_fields_element_removal() -> bool:
	var x1: String = $"fields/x1".get_text()
	var y1: String = $"fields/y1".get_text()
	var x2: String = $"fields/x2".get_text()
	var y2: String = $"fields/y2".get_text()

	var fields_size: int = 0
	if step_data["details"].has("fields"):
		fields_size = step_data["details"]["fields"].size()

	if x1 == "" or y1 == "" or x2 == "" or y2 == "":
		if current_index_fields < fields_size:
			step_data["details"]["fields"].pop_at(current_index_fields)
			return true
	return false


func _on_prev_button_pressed() -> void:
	audio.play("menu_click")
	_handle_fields_element_removal()
	_fill_fields_list_item(current_index_fields - 1)


func _on_next_button_pressed() -> void:
	audio.play("menu_click")
	if _handle_fields_element_removal():
		_fill_fields_list_item(current_index_fields)
	else:
		_fill_fields_list_item(current_index_fields + 1)


func _on_fields_1_picker_button_pressed() -> void:
	audio.play("menu_click")
	_request_picker_for_fields("fileds_1", $"fields/x1", $"fields/y1")


func _on_fields_2_picker_button_pressed() -> void:
	audio.play("menu_click")
	_request_picker_for_fields("fileds_2", $"fields/x2", $"fields/y2")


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


func _fill_fields_list_item(index: int) -> void:
	current_index_fields = index
	if index < step_data["details"]["fields"].size():
		$"fields/x1".set_text(str(int(step_data["details"]["fields"][index]["x1"])))
		$"fields/y1".set_text(str(int(step_data["details"]["fields"][index]["y1"])))
		$"fields/x2".set_text(str(int(step_data["details"]["fields"][index]["x2"])))
		$"fields/y2".set_text(str(int(step_data["details"]["fields"][index]["y2"])))
	else:
		$"fields/x1".set_text(tmp_x1)
		$"fields/y1".set_text(tmp_y1)
		$"fields/x2".set_text(tmp_x2)
		$"fields/y2".set_text(tmp_y2)
	_manage_list_buttons()


func _manage_list_buttons() -> void:
	var fields_size: int = 0
	if step_data["details"].has("fields"):
		fields_size = step_data["details"]["fields"].size()
	$"fields/no".set_text(str(current_index_fields + 1) + "/" + str(fields_size))
	if current_index_fields > 0:
		$"fields/prev_button".show()
	else:
		$"fields/prev_button".hide()
	if current_index_fields < fields_size:
		$"fields/next_button".show()
	else:
		$"fields/next_button".hide()
