extends Area2D

@export var damage: int = 10

var active := false
var hit_targets: Array[Node] = []

## Enemies/objects need to:
## 1. be in the damageable group
## 2. implement take_damage(amount)
## 3. have collision layer "damageable"

func _ready() -> void:
	monitoring = false
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func begin_attack() -> void:
	hit_targets.clear()
	active = true
	monitoring = true

func end_attack() -> void:
	active = false
	monitoring = false


func _on_body_entered(body: Node2D) -> void:
	try_damage_target(body)

func _on_area_entered(area: Area2D) -> void:
	try_damage_target(area)

func try_damage_target(node: Node) -> void:
	if not active:
		return

	# Find the damageable object, even if we hit
	# one of its child hurtboxes.
	var target: Node = node

	while target != null:
		if target.is_in_group("damageable"):
			break
		target = target.get_parent()

	if target == null:
		return

	# Don't damage the same target twice in one swing.
	if hit_targets.has(target):
		return

	# Require a common damage-taking method.
	if not target.has_method("take_damage"):
		return

	hit_targets.append(target)
	target.take_damage(damage, owner.global_position)
