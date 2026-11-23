extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _on_detection_area_body_entered(_body: Node2D) -> void:
	sprite.play("p-glow")


func _on_detection_area_body_exited(_body: Node2D) -> void:
	sprite.play("p-idle")
