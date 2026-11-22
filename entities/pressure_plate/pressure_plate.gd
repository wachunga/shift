@tool
class_name PressurePlate extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

signal activated(value: bool)

## Whether the prsessure plate is down ("on") or up ("off")
@export var on: bool = false:
	set(value):
		on = value

		if is_node_ready():
			apply_appearance()

func apply_appearance() -> void:
	sprite.play("down" if on else "up")
		
## we decided to make pressure plates "one shot" - they can't be turned off
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and on == false:
		on = true
		apply_appearance()
		activated.emit(on)
