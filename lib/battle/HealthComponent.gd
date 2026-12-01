class_name HealthComponent extends Node

signal health_changed(current_health: int, max_health: int)
signal hurt(amount: int)
signal died

@export var max_health: int = 100

var health: int

var is_alive: bool:
	get:
		return health > 0

func _ready() -> void:
	health = max_health

func take_damage(amount: int) -> void:
	if not is_alive or amount <= 0:
		return

	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)
	AudioManager.play_sfx("hurt.wav")
	hurt.emit(amount)

	if not is_alive:
		AudioManager.play_sfx("die2.wav", 0)
		died.emit()

func revive() -> void:
	health = max_health
	health_changed.emit(health, max_health)

func heal(amount: int) -> void:
	if not is_alive or amount <= 0:
		return

	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)
