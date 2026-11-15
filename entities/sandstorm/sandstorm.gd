#extends Enemy
extends CharacterBody2D

func _ready() -> void:
	#super()
	print('I am a sandstorm')

func _physics_process(_delta: float) -> void:
	move_and_slide()
