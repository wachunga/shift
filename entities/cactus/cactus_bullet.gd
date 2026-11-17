extends CharacterBody2D

@export var speed := 50

## angle in degrees
var angle: float
var spawnPos: Vector2

var direction: Vector2

func _ready() -> void:
	global_position = spawnPos
	
	var angle_radians = deg_to_rad(angle)
	direction = Vector2(0, -speed).rotated(angle_radians)
	global_rotation_degrees = rad_to_deg(direction.angle()) + 180

func _physics_process(_delta: float) -> void:
	velocity = direction
	move_and_slide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	# cacti also sit on the Player layer, so filter to the actual player
	if not body.is_in_group("player"):
		return
	print('hit!')
	queue_free()

func _on_life_timer_timeout() -> void:
	queue_free()
