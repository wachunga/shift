extends CharacterBody2D

var collected = false

@export var max_health: int = 1

var health: int

func _ready() -> void:
	health = max_health
	add_to_group("damageable")

func take_damage(amount: int, _attacker) -> void:
	if collected: return
	
	health -= amount
	print(name, " took ", amount, " damage. Health: ", health)

	if health <= 0:
		die()
		
func die() -> void:
	collected = true
	$AnimatedSprite2D.play("smash")
	$collect_timer.start()

# SIGNALS

func _on_collect_timer_timeout() -> void:
	Global.inventory[Global.ItemType.Shrooms] += 3
	print("gained shrooms", Global.inventory[Global.ItemType.Shrooms])
	self.queue_free()
