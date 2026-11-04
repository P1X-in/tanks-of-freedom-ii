class_name OnlineMaps
extends Object


var BROWSER_PAGE_SIZE: int = 20

var MAPS_URL: String = "/v2/maps"
var MAPS_V1_URL: String = "/maps"
var BROWSE_LISTING: String = "/listing"
var BROWSE_TOP: String = "/top/downloads"

var online_service: OnlineService
var listing_cache: Array[Dictionary] = []
var listing_end: bool = false


func _init(online: OnlineService) -> void:
	online_service = online


func clear_cache() -> void:
	listing_cache = []
	listing_end = false


func _base_url(api_version: int = 0) -> String:
	var version: int = api_version

	if version == 0:
		version = online_service.api_version

	if version == 1:
		return MAPS_V1_URL
	elif version == 2:
		return MAPS_URL
	return ""

func _map_ext(api_version: int = 0) -> String:
	var version: int = api_version

	if version == 0:
		version = online_service.api_version

	if version == 1:
		return ".json"
	elif version == 2:
		return ".tofmap.json"
	return ""


func fetch_listing_chunk(last_id: int) -> int:
	var resource: String = _base_url() + BROWSE_LISTING

	if last_id > 0:
		resource += "/" + str(last_id)

	var response: Dictionary[String, Variant] = await online_service.connector._get_request(resource, true)

	if response['status'] != 'ok':
		return -1

	if response["data"]["maps"].size() < BROWSER_PAGE_SIZE:
		listing_end = true

	for map: Dictionary in response["data"]["maps"]:
		listing_cache.append(map)

	var last_element: Dictionary[String, Variant] = Dict.map_variant(listing_cache.back())
	return last_element["id"]


func fetch_top_downloads() -> int:
	clear_cache()
	var resource: String = _base_url() + BROWSE_TOP

	var response: Dictionary[String, Variant] = await online_service.connector._get_request(resource, true)

	if response['status'] != 'ok':
		return -1

	listing_end = true
	for map: Dictionary[String, Variant] in response["data"]["maps"]:
		listing_cache.append(map)

	if listing_cache.size() == 0:
		return -1

	var last_element: Dictionary[String, Variant] = listing_cache.back()
	return last_element["id"]


func upload_map(map_data: Dictionary[String, Variant]) -> Dictionary[String, Variant]:
	var message: Dictionary[String, Variant] = online_service.player.get_basic_auth_json()
	var serialized_json: String = ""

	message['data'] = map_data
	serialized_json = JSON.stringify(message)

	var response: Dictionary[String, Variant] = await online_service.connector._post_request(_base_url(), serialized_json)

	return response


func download_map(code: String, api_version: int = 0) -> Dictionary[String, Variant]:
	var url: String = _base_url(api_version) + "/" + code + _map_ext(api_version)
	var response: Dictionary[String, Variant] = await online_service.connector._get_request(url)

	return response
