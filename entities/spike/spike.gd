@tool
extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite
@onready var player_collision: CollisionShape2D = $StaticBody2D/PlayerCollision

enum Direction {
	HORIZONTAL,
	VERTICAL
}
enum SpikeState {
	UP,
	DOWN
}

@export var direction: Direction = Direction.HORIZONTAL:
	set(value):
		direction = value
		apply_appearance()
	
@export var state: SpikeState = SpikeState.UP:
	set(value):
		state = value
		apply_appearance()

func _enter_tree():
	if Engine.is_editor_hint():
		apply_appearance()

func _ready() -> void:
	apply_appearance()
	
	if not Engine.is_editor_hint():
		player_collision.disabled = state == SpikeState.DOWN

## Called from crypt.dialogue
func is_down() -> bool:
	return state == SpikeState.DOWN

## Called from crypt.dialogue
func is_trap() -> bool:
	return is_in_group("trap")

func down():
	state = SpikeState.DOWN
	player_collision.set_deferred("disabled", true)
	
func up():
	state = SpikeState.UP
	player_collision.set_deferred("disabled", false)	

func apply_appearance() -> void:
	if not is_node_ready():
		return
	
	var prefix = "h_" if direction == Direction.HORIZONTAL else "v_"
	var suffix = "extend" if state == SpikeState.UP else "retract"
	var new_animation = prefix + suffix
	
	# Retracted spikes are flush with the floor, so draw them beneath anything walking over them
	sprite.z_index = -1 if state == SpikeState.DOWN else 0

	if sprite.animation != new_animation:
		sprite.play(new_animation)
