extends State

@onready var sprite: AnimatedSprite2D = $"../../AnimatedSprite2D"

func enter():
	sprite.play('dead')
