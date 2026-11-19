## Identifies where damage can be received
## Make sure to add a Collision2D node as a child
class_name HurtBoxComponent extends Area2D

@export var health: HealthComponent

var active := true

#signal damaged(amount: int)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if not active:
		return	
	if not area is HitBoxComponent:
		return
		
	#damaged.emit(area.damage)
	
	if health:
		health.take_damage(area.damage)
	
