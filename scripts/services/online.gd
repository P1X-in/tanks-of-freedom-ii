class_name OnlineService
extends Node

var THUMBNAIL_LOCATION: String = "api.tof.p1x.in"
const THUMBNAIL_URL: String = "/browser/public/thumbs/v2/"
const THUMBNAIL_V1_URL: String = "/browser/public/thumbs/"

@onready var connector: OnlineConnector = OnlineConnector.new(self)
@onready var player: OnlinePlayer = OnlinePlayer.new(self)
@onready var maps: OnlineMaps = OnlineMaps.new(self)

@onready var settings: GameSettings = $"/root/Settings"

var thumb_cache: Dictionary[String, ImageTexture] = {}
var api_version: int = 2


func _ready() -> void:
	player.load_data_from_file()
	_read_settings()
	settings.changed.connect(_on_settings_changed)


func _on_settings_changed(key: String, _value: Variant) -> void:
	if key == "online_domain" or key == "online_port":
		_read_settings()
		connector._read_settings()


func _read_settings() -> void:
	var new_value: String = settings.get_option("online_domain")
	if new_value is String:
		THUMBNAIL_LOCATION = new_value


func is_integrated() -> bool:
	return player.is_registered()


func request_player_id() -> String:
	return await player.request_player_id()


func clear_cache() -> void:
	maps.clear_cache()


func fetch_listing_chunk(last_id: int) -> int:
	return await maps.fetch_listing_chunk(last_id)


func fetch_top_downloads() -> int:
	return await maps.fetch_top_downloads()


func get_maps_page(page_number: int, page_size: int) -> Array[Dictionary]:
	var pages_count: int = get_pages_count(page_size)
	if page_number >= pages_count:
		return []

	var index_start: int = page_number * page_size
	var index_end: int = index_start + page_size

	var maps_count: int = maps.listing_cache.size()
	if index_end > maps_count:
		index_end = maps_count

	var index: int = index_start
	var output: Array[Dictionary] = []

	while index < index_end:
		output.append(maps.listing_cache[index])
		index += 1

	return output


func get_pages_count(page_size: int) -> int:
	var total_map_count: int = maps.listing_cache.size()
	var last_page_overflow: int = total_map_count % page_size
	@warning_ignore("integer_division")
	var pages_count: int = (total_map_count - last_page_overflow) / page_size

	if last_page_overflow > 0:
		pages_count += 1

	return pages_count


func fetch_thumbnail(map_code: String) -> Dictionary[String, Variant]:
	if thumb_cache.has(map_code):
		return {
			'code' : map_code,
			'image' : thumb_cache[map_code]
		}

	var url: String = ""
	if api_version == 1:
		url = THUMBNAIL_V1_URL + map_code + ".png"
	elif api_version == 2:
		url = THUMBNAIL_URL + map_code + ".png"
	var result: Dictionary[String, Variant] = await connector._request_any(THUMBNAIL_LOCATION, url, HTTPClient.METHOD_GET, "", false, false)

	if result['status'] != 'ok':
		return {
			'code' : map_code,
			'image' : null
		}

	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(result['data'])

	if error != OK:
		return {
			'code' : map_code,
			'image' : null
		}

	var texture: ImageTexture = ImageTexture.create_from_image(image)
	thumb_cache[map_code] = texture

	return {
		'code' : map_code,
		'image' : thumb_cache[map_code]
	}


func upload_map(map_name: String) -> String:
	var content: Dictionary[String, Variant] = MapManager.get_map_data(map_name)

	var response: Dictionary[String, Variant] = await maps.upload_map(content)

	if response['status'] == 'ok':
		content["metadata"]["name"] = map_name
		content["metadata"]["base_code"] = response["data"]["base_code"]
		content["metadata"]["iteration"] = response["data"]["iteration"]
		MapManager.add_online_map_to_list(map_name, response["data"]["code"])
		MapManager.save_online_to_file(response["data"]["code"], content)
		MapManager.save_map_to_file(map_name, content)
		return response["data"]["code"]

	return ""

func download_map(map_code: String) -> bool:
	if MapManager._is_online(map_code):
		return true

	var response: Dictionary[String, Variant] = await maps.download_map(map_code)

	if response['status'] == 'ok':
		var map_data: Dictionary = response["data"]["data"]
		MapManager.add_online_map_to_list(map_data["metadata"]["name"], map_code)
		MapManager.save_online_to_file(map_code, Dict.map_variant(map_data))
		return true

	return false


func set_api_version(version: int) -> void:
	api_version = version
