extends State
class_name AttackPlayerState

@export var character: CharacterBody2D
@export var damage := 5
@export var attack_range := 20

## Attack the player
## if player gets too far away, switch to Follow state
## if player dies, switch to Wander state
## if enemy health drops too low, switch to Dead state

var player: Player

func enter():
	player = get_tree().get_first_node_in_group("player")

	if not player.health.died.is_connected(_on_player_died):
		player.health.died.connect(_on_player_died)

func exit() -> void:
	if player.health.died.is_connected(_on_player_died):
		player.health.died.disconnect(_on_player_died)

func physics_update(_delta: float):
	# TODO: show animation, have a wind up etc
	# damage the player
	player.health.take_damage(damage)

	var direction = player.global_position - character.global_position
	# too far to hit
	if direction.length() > attack_range:
		state_machine.change_state(self, "Follow")

func _on_player_died():
	if state_machine.current_state != self:
		return
	
	state_machine.change_state(self, "Wander")
