extends Area2D

@export var pull_strength: float = 80.0
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _on_body_entered(body: Node2D) -> void:
	var motion = body.get_node_or_null("ExternalMotion") as ExternalMotion
	if motion:
		motion.add_force(self)

func _on_body_exited(body: Node2D) -> void:
	var motion = body.get_node_or_null("ExternalMotion") as ExternalMotion
	if motion:
		motion.remove_force(self)
		
		
func get_external_velocity(pos: Vector2) -> Vector2:
	var circle := collision_shape.shape as CircleShape2D
	var radius := circle.radius
	
	var local_position := collision_shape.to_local(pos)
	var distance := local_position.length()
	
	# more intense closer to the middle of the area
	var intensity := 1.0 - clampf(distance / radius, 0.0, 1.0)

	var to_center := collision_shape.global_position - pos
	return to_center.normalized() * pull_strength * intensity
