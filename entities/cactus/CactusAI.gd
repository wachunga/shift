class_name CactusAI extends Node

@export var state_machine: StateMachine
@export var character: StaticBody2D

@export var wake_range: float = 120.0

var sprite: AnimatedSprite2D
var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
	sprite = character.find_child("AnimatedSprite2D")
	if not sprite.sprite_frames.has_animation("sleeping") or not sprite.sprite_frames.has_animation("wakeup"):
		push_error("Cactus sprite is missing sleeping/wake animations")

func _physics_process(_delta: float) -> void:
	if state_machine.current_state.name == "Dead":
		return

	if not is_instance_valid(player) or not player.health.is_alive:
		state_machine.change_state("Asleep")
		character.stop_shooting()
		return

	var distance = character.global_position.distance_to(player.global_position)

	# Note: these states don't do much internally — we do everything here
	match (state_machine.current_state.name):
		"Dead":
			# do nothing when dead
			pass
		"Asleep":
			if distance <= wake_range:
				# waking up
				play_if_available("wakeup")
				await sprite.animation_finished
				if state_machine.current_state.name == "Dead":
					return
				state_machine.change_state("Awake")
			else:
				# just sleeping away
				play_if_available("sleeping")
		"Awake":
			if distance > wake_range:
				# back to sleep
				character.stop_shooting()
				play_if_available("sleep")
				await sprite.animation_finished
				if state_machine.current_state.name == "Dead":
					return
				state_machine.change_state("Asleep")
			else:
				# if not already, start shooting
				if sprite.animation != "shoot":
					character.start_shooting()
					play_if_available("shoot")

func play_if_available(anim: String) -> void:
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)

func _on_health_component_died() -> void:
	character.stop_shooting()
	state_machine.change_state("Dead")
