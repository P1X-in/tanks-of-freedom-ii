class_name CampaignManager
extends Node


const PROGRESS_FILE_PATH: String = "user://campaigns.json"
const CORE_CAMPAIGNS_BASE_PATH: String = "res://assets/campaigns/"
const CUSTOM_CAMPAIGNS_BASE_PATH: String = "campaign"
const CAMPAIGN_MANIFEST: String = "/campaign.json"

var filesystem: FilesystemManager = FilesystemManager.new()

var campaign_progress: Dictionary[String, Dictionary] = {}

var registered_core_campaign_names: Array[String] = [
	"tutorial",
	"core_prologue",
	"core_ruby_dusk",
	"core_sapphire_dawn",
	"core_jade_twilight",
	"core_amber_noon",
	"core_epilogue"
]

var core_campaigns: Array[Dictionary] = []
var core_campaigns_by_name: Dictionary[String, Dictionary] = {}
var custom_campaigns: Array[Dictionary] = []
var custom_campaigns_by_name: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	_load_campaign_progress()
	_load_core_campaigns()
	_load_custom_campaigns()


func get_campaigns() -> Array[Dictionary]:
	return core_campaigns + custom_campaigns


func get_campaign(campaign_name: String) -> Dictionary[String, Variant]:
	if core_campaigns_by_name.has(campaign_name):
		return core_campaigns_by_name[campaign_name]
	elif custom_campaigns_by_name.has(campaign_name):
		return custom_campaigns_by_name[campaign_name]
	return {}


func get_campaign_progress(campaign_name: String) -> int:
	if campaign_progress.has(campaign_name):
		return campaign_progress[campaign_name]["progress"]
	return 0


func update_campaign_progress(campaign_name: String, mission_no: int) -> void:
	if not campaign_progress.has(campaign_name):
		campaign_progress[campaign_name] = {
			"progress" : 0,
			"complete" : false,
		}

	if mission_no + 1 > campaign_progress[campaign_name]["progress"]:
		campaign_progress[campaign_name]["progress"] = mission_no + 1
		campaign_progress[campaign_name]["complete"] = _is_last_scenario(campaign_name, mission_no)

	_save_campaign_progress()


func is_campaign_complete(campaign_name: String) -> bool:
	if campaign_progress.has(campaign_name):
		return campaign_progress[campaign_name]["complete"]
	return false


func _load_campaign_progress() -> void:
	var loaded_progress: Dictionary[String, Variant] = filesystem.read_json_from_file(PROGRESS_FILE_PATH)

	for campaign_name: String in loaded_progress:
		campaign_progress[campaign_name] = loaded_progress[campaign_name]


func _save_campaign_progress() -> void:
	filesystem.write_data_as_json_to_file(PROGRESS_FILE_PATH, campaign_progress)


func _load_core_campaigns() -> void:
	var campaign_details: Dictionary[String, Variant] = {}

	for registered_campaign: String in registered_core_campaign_names:
		campaign_details = _load_campaign_details(CORE_CAMPAIGNS_BASE_PATH + registered_campaign)
		if not campaign_details.is_empty():
			if campaign_details.has("map"):
				campaign_details["map"] = CORE_CAMPAIGNS_BASE_PATH + "/" + registered_campaign + "/" + campaign_details["map"]
			core_campaigns.append(campaign_details)
			core_campaigns_by_name[registered_campaign] = campaign_details


func _load_custom_campaigns() -> void:
	if filesystem.dir_exists(CUSTOM_CAMPAIGNS_BASE_PATH):
		var dirs_found: Array[String] = filesystem.dir_list(CUSTOM_CAMPAIGNS_BASE_PATH)
		var campaign_details: Dictionary[String, Variant] = {}

		for dir_name: String in dirs_found:
			campaign_details = _load_campaign_details(CUSTOM_CAMPAIGNS_BASE_PATH + "/" + dir_name)
			if not campaign_details.is_empty():
				if campaign_details.has("map"):
					campaign_details["map"] = CUSTOM_CAMPAIGNS_BASE_PATH + "/" + dir_name + "/" + campaign_details["map"]
				custom_campaigns.append(campaign_details)
				custom_campaigns_by_name[dir_name] = campaign_details
	else:
		print("Custom dir not found " + CUSTOM_CAMPAIGNS_BASE_PATH)


func _load_campaign_details(directory_path: String) -> Dictionary[String, Variant]:
	var manifest_path: String = directory_path + CAMPAIGN_MANIFEST
	var details: Dictionary[String, Variant] = {}

	if filesystem.file_exists(manifest_path):
		details = filesystem.read_json_from_file(manifest_path)
		if _validate_manifest(details, directory_path):
			_load_translations(directory_path)
			return details

	return {}


func _validate_manifest(manifest: Dictionary[String, Variant], directory_path: String) -> bool:
	if not manifest.has("missions"):
		return false

	for mission: Dictionary in manifest["missions"]:
		if not filesystem.file_exists(directory_path + "/maps/" + mission["map"]):
			return false

	return true


func _load_translations(directory_path: String) -> void:
	if filesystem.file_exists(directory_path + "/translations.json"):
		var translations: Dictionary[String, Variant] = filesystem.read_json_from_file(directory_path + "/translations.json")

		for locale: String in translations:
			var position: Translation = Translation.new()
			position.locale = locale

			for key: String in translations[locale]:
				position.add_message(key, translations[locale][key])
			TranslationServer.add_translation(position)


func _get_scenario_index(campaign_name: String, scenario_name: String) -> int:
	var manifest: Dictionary[String, Variant] = get_campaign(campaign_name)
	if manifest.is_empty():
		return 0

	return _search_manifest_for_scenario_index(manifest, scenario_name)


func _search_manifest_for_scenario_index(manifest: Dictionary[String, Variant], scenario_name: String) -> int:
	var index: int = 0

	for mission_details: Dictionary[String, Variant] in manifest["missions"]:
		index += 1
		if mission_details["name"] == scenario_name:
			return index

	return 0


func _is_last_scenario(campaign_name: String, mission_no: int) -> bool:
	var manifest: Dictionary[String, Variant] = get_campaign(campaign_name)
	if manifest.is_empty():
		return false

	return mission_no + 1 == manifest["missions"].size()


func _get_campaign_path(campaign_name: String) -> String:
	if core_campaigns_by_name.has(campaign_name):
		return CORE_CAMPAIGNS_BASE_PATH + campaign_name
	elif custom_campaigns_by_name.has(campaign_name):
		return CUSTOM_CAMPAIGNS_BASE_PATH + "/" + campaign_name
	return ""


func get_campaign_mission_map(campaign_name: String, mission_no: int) -> Dictionary[String, Variant]:
	var manifest: Dictionary[String, Variant] = get_campaign(campaign_name)
	var map_path: String = _get_campaign_path(campaign_name) + "/maps/" + manifest["missions"][mission_no]["map"]
	if filesystem.file_exists(map_path):
		return filesystem.read_json_from_file(map_path)
	return {}
