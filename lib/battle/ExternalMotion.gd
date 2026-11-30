## Allows entities to be affected by knockback, sandstorm suction, etc
class_name ExternalMotion extends Node

@export var knockback_friction := 700.0

var force_sources: Array[Node2D] = []
var knockback_velocity := Vector2.ZERO

func add_force(source: Node) -> void:
	if not force_sources.has(source):
		force_sources.append(source)

func remove_force(source: Node) -> void:
	force_sources.erase(source)

# called by Player
func get_force_velocity(position: Vector2) -> Vector2:
	var total := Vector2.ZERO
	
	for i in range(force_sources.size() - 1, -1, -1):
		var source = force_sources[i]
		
		if not is_instance_valid(source):
			force_sources.remove_at(i)
			continue
		
		if source.has_method("get_external_velocity"):
			total += source.get_external_velocity(position)
	
	return total

func apply_knockback(direction: Vector2, strength: float = 20) -> void:
	knockback_velocity = direction.normalized() * strength

func is_knocked_back() -> bool:
	return not knockback_velocity.is_zero_approx()

# called by Player
func update_motion(delta: float) -> void:
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
