## Identifies where damage can be received
## Make sure to add a Collision2D node as a child
class_name HurtBoxComponent extends Area2D

@export var health: HealthComponent

var invincible: bool = false

signal damaged(amount: int)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is HitBoxComponent and not is_own_hitbox(area):
		receive_hit(area.damage)

## True if the hitbox belongs to this entity (e.g. a bullet spawned as its child)
func is_own_hitbox(hitbox: Area2D) -> bool:
	return owner != null and owner.is_ancestor_of(hitbox)

## Single entry point for all incoming damage
func receive_hit(damage: int) -> void:
	print('receiving hits')
	if invincible:
		return

	damaged.emit(damage)

	if health:
		health.take_damage(damage)
