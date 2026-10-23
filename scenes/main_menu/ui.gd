class_name MainMenuUI
extends Control


@onready var menu: MainMenuOptions = $"options/menu"
@onready var logo: Element3DView = $"logo/logo_view"
@onready var picker: MapPicker = $"map_picker/picker"
@onready var saves: SavesView = $"saves/saves"
@onready var skirmish: SkirmishMenu = $"skirmish/skirmish"
@onready var settings: SettingsView = $"settings/settings"
@onready var controls: ControlsView = $"controls/controls"
@onready var campaign_selection: CamapignSelectionMenu = $"campaign_selection/campaign_selection"
@onready var campaign_mission_selection: CampaignMissionSelectionMenu = $"campaign_mission_selection/campaign_mission_selection"
@onready var campaign_mission: CampaignMissionMenu = $"campaign_mission/campaign_mission"
@onready var online: OnlineMenu = $"online/online"
@onready var online_lobby: OnlineLobbyMenu = $"online_lobby/lobby"
@onready var multiplayer_panel: MultiplayerMenu = $"multiplayer/multiplayer"
@onready var multiplayer_lobby_panel: MultiplayerLobbyMenu = $"multiplayer_lobby/lobby"
@onready var extra_buttons: VBoxContainer = $"extra_buttons"
@onready var credits_panel: CreditsView = $"credits/credits"
@onready var credits_button: TextureButton = $"extra_buttons/credits_button"
@onready var changelog_panel: ChangelogView = $"changelog/changelog"
@onready var changelog_button: TextureButton = $"extra_buttons/changelog_button"


func bind_menu(main_menu: MainMenu) -> void:
	menu.bind_menu(main_menu)
	skirmish.bind_menu(main_menu)
	settings.bind_menu(main_menu)
	controls.bind_menu(main_menu)
	campaign_selection.bind_menu(main_menu)
	campaign_mission_selection.bind_menu(main_menu)
	campaign_mission.bind_menu(main_menu)
	online.bind_menu(main_menu)
	online_lobby.bind_menu(main_menu)
	multiplayer_panel.bind_menu(main_menu)
	multiplayer_lobby_panel.bind_menu(main_menu)
	credits_panel.bind_menu(main_menu)
	changelog_panel.bind_menu(main_menu)

	var version_string: String = tr("TR_VERSION") + " v" + ProjectSettings.get_setting("application/config/version")
	if main_menu.settings._is_steam_deck():
		version_string += " SteamOS"
	else:
		version_string += " " + OS.get_name()
	if OS.has_feature("demo"):
		version_string += " Demo"
	set_version(version_string)


func hide_menu() -> void:
	menu.hide_panel()
	#logo.hide()
	extra_buttons.hide()


func show_menu() -> void:
	menu.show_panel()
	#logo.show()
	extra_buttons.show()


func show_picker() -> void:
	picker.show_picker()


func hide_picker() -> void:
	picker.hide_picker()


func show_skirmish(map_name: String) -> void:
	skirmish.show_panel(map_name)


func hide_skirmish() -> void:
	skirmish.hide_panel()


func show_settings() -> void:
	settings.show_panel()


func hide_settings() -> void:
	settings.hide_panel()


func show_controls() -> void:
	controls.show_panel()


func hide_controls() -> void:
	controls.hide_panel()


func show_campaign_selection(reset_page: bool = false) -> void:
	campaign_selection.show_panel()
	if reset_page:
		campaign_selection.show_first_page()


func hide_campaign_selection() -> void:
	campaign_selection.hide_panel()


func show_campaign_mission_selection(campaign_name: String = "") -> void:
	campaign_mission_selection.show_panel()
	if campaign_name != "":
		campaign_mission_selection.load_campaign(campaign_name)


func hide_campaign_mission_selection() -> void:
	campaign_mission_selection.hide_panel()


func show_campaign_mission(campaign_name: String, mission_no: int) -> void:
	campaign_mission.show_panel()
	campaign_mission.load_mission(campaign_name, mission_no)


func hide_campaign_mission() -> void:
	campaign_mission.hide_panel()


func set_version(value: String) -> void:
	$"version/version".set_text(value)


func show_saves() -> void:
	saves.show_saves(false)


func hide_saves() -> void:
	saves.hide_saves()


func show_online() -> void:
	online.show_panel()


func hide_online() -> void:
	online.hide_panel()


func show_online_lobby() -> void:
	online_lobby.show_panel()


func hide_online_lobby() -> void:
	online_lobby.hide_panel()


func show_multiplayer() -> void:
	multiplayer_panel.show_panel()


func hide_multiplayer() -> void:
	multiplayer_panel.hide_panel()


func show_multiplayer_lobby() -> void:
	multiplayer_lobby_panel.show_panel()


func hide_multiplayer_lobby() -> void:
	multiplayer_lobby_panel.hide_panel()


func show_credits() -> void:
	credits_panel.show_panel()


func hide_credits() -> void:
	credits_panel.hide_panel()


func show_changelog() -> void:
	changelog_panel.show_panel()


func hide_changelog() -> void:
	changelog_panel.hide_panel()


func _on_button_pressed() -> void:
	credits_panel.audio.play("menu_back")
	credits_panel.main_menu.open_credits()


func _on_changelog_button_pressed() -> void:
	credits_panel.audio.play("menu_back")
	credits_panel.main_menu.open_changelog()
