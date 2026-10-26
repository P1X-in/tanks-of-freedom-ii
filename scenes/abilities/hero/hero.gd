class_name HeroUnitAbility
extends UnitAbility


func _init() -> void:
	TYPE = "hero"


func get_cooldown() -> int:
	var modified_cooldown: int = cooldown
	if source != null and source.level == 3:
		modified_cooldown = max(modified_cooldown - 1, 1)

	return modified_cooldown
