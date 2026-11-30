extends CanvasLayer

@export var player: Player
var _hidden_by_death := false
@onready var h_box_container: HBoxContainer = $MarginContainer/HBoxContainer

func _ready() -> void:
	if player and player.health:
		h_box_container.update_hearts(100,100)
		player.health.health_changed.connect(_on_health_changed)
		player.health.died.connect(_on_died)

func _on_health_changed(current: int, max_health: int):
	h_box_container.update_hearts(current, max_health)
	# revive() emits health_changed with full health
	if _hidden_by_death and current > 0:
		_hidden_by_death = false
		show()

func _on_died():
	_hidden_by_death = visible
	hide()
