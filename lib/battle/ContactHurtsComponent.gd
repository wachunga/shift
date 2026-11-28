## A hitbox that keeps dealing damage on an interval while a hurtbox stays inside it
## The first hit is applied by HurtBoxComponent on contact; this only handles repeats
## Make sure to add a Collision2D node as a child
class_name ContactHurtsComponent
extends HitBoxComponent

@export var damage_interval: float = 1.0

var damage_timer: Timer

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

	damage_timer = Timer.new()
	damage_timer.wait_time = damage_interval
	add_child(damage_timer)
	damage_timer.timeout.connect(_on_damage_timer_timeout)

func _on_area_entered(area: Area2D) -> void:
	if area is HurtBoxComponent and not area.is_own_hitbox(self) and damage_timer.is_stopped():
		damage_timer.start()

func _on_area_exited(_area: Area2D) -> void:
	if _get_overlapping_hurtboxes().is_empty():
		damage_timer.stop()

func _on_damage_timer_timeout() -> void:
	for hurtbox in _get_overlapping_hurtboxes():
		hurtbox.receive_hit(damage)

func _get_overlapping_hurtboxes() -> Array[HurtBoxComponent]:
	var hurtboxes: Array[HurtBoxComponent] = []
	for area in get_overlapping_areas():
		if area is HurtBoxComponent and not area.is_own_hitbox(self):
			hurtboxes.append(area)
	return hurtboxes
	
func disable():
	_set_shapes_disabled(true)

func _set_shapes_disabled(value: bool) -> void:
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred("disabled", value)

	
	
