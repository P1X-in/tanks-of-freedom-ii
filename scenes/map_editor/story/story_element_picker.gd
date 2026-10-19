class_name StoryElementPicker
extends Control


signal value_selected(element_value: String, context: Dictionary[String, Variant])


var _page_size: int

@onready var prev_button: TextureButton = $"prev"
@onready var next_button: TextureButton = $"next"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"

var list_elements: Array[StoryElementPickerListElement] = []
var current_page: int = 0
var current_data: Array[String] = []
var picker_context: Dictionary[String, Variant]


func _ready() -> void:
	for element: StoryElementPickerListElement in $"elements".get_children():
		list_elements.append(element)
		element.value_selected.connect(_on_value_selected)
	_page_size = list_elements.size()


func show_panel() -> void:
	show()


func _clear_page() -> void:
	for element: StoryElementPickerListElement in list_elements:
		element.hide()


func _slice_page(names_list: Array[String], page_no: int) -> Array[String]:
	var paging: Array[Variant] = _normalize_page_no(names_list.size(), page_no)
	page_no = paging[0]

	return names_list.slice(page_no * _page_size, (page_no + 1) * _page_size)


func _fill_page(list_slice: Array[String]) -> void:
	var range_size: int = min(_page_size, list_slice.size())
	for index: int in range(range_size):
		list_elements[index].set_element_value(list_slice[index])
		list_elements[index].show()


func _manage_buttons(list_size: int, page_no: int) -> void:
	var paging: Array[Variant] = _normalize_page_no(list_size, page_no)
	current_page = paging[0]
	if paging[0] == 0:
		prev_button.hide()
	else:
		prev_button.show()
	if paging[1]:
		next_button.hide()
	else:
		next_button.show()


func _normalize_page_no(list_size: int, page_no: int, index_search: int = -1) -> Array[Variant]:
	if list_size == 0:
		return [0, true]
	var page_overflow: int = list_size % _page_size
	@warning_ignore("integer_division")
	var full_pages: int = (list_size - page_overflow) / _page_size
	var all_pages: int = full_pages
	if (page_overflow > 0):
		all_pages += 1

	if index_search >= 0:
		@warning_ignore("integer_division")
		page_no = index_search / _page_size

	page_no = max(page_no, 0)
	page_no = min(page_no, all_pages - 1)

	return [page_no, page_no == all_pages - 1]


func load_list(names_list: Array[String], context: Dictionary[String, Variant]) -> void:
	current_data = names_list
	current_page = 0
	picker_context = context
	_load_page(0)


func _load_page(page_no: int) -> void:
	_clear_page()
	_fill_page(_slice_page(current_data, page_no))
	_manage_buttons(current_data.size(), page_no)


func _on_prev_pressed() -> void:
	audio.play("menu_click")
	_load_page(current_page - 1)


func _on_next_pressed() -> void:
	audio.play("menu_click")
	_load_page(current_page + 1)


func _on_value_selected(selected_value: String) -> void:
	audio.play("menu_click")
	value_selected.emit(selected_value, picker_context)
