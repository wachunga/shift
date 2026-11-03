extends CharacterBody2D

const speed = 50
const idle_speed = 20
const chase_speed = Vector2.ZERO

@export var knockback_force: float = 250.0
@export var knockback_friction: float = 1000.0
var knockback_velocity := Vector2.ZERO
var movement_velocity := Vector2.ZERO

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

const xp = 10

var player_chase := false
var player = null
var health = 100

var enemy_alive = true

var random_dir = Vector2.ZERO
const idle = true
var idle_walking = false
var idle_stop = false

var can_take_damage = true

func enemy():
	pass

func _ready() -> void:
	add_to_group("damageable")
	player_chase = false
	sprite.play("idle_front")

func _physics_process(delta: float) -> void:
	if Global.dialogue_in_progress:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	random_direction()
	idle_walk()
	idle_animation()
	chasing_player(delta)
	chasing_animation()
	
	if enemy_alive:
		knockback_velocity = knockback_velocity.move_toward(
			Vector2.ZERO,
			knockback_friction * delta
		)
	else: 
		knockback_velocity = Vector2.ZERO

	# FIXME: the knockback happens too quickly - before the attack anim hits
	velocity = movement_velocity + knockback_velocity
	move_and_slide()

# IDLE WALK ----------------------------------

func random_direction():
	if idle and idle_walking == false:
		var random_delay = randf_range(1,3)
		$timer_direction.wait_time = random_delay + randf_range(1,3)
		$timer_walk.wait_time = random_delay
		$timer_direction.start()
		$timer_walk.start()
		random_dir = Vector2(randf_range(-10, 10), randf_range(-10, 10)).normalized()
		idle_walking = true
		idle_stop = false


func idle_walk():
	if not enemy_alive: return
	
	if idle and idle_stop == false:
		movement_velocity = random_dir * idle_speed
	else:
		movement_velocity = Vector2.ZERO

# PLAYER CHASE --------------------------------

func chasing_player(_delta: float):
	if not enemy_alive: return
	if not Global.player_alive: return
	
	if player_chase:
#		# alternative, consistent speed approach:
		#position += direction * speed * delta
		var distance = position.distance_to(player.position)
		if (distance > 12):
			var direction = (player.position - position).normalized()
			movement_velocity = direction  * speed


# ANIMATIONS ----------------------------------

func idle_animation():
	if player_chase: return
	if not enemy_alive: return
	
	if abs(random_dir.x) > abs(random_dir.y):
		sprite.play("idle_side")
		if random_dir.x < 0:
			sprite.flip_h = true
		else:
			sprite.flip_h = false

	if abs(random_dir.y) > abs(random_dir.x):
		if random_dir.y < 0:
			sprite.play("idle_back")
		else:
			sprite.play("idle_front")

func chasing_animation():
	if not enemy_alive: return
	if not Global.player_alive: return
	if not player_chase: return
	
	var vector_chase = (player.position - position).normalized()
	if abs(vector_chase.x) > abs(vector_chase.y):
		if sprite.animation != "walk_side":
			sprite.play("walk_side")
			sprite.flip_h = vector_chase.x < 0
	elif abs(vector_chase.x) < abs(vector_chase.y):
		if vector_chase.y > 0:
			if sprite.animation != "walk_front":
				sprite.play("walk_front")
		else:
			if sprite.animation != "walk_back":
				sprite.play("walk_back")


func take_damage(amount: int, attacker_position: Vector2) -> void:
	if not enemy_alive: return
	if not can_take_damage: return
	
	flash_hit()
	health -= amount
	print(name, " took ", amount, " damage. Health: ", health)
	can_take_damage = false
	$damage_cooldown.start()
	
	var knockback_direction := (
		global_position - attacker_position
	).normalized()

	knockback_velocity = knockback_direction * knockback_force

	if health <= 0:
		die()

func flash_hit():
	sprite.modulate = Color(5,5,5,1)
	await get_tree().create_timer(0.08).timeout

	if is_instance_valid(sprite):
		sprite.modulate = Color.WHITE

func die() -> void:
	movement_velocity = Vector2.ZERO
	sprite.play("death")
	$timer_death.start()
	enemy_alive = false

# SIGNALS -----------------------------------------------------

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_chase = true

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player = null
		player_chase = false


# TIMERS -----------------------------------------------------

func _on_damage_cooldown_timeout() -> void:
	$damage_cooldown.stop()
	can_take_damage = true


func _on_timer_direction_timeout() -> void:
	idle_walking = false


func _on_timer_walk_timeout() -> void:
	idle_stop = true


func _on_timer_death_timeout() -> void:
	Global.player_xp += xp
	self.queue_free()	
