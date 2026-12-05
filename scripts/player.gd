extends CharacterBody2D
class_name Player

@export var move_speed: float = 100.0

@onready var health: HealthComponent = $HealthComponent
@onready var damage_flash: DamageFlashComponent = $DamageFlashComponent
@onready var external_motion: ExternalMotion = $ExternalMotion
@onready var camera: Camera2D = $MapCamera
@onready var dissolve_component: DissolveComponent = $DissolveComponent

enum ActionState {
	FREE,
	ATTACK
}
enum Facing {
	UP,
	DOWN,
	LEFT,
	RIGHT
}
enum MovementState {
	IDLE,
	WALK
}


var action_state: ActionState = ActionState.FREE
var facing: Facing = Facing.DOWN
var movement_state: MovementState = MovementState.IDLE

## lock movement during cutscenes etc
var locked = false
## animation started by a cutscene; blocks automatic animation/movement until cleared
var is_guided := false
var destination := Vector2.ZERO
var original_speed: float
## keeps a cutscene pose (eg "down") showing until the player moves
var holding_cutscene_pose := false

@onready var directional_stuff: Node2D = $DirectionalStuff
@onready var actionable_finder: Area2D = %ActionableFinder

@onready var attack_hitbox: HitBoxComponent = %AttackHitBoxComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	original_speed = move_speed
	SceneManager.map_changed.connect(_on_map_changed)
	CameraShake.register_camera(camera)

	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_sprite_frame_changed)
	
	#health.health_changed.connect(_on_health_changed)
	health.hurt.connect(_on_hurt)
	health.died.connect(_on_died)

func _on_dialogue_started(_resource):
	Global.dialogue_in_progress = true

func _on_dialogue_ended(_resource):
	Global.dialogue_in_progress = false

func lock_movement():
	locked = true
	
func unlock_movement():
	locked = false

## stop in place and show the idle animation for the current facing
func halt() -> void:
	velocity = Vector2.ZERO
	movement_state = MovementState.IDLE
	update_movement_animation()

func _unhandled_input(event: InputEvent) -> void:
	if locked: return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		check_actionables()
	elif event.is_action_pressed("attack") and not event.is_echo():
		get_viewport().set_input_as_handled()
		player_attack()

func check_actionables() -> void:
	var target := get_target_actionable()
	if target:
		target.action()

## the actionable that interact would trigger; when several overlap (eg adjacent puzzle pieces), the one nearest the interact point
func get_target_actionable() -> Node2D:
	var actionables = actionable_finder.get_overlapping_areas() + actionable_finder.get_overlapping_bodies()
	var probe: Vector2 = actionable_finder.get_node("CollisionShape2D").global_position
	var closest: Node2D = null
	var closest_dist := INF
	for actionable in actionables:
		if not actionable.has_method("action"):
			continue
		var dist := probe.distance_squared_to(actionable.global_position)
		if dist < closest_dist:
			closest_dist = dist
			closest = actionable
	return closest

func _physics_process(delta: float) -> void:	
	if is_guided:
		var direction = global_position.direction_to(destination)
		velocity = direction * move_speed
		movement_state = MovementState.WALK
		move_and_slide()
		update_movement_animation()
		if global_position.distance_to(destination) < 3.0:
			global_position = destination
			stop_moving()
		return
		
	# lock movement while in dialogue or when swinging
	if Global.dialogue_in_progress or action_state == ActionState.ATTACK or locked:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	player_movement(delta)
	
	rotate_hitboxes()

## important for attacks and actionables
func rotate_hitboxes() -> void:
	match facing:
		Facing.UP:
			directional_stuff.rotation_degrees = 270
		Facing.DOWN:
			directional_stuff.rotation_degrees = 90
		Facing.RIGHT:
			directional_stuff.rotation_degrees = 0
		Facing.LEFT:
			directional_stuff.rotation_degrees = 180

# we save this because it needs to vary according to the sword art
var DEFAULT_HITBOX_POSITION = Vector2(0, 11)

func player_attack() -> void:
	if not health.is_alive: return
	# same conditions that previously skipped the attack check in _physics_process
	if is_guided or Global.dialogue_in_progress or action_state == ActionState.ATTACK: return

	action_state = ActionState.ATTACK
	holding_cutscene_pose = false
	
	sprite.play("attack_" + get_facing_name())
	AudioManager.play_sfx("swing2.wav")
	attack_hitbox.position = DEFAULT_HITBOX_POSITION
	if facing == Facing.UP:
		attack_hitbox.position.x = 7
	elif facing == Facing.DOWN:
		attack_hitbox.position.x = -3
	elif facing == Facing.RIGHT:
		attack_hitbox.position.y = 5
	
	# hitbox is enabled/disabled per frame in _on_sprite_frame_changed
	attack_hitbox.disable()

## skips windup (0) and recovery (3) frames
const ATTACK_ACTIVE_FRAMES := [1, 2]

func _on_sprite_frame_changed() -> void:
	var is_attacking := action_state == ActionState.ATTACK and String(sprite.animation).begins_with("attack_")
	if is_attacking and sprite.frame in ATTACK_ACTIVE_FRAMES:
		attack_hitbox.enable()
	else:
		attack_hitbox.disable()

