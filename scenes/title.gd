extends Control

@export var title_music: AudioStream

@onready var title: Control = $Title
@onready var instructions: Control = $Instructions

func _ready() -> void:
	AudioManager.play_bgm(title_music, "title", 1.0)
	
	title.modulate.a = 0.0
	instructions.modulate.a = 0.0
	
	await get_tree().create_timer(0.5).timeout
	
	var fade_in = create_tween()
	fade_in.tween_property(title, "modulate:a", 1.0, 4)
	
	await get_tree().create_timer(6).timeout
	
	var fade_in2 = create_tween()
	fade_in2.tween_property(instructions, "modulate:a", 1.0, 1)
	#instructions.modulate.a = 1.0


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		start_game()

	elif event is InputEventMouseButton and event.pressed:
		start_game()

	elif event is InputEventJoypadButton and event.pressed:
		start_game()

func start_game():
	FadeTransition.fade_out_in()
	await FadeTransition.on_fade_out_complete
	get_tree().change_scene_to_file("res://scenes/game.tscn")
