extends State

var player: Player

func enter():
	player = get_tree().get_first_node_in_group("player")

func physics_update(_delta: float):
	if not player or not player.health.is_alive:
		return
	
	# really nothing to do here, because ContactHurts does all we need
	# mummies aren't very smart
