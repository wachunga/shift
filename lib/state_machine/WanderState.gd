extends State
class_name WanderState

@export var character: CharacterBody2D
@export var move_speed := 10.0
@export var direction_change_interval: float = 2.0


var move_direction: Vector2
var timer: float = 0.0

# need to know distance to player in order to know when to transition to Follow
#var player: Player


func enter():
	#player = get_tree().get_first_node_in_group("player")
	pick_random_direction()
 
func pick_random_direction():
	move_direction = Vector2(randf_range(-1, 1), randf_range(-1,1)).normalized()
	timer = direction_change_interval

func update(delta: float):
	timer -= delta
	
	if timer <= 0:
		pick_random_direction()
 
func physics_update(_delta: float):
	if character:
		character.velocity = move_direction * move_speed

	#if not player.health.is_alive: return
	#var direction = player.global_position - character.global_position
	#if direction.length() < 50:
		#state_machine.change_state(self, "Follow")
