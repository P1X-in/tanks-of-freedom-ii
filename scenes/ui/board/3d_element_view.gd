class_name Element3DView
extends Node2D


@onready var animations: AnimationPlayer = $"animations"

@export var zoom_value: float = 10

var model: GameMapTile = null


func _ready() -> void:
	var lens_distance: Vector3 = Vector3(0, 0, zoom_value)
	$"SubViewport/tile_cam/pivot/arm/lens".set_position(lens_distance)
	refresh()


func refresh() -> void:
	var texture: ViewportTexture = $"SubViewport".get_texture()
	$"screen".texture = texture


func set_model(new_model: GameMapTile) -> void:
	if model != null:
		clear()

	model = new_model
	$"SubViewport/tile_cam".add_child(new_model)

	refresh()


func clear() -> void:
	if model == null:
		return

	model.queue_free()
	model = null


func hide_background() -> void:
	$"background".hide()


func flash() -> void:
	animations.play("flash")


func stop_flash() -> void:
	animations.play("RESET")
