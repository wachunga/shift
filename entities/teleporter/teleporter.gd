extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

enum COLOR { purple, blue, green }

@export var glow_color: COLOR = COLOR.purple

func _ready():
	update_appearance()

func _on_detection_area_body_entered(_body: Node2D) -> void:
	match glow_color:
		COLOR.blue:
			sprite.play("b-glow")
		COLOR.green:
			sprite.play("g-glow")
		_:
			sprite.play("p-glow")


func _on_detection_area_body_exited(_body: Node2D) -> void:
	update_appearance()

func update_appearance():
	match glow_color:
		COLOR.blue:
			sprite.play("b-idle")
		COLOR.green:
			sprite.play("g-idle")
		_:
			sprite.play("p-idle")
