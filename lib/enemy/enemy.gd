extends CharacterBody2D
class_name Enemy

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(_delta: float) -> void:
	move_and_slide()
	
	# TODO: facing direction
	if velocity.length() > 0:
		sprite.play("walk_right")
	else:
		sprite.play("idle_down")
		pass
	
	if velocity.x > 0:
		sprite.flip_h = false
	elif velocity.x < 0:
		sprite.flip_h = true
