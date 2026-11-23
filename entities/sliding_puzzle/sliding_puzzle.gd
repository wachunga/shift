extends Node2D

signal puzzle_complete

func _on_puzzle_manager_puzzle_completed() -> void:
	puzzle_complete.emit()
