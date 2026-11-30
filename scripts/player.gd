extends CharacterBody2D
class_name Player

const SPEED: int = 100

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

@onready var directional_stuff: Node2D = $DirectionalStuff
@onready var actionable_finder: Area2D = %ActionableFinder

@onready var attack_hitbox: HitBoxComponent = %AttackHitBoxComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	SceneManager.map_changed.connect(_on_map_changed)
	CameraShake.register_camera(camera)

	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

	sprite.animation_finished.connect(_on_animation_finished)
	
	health.health_changed.connect(_on_health_changed)
	health.hurt.connect(_on_hurt)
	health.died.connect(_on_died)

# TODO: can we remove this now? other code should prefer get group "player"
func player():
	pass

func _on_dialogue_started(_resource):
	Global.dialogue_in_progress = true

func _on_dialogue_ended(_resource):
	Global.dialogue_in_progress = false

func lock_movement():
	locked = true
	
func unlock_movement():
	locked = false

func _unhandled_input(event: InputEvent) -> void:
	if locked: return
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		check_actionables()

func check_actionables():
	print('pressing interact')
	var actionables = actionable_finder.get_overlapping_areas() + actionable_finder.get_overlapping_bodies()
	for actionable in actionables:
		if actionable.has_method("action"):
			actionable.action()
			return
	#if actionables.size() > 0:
		#var actionable = actionables.get(0)
		#actionable.action()
		#return

func _physics_process(delta: float) -> void:
	# lock movement while in dialogue or when swinging
	if Global.dialogue_in_progress or action_state == ActionState.ATTACK or locked:
		velocity = Vector2.ZERO
		move_and_slide()
		movement_state = MovementState.IDLE
		update_movement_animation()
		return
	
	player_movement(delta)
	
	rotate_hitboxes()
	player_attack()

	#death() 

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

	if Input.is_action_just_pressed("attack"):
		print('we are attacking')
		action_state = ActionState.ATTACK
		
		sprite.play("attack_" + get_facing_name())
		attack_hitbox.position = DEFAULT_HITBOX_POSITION
		if facing == Facing.UP:
			attack_hitbox.position.x = 7
		elif facing == Facing.DOWN:
			attack_hitbox.position.x = -3
		elif facing == Facing.RIGHT:
			attack_hitbox.position.y = 5
		
		attack_hitbox.enable()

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
		velocity = input_dir * SPEED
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
	#sprite.flip_h = facing == Facing.LEFT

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

#func death():
		#if Input.is_action_just_pressed("Yes"):
			#FileExport.load_game()
			#Global.player_alive = true

# SIGNALS -----------------------------------------

# TIMERS -----------------------------------------

func _on_health_changed(hp: int, max_hp: int) -> void:
	$health_bar.value = hp
	
	if hp >= max_hp:
		$health_bar.visible = false
	else:
		$health_bar.visible = true	

func _on_hurt(_amount: int) -> void:
	damage_flash.flash()

func _on_died() -> void:
	Global.player_alive = false
	sprite.play("dead")
	$health_bar.visible = false
	$death_timer.start()

func _on_animation_finished() -> void:
	if action_state == ActionState.ATTACK:
		action_state = ActionState.FREE
		attack_hitbox.disable()
		print('attack over')

func _on_health_regen_timer_timeout() -> void:
	health.heal(5)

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
	sprite.play("idle_down")
	unlock_movement()

## like when teleporting
func dissolve() -> void:
	await dissolve_component.run()
func undissolve() -> void:
	await dissolve_component.undo()

# Cutscene stuff

## Appear to walk right without actually moving
func cutscene_walk_right(speed: float = 1.0):
	sprite.play("walk_right", speed)
	
func cutscene_down():
	sprite.play("down")

func turn_down():
	facing = Facing.DOWN
	update_movement_animation()
