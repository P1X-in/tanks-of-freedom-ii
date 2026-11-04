class_name DamadgedTile
extends GameMapTile


@onready var explosion: ExplosionFx = $"explosion"
@onready var smoke: GPUParticles3D = $"smoke"

@export var is_smoking: bool = false


func _ready() -> void:
	if is_smoking:
		smoke.set_emitting(true)


func show_explosion() -> void:
	explosion.explode_a_bit()
