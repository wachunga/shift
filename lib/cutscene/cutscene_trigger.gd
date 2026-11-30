extends Area2D

@export var dialogue: DialogueResource
#@export var cutscene_controller: CutsceneController
@export var cutscene_manager: Node

var triggered := false

func _on_body_entered(body: Node2D):
	if triggered:
		return

	print('starting dialogue ' + dialogue.to_string())
	if body.is_in_group("player"):
		triggered = true
		cutscene_manager.start_cutscene(dialogue)
