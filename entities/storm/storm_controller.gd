extends Node

@onready var warm_tint: ColorRect = %WarmTint
@onready var sand_particles: GPUParticles2D = %GPUParticles2D

@export var push_player: bool = false

var alpha_tween: Tween
var motion: ExternalMotion

func start_sandstorm() -> void:
	warm_tint.visible = true
	sand_particles.emitting = true
	
	randomize_storm()
	
	if push_player:
		var player = get_tree().get_first_node_in_group("player")
		motion = player.get_node_or_null('ExternalMotion')
		motion.add_force(self)

func end_sandstorm() -> void:
	warm_tint.visible = false
	sand_particles.emitting = false
	
	if alpha_tween and alpha_tween.is_running():
		alpha_tween.kill()
	
	if push_player:
		motion.remove_force(self)

func randomize_storm():
	alpha_tween = create_tween()
	alpha_tween.tween_property(warm_tint, "modulate:a", randf_range(0.7, 0.95), randf_range(0.5, 2.0))
	alpha_tween.tween_callback(randomize_storm)

# pushes back the player
func get_external_velocity(_pos: Vector2) -> Vector2:
	return Vector2(randi_range(-60, -30), 0)
