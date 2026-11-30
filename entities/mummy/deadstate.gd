extends State

@export var character: CharacterBody2D

func enter():
	if character:
		character.die()
