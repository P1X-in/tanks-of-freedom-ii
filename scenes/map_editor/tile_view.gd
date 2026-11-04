class_name TileView
extends Node2D


@export var viewport_size: int = 20
@export var is_side_tile: bool = false

var tile: GameMapTile = null
var final_viewport_size: int = 0


func _ready() -> void:
	if final_viewport_size == 0:
		final_viewport_size = viewport_size

	$"SubViewport/tile_cam/pivot/arm/lens".set_size(final_viewport_size)
	refresh()


func refresh() -> void:
	var texture: ViewportTexture = $"SubViewport".get_texture()
	$"screen".texture = texture


func set_tile(new_tile: GameMapTile, requested_rotation: int) -> void:
	if tile != null:
		clear()

	tile = new_tile
	$"SubViewport/tile_cam".add_child(new_tile)

	var tile_rotation: Vector3 = Vector3(0, deg_to_rad(requested_rotation), 0)
	new_tile.set_rotation(tile_rotation)
	new_tile.reset_position_for_tile_view()

	if is_side_tile:
		final_viewport_size = viewport_size + new_tile.side_tile_view_cam_modifier
	else:
		final_viewport_size = viewport_size + new_tile.main_tile_view_cam_modifier

	if new_tile.tile_view_height_cam_modifier != 0:
		var tile_position: Vector3 = new_tile.get_position()
		tile_position.y += new_tile.tile_view_height_cam_modifier
		new_tile.set_position(tile_position)

	$"SubViewport/tile_cam/pivot/arm/lens".set_size(final_viewport_size)
	refresh()


func clear() -> void:
	if tile == null:
		return

	tile.queue_free()
	tile = null


func hide_background() -> void:
	$"background".hide()
