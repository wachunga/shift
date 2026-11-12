@tool
extends CharacterBody2D

## Simple enemy whose behaviour comes from their states (Wander, Follow, Attack, etc)
class_name Enemy

## Does the enemy chase the player?
@export var chases: bool = false
# FIXME: how to use the above to conditionally enable the Follow state?

@export_category("Appearance")
@export var sprite_frames: SpriteFrames:
	set(value):
		sprite_frames = value

		if is_node_ready():
			apply_appearance()

		if is_inside_tree():
			update_configuration_warnings()

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing := "down"

func _ready() -> void:
	# The setter runs before the node is ready when loading from a scene, so apply here.
	apply_appearance()

func _physics_process(_delta: float) -> void:
	move_and_slide()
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
