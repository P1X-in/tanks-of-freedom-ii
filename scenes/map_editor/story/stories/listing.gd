class_name StoriesListing
extends Control


signal story_created(new_story_name: String)
signal page_load_requested(page_no: int)
signal edit_requested(story_name: String)
signal story_removal_requested(story_name: String)


var _page_size: int

@onready var prev_button: TextureButton = $"list_prev"
@onready var next_button: TextureButton = $"list_next"
@onready var add_button: TextureButton = $"new_story/add_button"
@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"


var list_elements: Array[StoryListElement] = []
var current_page: int = 0


func _ready() -> void:
	for element: StoryListElement in $"elements".get_children():
		list_elements.append(element)
		element.edit_requested.connect(_on_edit_requested)
		element.story_removal_requested.connect(_on_story_removal_requested)
	_page_size = list_elements.size()


func show_panel() -> void:
	show()


func _clear_page() -> void:
	for element: StoryListElement in list_elements:
		element.hide()


func _slice_page(names_list: Array[String], page_no: int) -> Array[String]:
	var paging: Array[Variant] = _normalize_page_no(names_list.size(), page_no)
	page_no = paging[0]

	return names_list.slice(page_no * _page_size, (page_no + 1) * _page_size)


func _fill_page(list_slice: Array[String]) -> void:
	var range_size: int = min(_page_size, list_slice.size())
	for index: int in range(range_size):
		list_elements[index].set_story_name(list_slice[index])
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


func show_page(names_list: Array[String], page_no: int) -> void:
	_clear_page()
	_fill_page(_slice_page(names_list, page_no))
	_manage_buttons(names_list.size(), page_no)


func refresh_page(names_list: Array[String]) -> void:
	show_page(names_list, current_page)

func _on_edit_requested(story_name: String) -> void:
	audio.play("menu_click")
	edit_requested.emit(story_name)


func _on_list_prev_pressed() -> void:
	audio.play("menu_click")
	page_load_requested.emit(current_page - 1)


func _on_list_next_pressed() -> void:
	audio.play("menu_click")
	page_load_requested.emit(current_page + 1)


func _on_add_button_pressed() -> void:
	audio.play("menu_click")
	story_created.emit($"new_story/name".get_text())


func _on_story_removal_requested(story_name: String) -> void:
	audio.play("menu_click")
	story_removal_requested.emit(story_name)
	add_button.grab_focus()
