extends CharacterBody2D

var speed := 80

## angle in degrees
var angle: float
var spawnPos: Vector2

var direction: Vector2

## Global rect of the shooter's sprite; the bullet stays y-sorted (behind it) until it leaves this
var shooter_rect: Rect2

## Drawn above tilemap layers (z 0) once clear of the shooter
const ABOVE_TILES_Z_INDEX := 1

func _ready() -> void:
	global_position = spawnPos
	
	var angle_radians := deg_to_rad(angle)
	direction = Vector2(0, -speed).rotated(angle_radians)
	global_rotation_degrees = rad_to_deg(direction.angle()) + 180

func _physics_process(_delta: float) -> void:
	velocity = direction
	move_and_slide()
	if z_index != ABOVE_TILES_Z_INDEX and not shooter_rect.grow(4).has_point(global_position):
		z_index = ABOVE_TILES_Z_INDEX

func _on_life_timer_timeout() -> void:
	queue_free()

func _on_hit_box_component_area_entered(area: Area2D) -> void:
	if area is HurtBoxComponent and area.is_own_hitbox($HitBoxComponent):
		return
	# note: damage is applied by the HurtBoxComponent
	queue_free()
