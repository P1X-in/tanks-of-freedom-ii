class_name OnlinePlayer
extends Object


var API_REGISTER_URL: String = "/players"

const ONLINE_FILE_PATH: String = "user://online.json"

var filesystem: FilesystemManager = preload("res://scripts/services/filesystem.gd").new()

var integration_data: Dictionary[String, Variant] = {
	"player_id": null,
	"pin": null,
	"integrations": {
		"api.tof.p1x.in": {
			"player_id": null,
			"pin": null,
		}
	}
}

var online_service: OnlineService = null


func _init(online: OnlineService) -> void:
	online_service = online


func save_data_to_file() -> void:
	filesystem.write_data_as_json_to_file(ONLINE_FILE_PATH, integration_data)


func load_data_from_file() -> void:
	var loaded_data: Dictionary[String, Variant] = filesystem.read_json_from_file(ONLINE_FILE_PATH)

	for key: String in loaded_data:
		integration_data[key] = loaded_data[key]

	if integration_data["player_id"] != null and integration_data["integrations"]["api.tof.p1x.in"]["player_id"] == null:
		integration_data["integrations"]["api.tof.p1x.in"]["player_id"] = integration_data["player_id"]
		integration_data["integrations"]["api.tof.p1x.in"]["pin"] = integration_data["pin"]


func is_registered() -> bool:
	var current_integration: String = online_service.settings.get_option("online_domain")
	if not integration_data["integrations"].has(current_integration):
		return false
	return integration_data["integrations"][current_integration]["player_id"] != null


func request_player_id() -> String:
	var response: Dictionary[String, Variant] = await online_service.connector._post_request(API_REGISTER_URL)

	if response['status'] == 'ok':
		var current_integration: String = online_service.settings.get_option("online_domain")
		if not integration_data["integrations"].has(current_integration):
			integration_data["integrations"][current_integration] = {
				"player_id": null,
				"pin": null,
			}
		integration_data["integrations"][current_integration]["player_id"] = response['data']['id']
		integration_data["integrations"][current_integration]["pin"] = response['data']['pin']
		save_data_to_file()

	return response['status']


func get_basic_auth_json() -> Dictionary[String, Variant]:
	var current_integration: String = online_service.settings.get_option("online_domain")
	if not integration_data["integrations"].has(current_integration):
		return {}
	return {
		'player_id' : integration_data["integrations"][current_integration]["player_id"],
		'player_pin' : integration_data["integrations"][current_integration]["pin"]
	}
