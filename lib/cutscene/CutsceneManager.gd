class_name CutsceneManager extends Node

var is_playing := false

var player: Player
var camera: Camera2D

@export var camera_position: Marker2D
@export var npc1: CharacterBody2D
@export var npc2: CharacterBody2D
@export var destination1: Marker2D
@export var object1: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	camera = player.camera

func start_cutscene(dialogue: DialogueResource, cue: String = "start"):
	if is_playing:
		return

	is_playing = true
	hide_hud()
	player.lock_movement()

	var balloon = DialogueManager.show_dialogue_balloon(
		dialogue,
		cue,
		# extra game states
		[self]
	)

	await balloon.tree_exited

	player.unlock_movement()
	show_hud()
	is_playing = false

func pan_camera(target: Node2D):
	var tween = create_tween()
	tween.tween_property(
		camera,
		"global_position",
		target.global_position,
		2.0
	)
	await tween.finished


func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout

func move_npc(npc: Node2D, destination: Node2D, parallel: bool = false) -> void:
	npc.move_to(destination.global_position)

	if not parallel:
		while npc.is_guided:
			await get_tree().process_frame


func move_npcs(npc_1: Node2D, dest1: Node2D, npc_2: Node2D, dest2: Node2D) -> void:
	npc_1.move_to(dest1.global_position)
	npc_2.move_to(dest2.global_position)

	while npc_1.is_guided or npc_2.is_guided:
		await get_tree().process_frame

	npc_1.stop_moving()
	npc_2.stop_moving()

func hide_object(obj: Node2D):
	var tween = create_tween()
	tween.tween_property(
		obj,
		"modulate:a",
		0.0,
		1.0
	)
	await tween.finished

func hide_hud():
	get_tree().call_group("hud", "hide")
func show_hud():
	get_tree().call_group("hud", "show")

func fade_out_in(duration: float = 2):
	FadeTransition.fade_out(duration)
	await FadeTransition.on_fade_transition_complete
	FadeTransition.fade_in()
	
func show_credits():
	get_tree().change_scene_to_file("res://scenes/credits.tscn")
