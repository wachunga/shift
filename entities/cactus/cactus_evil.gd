extends StaticBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_flash: DamageFlashComponent = $DamageFlashComponent

var CACTUS_BULLET = preload("res://entities/cactus/cactus-bullet.tscn")

enum dir_degrees {
	right = 90,
	down = 180,
	left = 270,
	up = 0,
	
	ne = 45,
	se = 90 + 45,
	sw = 180 + 45,
	nw = 270 + 45
}

var count = 0

func _ready() -> void:
	$ShootCooldown.timeout.connect(_on_cooldown_timeout)

func start_shooting() -> void:
	count = 0
	$ShootCooldown.start()
	
func stop_shooting() -> void:
	$ShootCooldown.stop()

func shoot_batch_compass():
	shoot(dir_degrees.down)
	shoot(dir_degrees.up)
	shoot(dir_degrees.left)
	shoot(dir_degrees.right)
	
func shoot_batch_diagonal():
	shoot(dir_degrees.ne)
	shoot(dir_degrees.nw)
	shoot(dir_degrees.se)
	shoot(dir_degrees.sw)
	
func shoot(angle: float):
	var instance = CACTUS_BULLET.instantiate()
	instance.angle = angle
	# 1px above cactus base so y-sort draws the bullet behind
	instance.spawnPos = global_position + Vector2(0, -1)
	add_child(instance)

func _on_cooldown_timeout():
	count += 1
	if count % 2 == 0:
		shoot_batch_compass()
	else:
		shoot_batch_diagonal()

func _on_health_component_hurt(_amount: int) -> void:
	damage_flash.flash()
