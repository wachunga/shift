extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite
@onready var player_collision: CollisionShape2D = $StaticBody2D/PlayerCollision

enum Direction {
	HORIZONTAL,
	VERTICAL
}

@export var direction: Direction = Direction.HORIZONTAL

func _ready() -> void:
	update_sprite("extend")
	player_collision.disabled = false

func down():
	update_sprite("retract")
	player_collision.set_deferred("disabled", true)
	
func up():
	update_sprite("extend")
	player_collision.set_deferred("disabled", false)	

func update_sprite(state: String) -> void:
	var prefix = "h_" if direction == Direction.HORIZONTAL else "v_"
	var new_animation = prefix + state
	
	if not sprite.animation == new_animation:
		sprite.play(new_animation)
