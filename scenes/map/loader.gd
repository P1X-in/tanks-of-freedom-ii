class_name MapLoader

var EDITOR_VERSION: int = 2

var importer: LegacyMapImporter = preload("res://scenes/map/importer.gd").new()

var map: GameMap


func _init(map_scene: GameMap) -> void:
	map = map_scene


func save_map_file(filename: String) -> void:
	if map.model.metadata.has("iteration"):
		map.model.metadata["iteration"] += 1
	if not map.model.metadata.has("name") or map.model.metadata["name"] != filename:
		map.model.metadata["name"] = filename
		map.model.metadata["iteration"] = 0
		map.model.metadata["base_code"] = null
	map.model.metadata["editor_version"] = EDITOR_VERSION
	var map_data: Dictionary[String, Variant] = map.model.get_dict()
	MapManager.save_map_to_file(filename, map_data)


func load_map_file(filename: String) -> void:
	var content: Dictionary[String, Variant] = MapManager.get_map_data(filename)
	if content.is_empty():
		return

	content["metadata"] = _fill_missing_metadata(content)
	map.builder.wipe_map()
	map.builder.fill_map_from_data(content)
	_initialize_camera_position()


func load_campaign_map(campaign_name: String, mission_no: int) -> void:
	var content: Dictionary[String, Variant] = map.campaign.get_campaign_mission_map(campaign_name, mission_no)
	content["metadata"] = _fill_missing_metadata(content)
	map.builder.wipe_map()
	map.builder.fill_map_from_data(content)
	_initialize_camera_position()


func _initialize_camera_position() -> void:
	if map.model.metadata.has("initial_cam_pos"):
		var position: Vector2 = Vector2(map.model.metadata["initial_cam_pos"][0], map.model.metadata["initial_cam_pos"][1])
		map.snap_camera_to_position(position)


func load_from_v1_data(data: Dictionary[String, Variant]) -> void:
	map.builder.wipe_map()
	importer.build_from_v1_data(map, data)


func _fill_missing_metadata(data: Dictionary[String, Variant]) -> Dictionary[String, Variant]:
	var metadata: Dictionary[String, Variant] = {}
	if data.has("metadata"):
		for key: String in data["metadata"]:
			metadata[key] = data["metadata"][key]

	if not metadata.has("iteration"):
		metadata["iteration"] = 0
	if not metadata.has("name"):
		metadata["name"] = ""
		metadata["base_code"] = null
	if metadata.has("editor_version"):
		if metadata["editor_version"] is String:
			metadata["editor_version"] = 1
	else:
		metadata["editor_version"] = EDITOR_VERSION

	return metadata
