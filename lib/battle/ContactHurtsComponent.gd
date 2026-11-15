## Touching this causes damage to the player
## Make sure to add a Collision2D node as a child
class_name ContactHurtsComponent
extends Area2D

@export var damage: int = 10
@export var damage_interval: float = 1.0

var active := false
var damage_timer: Timer

func _ready() -> void:
	body_entered.connect(on_body_entered)
	body_exited.connect(_on_body_exited)

	damage_timer = Timer.new()
	damage_timer.wait_time = damage_interval
	damage_timer.one_shot = false
	add_child(damage_timer)
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	
	active = true
	
	var player: Player = get_tree().get_first_node_in_group("player")
	if player:
		player.health.died.connect(func(): active = false)


func on_body_entered(body: Node2D) -> void:
	if not active or not body.is_in_group("player"):
		return
		
	do_damage(body)

	if damage_timer.is_stopped():
		damage_timer.start()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if not _has_player_inside():
			damage_timer.stop()

func _on_damage_timer_timeout() -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			do_damage(body)

func _has_player_inside() -> bool:
	if not active: return false
	
	for body in get_overlapping_bodies():
		if body.is_in_group("player"):
			return true
	
	return false


func do_damage(body: Node2D) -> void:
	if not active: return
	
	var health = body.get_node_or_null("HealthComponent")
	if health:
		print("damage! ", damage)
		health.take_damage(damage)
