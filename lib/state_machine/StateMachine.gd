extends Node
class_name StateMachine

@export var initial_state: State
@export var active: bool = true

var states: Dictionary[String, State] = {}
var current_state: State

func _ready():
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.state_machine = self
			
	if initial_state:
		initial_state.enter()
		current_state = initial_state


func _process(delta: float) -> void:
	if !active: return
	
	if current_state:
		current_state.update(delta)
			
func _physics_process(delta: float) -> void:
	if !active: return
	
	if current_state:
		current_state.physics_update(delta)

func change_state(new_state_name):
	if !active: return
	#if state != current_state:
		#return

	var new_state = states.get(new_state_name.to_lower())
	assert(new_state, "State not found: " + new_state_name)
	
	if new_state == current_state:
		return
	
	if current_state:
		current_state.exit()
	
	print("entering new state", new_state_name)
	new_state.enter()
	
	current_state = new_state