func _on_map_changed(map: Node2D) -> void:
	var bounds = map.get_camera_bounds()
	print("map changed to ", map.name, bounds)
	set_camera_bounds(bounds)

func set_camera_bounds(bounds: Rect2) -> void:
	camera.limit_left = int(bounds.position.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_right = int(bounds.end.x)
	camera.limit_bottom = int(bounds.end.y)

func player_movement(delta: float):
	if not health.is_alive: return
	
	# take input
	var input_dir := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	if external_motion.is_knocked_back():
		# Knockback overrides player control
		velocity = external_motion.knockback_velocity
	else:
		# Normal movement + environmental forces (eg sandstorm)
		velocity = input_dir * move_speed
		velocity += external_motion.get_force_velocity(global_position)

	move_and_slide()

	external_motion.update_motion(delta)

	# update states
	if input_dir == Vector2.ZERO:
		movement_state = MovementState.IDLE
	else: 
		movement_state = MovementState.WALK
		# Update facing only when there is directional input
		if input_dir.x != 0:
			facing = Facing.LEFT if input_dir.x < 0 else Facing.RIGHT
		elif input_dir.y != 0:
			facing = Facing.UP if input_dir.y < 0 else Facing.DOWN

	# animate
	update_movement_animation()

func update_movement_animation() -> void:
	if holding_cutscene_pose:
		if movement_state == MovementState.IDLE:
			return
		holding_cutscene_pose = false

	var prefix := "walk_" if movement_state == MovementState.WALK else "idle_"
	var anim_name = prefix + get_facing_name()
	
	if sprite.animation != anim_name:
		sprite.play(anim_name)

func get_facing_name() -> String:
	match facing:
		Facing.UP:
			return "up"
		Facing.DOWN:
			return "down"
		Facing.LEFT:
			return "left"
		Facing.RIGHT:
			return "right"
	return "down"

# SIGNALS -----------------------------------------

# TIMERS -----------------------------------------
#
#func _on_health_changed(hp: int, max_hp: int) -> void:
	#$health_bar.value = hp
	#
	#if hp >= max_hp:
		#$health_bar.visible = false
	#else:
		#$health_bar.visible = true	

func _on_hurt(_amount: int) -> void:
	damage_flash.flash()

func _on_died() -> void:
	Global.player_alive = false
	sprite.play("dead")
	#$health_bar.visible = false
	AudioManager.stop_bgm()
	$death_timer.start()

func _on_animation_finished() -> void:
	if action_state == ActionState.ATTACK:
		action_state = ActionState.FREE
		attack_hitbox.disable()
		print('attack over')

func _on_health_regen_timer_timeout() -> void:
	pass
	#health.heal(5)

func _on_death_timer_timeout() -> void:
	await SceneManager.restart_current_map(2.0)

## called by SceneManager when the map restarts after death
func revive() -> void:
	health.revive()
	Global.player_alive = true
	action_state = ActionState.FREE
	attack_hitbox.disable()
	external_motion.knockback_velocity = Vector2.ZERO
	velocity = Vector2.ZERO
	facing = Facing.DOWN
	movement_state = MovementState.IDLE
	holding_cutscene_pose = false
	sprite.play("idle_down")
	unlock_movement()

## like when teleporting
func dissolve() -> void:
	await dissolve_component.run()
func undissolve() -> void:
	await dissolve_component.undo()

# Cutscene stuff
	
## holds the pose (even across map transfers) until the player starts moving
func cutscene_down():
	holding_cutscene_pose = true
	sprite.play("down")

func turn_down():
	facing = Facing.DOWN
	movement_state = MovementState.IDLE
	update_movement_animation()

func turn_up():
	facing = Facing.UP
	movement_state = MovementState.IDLE
	update_movement_animation()

func turn_right():
	facing = Facing.RIGHT
	movement_state = MovementState.IDLE
	update_movement_animation()

## move and animate as needed to arrive at destination
## script can check is_guided to see if they've arrived yet
func move_to(target: Vector2, speed: float = move_speed):
	print('moving to')
	move_speed = speed
	is_guided = true
	destination = target
	movement_state = MovementState.WALK

func stop_moving():
	print('stopping')
	is_guided = false
	move_speed = original_speed
	movement_state = MovementState.IDLE
	velocity = Vector2.ZERO

func cube_glow():
	var blue = "#2789cd"
	var purple = "#9052bc"
	var green = "#42a459"
	var duration = 2.0
	
	damage_flash.flash_duration = duration
	damage_flash.flash_color = Color.html(blue)
	damage_flash.flash()
	
	await get_tree().create_timer(duration).timeout
	
	damage_flash.flash_color = Color.html(purple)
	damage_flash.flash()
	
	await get_tree().create_timer(duration).timeout

	damage_flash.flash_color = Color.html(green)
	damage_flash.flash()	
	
	await get_tree().create_timer(duration).timeout
	

## Freeze the camera in place so the player can walk off screen (e.g. cutscenes)
func detach_camera() -> void:
	var pos := camera.global_position
	camera.top_level = true
	camera.global_position = pos

## Snap the camera back to following the player
func attach_camera() -> void:
	camera.top_level = false
	camera.position = Vector2.ZERO
	camera.reset_smoothing()
