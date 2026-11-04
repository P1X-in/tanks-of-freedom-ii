class_name CampaignMissionMenu
extends BaseMenuPanel

@onready var campaign: CampaignManager = $"/root/Campaign"
@onready var switcher: SceneManager = $"/root/SceneSwitcher"
@onready var match_setup: MatchSetupData = $"/root/MatchSetup"

@onready var back_button: TextureButton = $"widgets/back_button"
@onready var start_button: TextureButton = $"widgets/start_button"
@onready var title: Label = $"widgets/title"
@onready var description: Label = $"widgets/description"

var manifest: Dictionary[String, Variant]
var mission_no: int = 0


func _on_back_button_pressed() -> void:
	super._on_back_button_pressed()
	main_menu.close_campaign_mission()


func _on_start_button_pressed() -> void:
	audio.play("menu_click")

	var mission_details: Dictionary[String, Variant] = Dict.map_variant(manifest["missions"][mission_no])

	match_setup.reset()
	match_setup.campaign_name = manifest["name"]
	match_setup.mission_no = mission_no

	for player: Dictionary in mission_details["players"]:
		if not player.has("alive"):
			player["alive"] = true
		if not player.has("team"):
			player["team"] = -1
		match_setup.add_player(player["side"], player["ap"], player["type"], player["alive"], player["team"])

	switcher.board()


func show_panel() -> void:
	super.show_panel()
	await get_tree().create_timer(0.1).timeout
	start_button.grab_focus()


func load_mission(campaign_name: String, _mission_no: int) -> void:
	manifest = campaign.get_campaign(campaign_name)
	mission_no = _mission_no

	if manifest == null or manifest.is_empty():
		main_menu.close_campaign_mission()
		return

	var mission_details: Dictionary[String, Variant] = Dict.map_variant(manifest["missions"][mission_no])

	title.set_text(mission_details["title"])
	description.set_text(mission_details["description"])
