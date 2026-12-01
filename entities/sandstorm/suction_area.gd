extends Area2D

@export var pull_strength: float = 80.0
@onready var detect_range: CollisionShape2D = $CollisionShape2D

func _on_body_entered(body: Node2D) -> void:
	# the Player has this ExternalMotion component
	var motion = body.get_node_or_null("ExternalMotion") as ExternalMotion
	if motion:
		AudioManager.play_sfx("wind.wav", -10, 0.7)
		motion.add_force(self)

func _on_body_exited(body: Node2D) -> void:
	var motion = body.get_node_or_null("ExternalMotion") as ExternalMotion
	if motion:
		motion.remove_force(self)
		
		
func get_external_velocity(pos: Vector2) -> Vector2:
	var circle := detect_range.shape as CircleShape2D
	var detect_radius := circle.radius
	
	var local_position := detect_range.to_local(pos)
	var distance := local_position.length()
	
	# more intense closer to the middle of the area
	var intensity := 1.0 - clampf(distance / detect_radius, 0.0, 1.0)

	var to_center := detect_range.global_position - pos
	var speed := pull_strength * intensity
	var max_speed := to_center.length() / get_physics_process_delta_time()
	# cap speed so player never overshoots the center (which causes jitter)
	return to_center.normalized() * minf(speed, max_speed)
