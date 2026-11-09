@tool
extends Marker2D

class_name StartingPosition

func _enter_tree() -> void:
	add_to_group("player_start")
