class_name GroundTile
extends GameMapTile


var mouse_collision: MouseCollisionBox


func prepare() -> void:
	if mouse_collision == null:
		mouse_collision = $"mouse_collision"


func bind_ground_for_mouse(map: GameMap, tile_position: Vector2i) -> void:
	prepare()
	mouse_collision.map = map
	mouse_collision.tile_position = tile_position
