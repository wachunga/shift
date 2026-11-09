@tool
extends CharacterBody2D

class_name NPC

enum MovementMode {
	STATIONARY,
	RANDOM_WANDER
}

const DIRECTIONS := [
	Vector2.DOWN,
	Vector2.UP,
	Vector2.LEFT,
	Vector2.RIGHT
]

@export_category("Appearance")

@export var sprite_frames: SpriteFrames:
	set(value):
		sprite_frames = value

		if is_node_ready():
			apply_appearance()

		if is_inside_tree():
			update_configuration_warnings()

@export_enum("Down", "Up", "Left", "Right")
var starting_direction: int = 0:
	set(value):
		starting_direction = value

		if is_node_ready():
			facing = DIRECTIONS[value]
			update_animation()

@export_category("Movement")
@export var movement_mode: MovementMode = MovementMode.STATIONARY

@export_group("Wandering")
@export_range(4.0, 100.0, 1.0) var move_speed := 24.0
@export_range(0.2, 10.0, 0.1) var min_wait := 1.0
@export_range(0.2, 10.0, 0.1) var max_wait := 3.0

# TODO: wander radius has bugs
#@export_range(8.0, 256.0, 8.0) var wander_radius := 48.0

@onready var actionable: DialogueActionable2D = $DialogueActionable2D

@export_category("Dialogue")
## Which file to read dialogue from when interacted with (from the `dialogue` folder).
## 
## If empty, the character won't respond at all.
@export var dialogue_resource: DialogueResource
## Which part of the dialogue to start from
@export var dialogue_key: String = "start"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D



var home_position: Vector2
var facing := Vector2.DOWN
var walking := false
var is_interacting := false

# delay until choosing next action
var action_timer := 0.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	facing = DIRECTIONS[starting_direction]
	apply_appearance()
	
	# Preview visuals, but don't run gameplay in editor.
	if Engine.is_editor_hint():
		return
	
	rng.randomize()
	motion_mode = MOTION_MODE_FLOATING
	home_position = global_position
	
	actionable.dialogue_resource = dialogue_resource
	actionable.dialogue_cue = dialogue_key 
	
	actionable.actioned.connect(_on_actioned)
	actionable.dialogue_ended.connect(func(): is_interacting = false)

	choose_next_action()


func apply_appearance() -> void:
	if not is_node_ready():
		return

	print('applying apperance', facing)
	sprite.stop()
	sprite.sprite_frames = sprite_frames
	update_animation()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	if is_interacting or movement_mode == MovementMode.STATIONARY:
		velocity = Vector2.ZERO
		walking = false
		update_animation()
		return

	action_timer -= delta

	if action_timer <= 0.0:
		choose_next_action()

	if walking:
		# don't wander too far from starting position
		#if global_position.distance_to(home_position) >= wander_radius:
			#walking = false
			#velocity = Vector2.ZERO
			#action_timer = rng.randf_range(min_wait, max_wait)
		#else:
		velocity = facing * move_speed
		move_and_slide()

		if get_slide_collision_count() > 0:
			walking = false
			velocity = Vector2.ZERO
			action_timer = rng.randf_range(min_wait, max_wait)
	else:
		velocity = Vector2.ZERO

	update_animation()

func choose_next_action() -> void:
	walking = rng.randf() < 0.65

	if walking:
		facing = DIRECTIONS[rng.randi_range(0, 3)]
		action_timer = rng.randf_range(0.3, 0.8)
	else:
		action_timer = rng.randf_range(min_wait, max_wait)

func update_animation() -> void:
	if not is_node_ready() or sprite.sprite_frames == null:
		return
	
	var direction_name := "down"

	if facing == Vector2.UP:
		direction_name = "up"
	elif facing == Vector2.LEFT:
		direction_name = "left"
	elif facing == Vector2.RIGHT:
		direction_name = "right"

	var animation_name := "idle_" + direction_name

	if walking and not is_interacting and not Engine.is_editor_hint():
		animation_name = "walk_" + direction_name

	# Don't attempt to play missing animations
	if not sprite.sprite_frames.has_animation(animation_name):
		push_warning("NPC does not have animation: %s" % animation_name)
		return

	if Engine.is_editor_hint():
		sprite.stop()
		sprite.animation = animation_name
		sprite.frame = 0
	elif sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)

func _on_actioned() -> void:
	if dialogue_resource == null:
		return
		
	is_interacting = true
	
	# turn to face the player
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		var to_player := player.global_position - global_position
		if abs(to_player.x) > abs(to_player.y):
			facing = Vector2.RIGHT if to_player.x > 0 else Vector2.LEFT
		else:
			facing = Vector2.DOWN if to_player.y > 0 else Vector2.UP
	walking = false
	update_animation()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()

	if sprite_frames == null:
		warnings.append("NPC has no SpriteFrames resource assigned.")
	elif not sprite_frames.has_animation("idle_down"):
		warnings.append("SpriteFrames is missing the idle_down animation.")

	if dialogue_resource == null:
		warnings.append("NPC has no dialogue resource.")
	# missing dialogue cue just starts at the beginning	
	#elif dialogue_key.is_empty():
		#warnings.append("NPC has no dialogue key.")

	return warnings
