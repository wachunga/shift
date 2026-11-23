@tool
class_name PressurePlate extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var glow: Sprite2D = $Glow

signal activated(value: bool)

## Whether the prsessure plate is down ("on") or up ("off")
@export var on: bool = false:
	set(value):
		on = value

		if is_node_ready():
			apply_appearance()
			

enum COLOUR { red, yellow }

@export var colour: COLOUR = COLOUR.red:
	set(value):
		colour = value

		if is_node_ready():
			apply_appearance()

func apply_appearance() -> void:
	match colour:
		COLOUR.red:
			sprite.play("red_down" if on else "red_up")
		COLOUR.yellow:
			sprite.play("yellow_down" if on else "yellow_up")
			
		
## we decided to make pressure plates "one shot" - they can't be turned off
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and on == false:
		on = true
		apply_appearance()
		flash_glow()
		activated.emit(on)


func flash_glow() -> void:
	glow.visible = true
	glow.modulate.a = 0.0
	
	if colour == COLOUR.yellow:
		glow.modulate = Color.html("#fff089")
	else:
		glow.modulate = Color.html("#F6A2A8")

	var tween = create_tween()
	tween.tween_property(
		glow,
		"modulate:a",
		0.8,
		0.1
	)
	tween.tween_property(
		glow,
		"modulate:a",
		0.0,
		0.4
	)
	tween.tween_callback(func():
		glow.visible = false
	)
