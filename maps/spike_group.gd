extends Node2D

## move all spikes in this group together

func up():
	for spike in get_children():
		spike.up()

func down():
	for spike in get_children():
		spike.down()
