class_name AttackPlayerState extends State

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




func physics_update(_delta: float):
	if not player or not player.health.is_alive:
		return
	
	# TODO: show animation, have a wind up etc
	# damage the player
	player.health.take_damage(damage)
