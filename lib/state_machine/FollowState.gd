class_name FollowState extends State

@export var character: CharacterBody2D
@export var move_speed := 40.0

var STOPPING_DISTANCE := 15

var player: Player
var noticed := false

func enter():
	player = get_tree().get_first_node_in_group("player")
	if not noticed:
		AudioManager.play_sfx("notice3.wav")
	noticed = true

func physics_update(_delta: float):
	if not is_instance_valid(player) or not player.health.is_alive: 
		return
	
	var direction = player.global_position - character.global_position
	
	if direction.length() > STOPPING_DISTANCE:
		# follow
		character.velocity = direction.normalized() * move_speed
	else:
		# stop because close enough
		character.velocity = Vector2()
