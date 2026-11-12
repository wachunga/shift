extends State
class_name FollowState

@export var character: CharacterBody2D
@export var move_speed := 40.0

# only supports following player for now
var player: Player

func enter():
	player = get_tree().get_first_node_in_group("player")

func physics_update(_delta: float):
	if not player.health.is_alive: return
	
	var direction = player.global_position - character.global_position
	
	if direction.length() > 15:
		# follow
		character.velocity = direction.normalized() * move_speed
	else:
		# stop because close enough
		character.velocity = Vector2()

	if direction.length() < 20:
		# close enough to attack
		state_machine.change_state(self, "Attack")
	elif direction.length() > 100:
		# too far to follow
		state_machine.change_state(self, "Wander")
