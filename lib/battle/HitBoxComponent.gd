class_name HitBoxComponent extends Area2D

## How much damage to do on a hit
@export var damage: int = 10

## Bullets should be active always, swords only when swung
@export var active_on_start := true

@export var knockback_strength: float = 200.0

func _ready() -> void:
	_set_shapes_disabled(!active_on_start)

func enable() -> void:
	_set_shapes_disabled(false)

func disable() -> void:
	_set_shapes_disabled(true)

func _set_shapes_disabled(value: bool) -> void:
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred("disabled", value)
