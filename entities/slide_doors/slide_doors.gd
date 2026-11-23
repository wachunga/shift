@tool
class_name SlideDoors extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var opened: bool = true:
	set(value):
		opened = value

		if is_node_ready():
			apply_appearance()

func _ready() -> void:
	apply_appearance(true)

func apply_appearance(instant: bool = false) -> void:
	if instant:
		animation_player.play("open")
		animation_player.seek(animation_player.current_animation_length if opened else 0.0, true)
		animation_player.pause()
	elif opened:
		open()
	else:
		close()

func open() -> void:
	animation_player.play("open")

func close() -> void:
	# TODO: player.pause() so they can't move during animation
	animation_player.play_backwards("open")
	await animation_player.animation_finished
