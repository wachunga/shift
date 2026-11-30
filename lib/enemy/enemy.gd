@tool

## Simple enemy whose behaviour comes from their states (Wander, Follow, Attack, etc)
class_name Enemy extends CharacterBody2D

@export_category("Appearance")
@export var sprite_frames: SpriteFrames:
	set(value):
		sprite_frames = value

		if is_node_ready():
			apply_appearance()

		if is_inside_tree():
			update_configuration_warnings()

@export var collision: CollisionShape2D
@export var external_motion: ExternalMotion

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing := "down"
var is_dead := false

func _ready() -> void:
	# The setter runs before the node is ready when loading from a scene, so apply here.
	apply_appearance()

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	if sprite.sprite_frames.has_animation("dead"):
		sprite.play("dead")
	if collision:
		# don't block the player, eg in hallways
		collision.set_deferred("disabled", true)

func _physics_process(delta: float) -> void:
	if is_dead: return
	
	if external_motion and external_motion.is_knocked_back():
		# Knockback overrides everything else
		velocity = external_motion.knockback_velocity

	move_and_slide()

	if external_motion:
		external_motion.update_motion(delta)
	
	update_animation()

func apply_appearance() -> void:
	if not is_node_ready() or sprite_frames == null:
		return

	sprite.stop()
	sprite.sprite_frames = sprite_frames
	update_animation()

func update_animation() -> void:
	if not is_node_ready() or sprite.sprite_frames == null:
		return
	
	var moving := velocity.length_squared() > 1.0
	if moving:
		if abs(velocity.x) > abs(velocity.y):
			facing = "right" if velocity.x > 0 else "left"
		else:
			facing = "down" if velocity.y > 0 else "up"
	
	var animation_name := "idle_" + facing

	if moving and not Engine.is_editor_hint():
		animation_name = "walk_" + facing

	# Don't attempt to play missing animations
	if not sprite.sprite_frames.has_animation(animation_name):
		push_warning("Enemy does not have animation: %s" % animation_name)
		return

	if Engine.is_editor_hint():
		sprite.stop()
		sprite.animation = animation_name
		sprite.frame = 0
	elif sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)
