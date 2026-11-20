extends Control


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		start_game()

	elif event is InputEventMouseButton and event.pressed:
		start_game()


func start_game():
	FadeTransition.fade_out_in()
	await FadeTransition.on_fade_out_complete
	get_tree().change_scene_to_file("res://scenes/game.tscn")
