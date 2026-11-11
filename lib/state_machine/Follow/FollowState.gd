extends State
class_name FollowState

@export var character: CharacterBody2D
@export var move_speed := 40.0

# only supports following player for now
var followed: CharacterBody2D

func enter():
	followed = get_tree().get_first_node_in_group("player")

func physics_update(_delta: float):
	var direction = followed.global_position - character.global_position
	
	if direction.length() > 15:
		# follow
		character.velocity = direction.normalized() * move_speed
	else:
		# stop because close enough
		character.velocity = Vector2()

	# too far to follow
	if direction.length() > 100:
		state_machine.change_state(self, "Wander")
