class_name GameMapTile
extends Node3D

@export var template_name: String = ""
@export var unit_can_stand: bool = false
@export var unit_can_fly: bool = false
@export var is_invisible: bool = false
@export var can_share_space: bool = false

@export var main_tile_view_cam_modifier: int = 0
@export var side_tile_view_cam_modifier: int = 0
@export var tile_view_height_cam_modifier: float = 0.0

@export var unit_vertical_offset: int = 0

@export var next_damage_stage_template: String = ""
@export var base_stage_template: String = ""

@export var shadow_override: bool = false

var scripting_tags: Dictionary[String, bool] = {}
var current_rotation: int = 0


func get_dict() -> Dictionary[String, Variant]:
	var tile_rotation: Vector3 = get_rotation_degrees()

	var tile_dict: Dictionary[String, Variant] = {
		"tile" : template_name,
		"rotation" : tile_rotation.y
	}
	if scripting_tags.size() > 0:
		tile_dict["tags"] = scripting_tags
	return tile_dict


func reset_position_for_tile_view() -> void:
	var mesh_position: Vector3 = $"mesh".get_position()
	mesh_position.y = 0

	$"mesh".set_position(mesh_position)


func add_script_tag(tag: String) -> void:
	scripting_tags[tag] = true


func has_script_tag(tag: String) -> bool:
	return scripting_tags.has(tag)


func is_damageable() -> bool:
	return not next_damage_stage_template == ""


func is_restoreable() -> bool:
	return not base_stage_template == ""


func hide_mesh() -> void:
	$"mesh".hide()


func disable_shadow() -> void:
	_set_shadow(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


func enable_shadow() -> void:
	_set_shadow(GeometryInstance3D.SHADOW_CASTING_SETTING_ON)


func _set_shadow(shadow_value: GeometryInstance3D.ShadowCastingSetting) -> void:
	$"mesh".cast_shadow = shadow_value
	var reflection: MeshInstance3D = get_node_or_null("reflection")
	if reflection != null:
		reflection.cast_shadow = shadow_value

	for child: Node in $"mesh".get_children():
		if child is MeshInstance3D:
			child.cast_shadow = shadow_value

	for child: Node in get_children():
		if child is Node3D:
			for next_child: Node in child.get_children():
				if next_child is MeshInstance3D:
					next_child.cast_shadow = shadow_value
					return
