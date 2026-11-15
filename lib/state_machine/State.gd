
## Note: states should not know about other states!
## they only control what is in their own state, like setting velocity
class_name State extends Node

var state_machine: StateMachine

func enter() -> void:
	pass
	
func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass
	
	
