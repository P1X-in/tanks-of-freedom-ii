class_name CamapignSelectionMenu
extends Control

const TILES_PER_PAGE: int = 6


@onready var audio: AudioManager = $"/root/SimpleAudioLibrary"
@onready var campaign: CampaignManager = $"/root/Campaign"

@onready var animations: AnimationPlayer = $"animations"
@onready var prev_button: TextureButton = $"widgets/prev_button"
@onready var next_button: TextureButton = $"widgets/next_button"

@onready var campaign_tiles: Array[CampaignSelectionTile] = [
	$"widgets/campaign1",
	$"widgets/campaign2",
	$"widgets/campaign3",
	$"widgets/campaign4",
	$"widgets/campaign5",
	$"widgets/campaign6",
]

var icons: IconsFactory = IconsFactory.new()

var main_menu: MainMenu
var page: int = 0

var last_campaign_tile_clicked: CampaignSelectionTile = null

func bind_menu(menu: MainMenu) -> void:
	main_menu = menu

	for campaign_tile: CampaignSelectionTile in campaign_tiles:
		campaign_tile.bind_menu(menu)


func _ready() -> void:
	set_process_input(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed('editor_menu'):
		_on_back_button_pressed()
	if event.is_action_pressed("ui_page_down"):
		_on_next_button_pressed()
	if event.is_action_pressed("ui_page_up"):
		_on_prev_button_pressed()


func _on_back_button_pressed() -> void:
	audio.play("menu_back")
	main_menu.close_campaign_selection()


func _on_prev_button_pressed() -> void:
	if _is_first_page():
		return

	audio.play("menu_click")
	_switch_to_page(page - 1)
	if _is_first_page():
		campaign_tiles[0].focus_tile()


func _on_next_button_pressed() -> void:
	if _is_last_page():
		return

	audio.play("menu_click")
	_switch_to_page(page + 1)
	if _is_last_page():
		campaign_tiles[0].focus_tile()


func show_panel() -> void:
	animations.play("show")
	set_process_input(true)
	await get_tree().create_timer(0.1).timeout
	restore_focus()


func hide_panel() -> void:
	animations.play("hide")
	set_process_input(false)


func show_first_page() -> void:
	_switch_to_page(0)


func _is_first_page() -> bool:
	return page == 0


func _is_last_page() -> bool:
	return page == _get_amount_of_pages() - 1


func _get_amount_of_pages() -> int:
	var campaigns: Array[Dictionary] = campaign.get_campaigns()

	var amount: int = campaigns.size()
	var overflow: int = amount % TILES_PER_PAGE
	@warning_ignore("integer_division")
	var pages: int = (amount - overflow) / TILES_PER_PAGE

	if overflow > 0:
		pages += 1

	return pages


func _switch_to_page(page_no: int) -> void:
	page = page_no

	var campaigns: Array[Dictionary] = campaign.get_campaigns()

	var index: int = 0
	var campaign_index: int = 0

	while index < TILES_PER_PAGE:
		campaign_index = page_no * TILES_PER_PAGE + index

		if campaign_index < campaigns.size():
			_fill_tile(campaign_tiles[index], campaigns[campaign_index])
		else:
			campaign_tiles[index].hide()
		index += 1
	_manage_navigation()


func _fill_tile(tile: CampaignSelectionTile, manifest: Dictionary[String, Variant]) -> void:
	tile.show()

	var icon: Node2D = icons.get_named_icon(manifest["icon"])

	if manifest.has("prerequisite"):
		if not campaign.is_campaign_complete(manifest["prerequisite"]):
			tile.set_locked(icon)
			return

	tile.set_up(manifest["title"], icon, manifest["name"])
	if campaign.is_campaign_complete(manifest["name"]):
		tile.set_complete()


func _manage_navigation() -> void:
	if _is_first_page():
		prev_button.hide()
	else:
		prev_button.show()

	if _is_last_page():
		next_button.hide()
	else:
		next_button.show()


func restore_focus() -> void:
	if last_campaign_tile_clicked != null:
		last_campaign_tile_clicked.focus_tile()
		last_campaign_tile_clicked = null
	else:
		campaign_tiles[0].focus_tile()
