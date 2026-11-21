extends Node2D

## all plates in this group must be down in order to succeed

func up():
	for plate in get_children():
		plate.up()

func down():
	for plate in get_children():
		plate.down()
