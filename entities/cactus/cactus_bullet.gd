extends CharacterBody2D

var speed := 80

## angle in degrees
var angle: float
var spawnPos: Vector2

var direction: Vector2

func _ready() -> void:
	global_position = spawnPos
	
	var angle_radians := deg_to_rad(angle)
	direction = Vector2(0, -speed).rotated(angle_radians)
	global_rotation_degrees = rad_to_deg(direction.angle()) + 180

func _physics_process(_delta: float) -> void:
	velocity = direction
	move_and_slide()

func _on_life_timer_timeout() -> void:
	queue_free()

func _on_hit_box_component_area_entered(area: Area2D) -> void:
	if area is HurtBoxComponent and area.is_own_hitbox($HitBoxComponent):
		return
	# note: damage is applied by the HurtBoxComponent
	queue_free()
