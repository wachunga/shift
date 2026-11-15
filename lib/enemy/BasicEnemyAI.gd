class_name BasicEnemyAI extends Node

@export var state_machine: StateMachine
@export var character: CharacterBody2D

@export var attack_range: float = 20.0
@export var follow_range: float = 60.0

var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player) or not player.health.is_alive:
		state_machine.change_state("Wander")
		return

	var distance = character.global_position.distance_to(player.global_position)

	match (state_machine.current_state.name):
		"Wander":
			if distance < follow_range:
				state_machine.change_state("Follow")
		"Follow":
			# TODO: whether an attack animation is finished
			# TODO: whether the enemy has detected the player
			if distance < attack_range:
				state_machine.change_state("Attack")
			elif distance > follow_range:
				# too far to follow
				state_machine.change_state("Wander")
		"Attack":
			if distance > attack_range:
				# out of reach
				state_machine.change_state("Follow")
