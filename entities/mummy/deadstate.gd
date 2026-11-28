extends State

@onready var character: Enemy = $"../.."

func enter():
	character.die()
