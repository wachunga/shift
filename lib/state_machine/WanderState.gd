class_name WanderState extends State

@export var character: CharacterBody2D
@export var move_speed := 10.0
@export var direction_change_interval := 2.0

var move_direction: Vector2
var timer: float = 0.0

func enter():
	pick_random_direction()

func exit():
	timer = 0
 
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
