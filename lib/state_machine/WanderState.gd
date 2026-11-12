extends State
class_name WanderState

@export var character: CharacterBody2D
@export var move_speed := 10.0

var move_direction: Vector2
var wander_time: float

# need to know distance to player in order to know when to transition to Follow
var player: Player

func randomize_wander():
	move_direction = Vector2(randf_range(-1, 1), randf_range(-1,1)).normalized()
	wander_time = randf_range(1,3)

func enter():
	player = get_tree().get_first_node_in_group("player")
	randomize_wander()
 
func update(delta: float):
	if wander_time > 0:
		wander_time -= delta
	else:
		randomize_wander()
 
func physics_update(_delta: float):
	if character:
		character.velocity = move_direction * move_speed

	if not player.health.is_alive: return
	var direction = player.global_position - character.global_position
	if direction.length() < 50:
		state_machine.change_state(self, "Follow")
