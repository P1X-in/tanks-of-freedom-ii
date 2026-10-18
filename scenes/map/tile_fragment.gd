class_name AbstractMapTileFragment

var tile: GameMapTile = null


func set_tile(new_tile: GameMapTile) -> void:
	if tile != null:
		clear()

	tile = new_tile


func clear() -> void:
	if tile == null:
		return

	tile.queue_free()
	tile = null


func release() -> void:
	if tile != null:
		tile = null


func is_present() -> bool:
	return tile != null


func get_dict() -> Dictionary[String, Variant]:
	if tile == null:
		return {
			"tile" : null,
			"rotation" : 0,
		}
	else:
		return tile.get_dict()
