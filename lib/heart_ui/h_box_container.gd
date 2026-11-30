extends HBoxContainer

@export var heart_scene: PackedScene
const health_per_heart := 10

func update_hearts(health: int, max_health: int) -> void:
	var heart_count = ceili(float(max_health) / health_per_heart)
	
	# Create hearts as necessary
	while get_child_count() < heart_count:
		add_child(heart_scene.instantiate())

	for i in range(heart_count):
		var heart = get_child(i)
		
		var current_heart_health = health - (i * health_per_heart)
		if current_heart_health >= health_per_heart:
			heart.texture = preload("res://art/ui/Heart-Full.png")
		elif current_heart_health >= health_per_heart / 2.0:
			heart.texture = preload("res://art/ui/Heart-Half.png")
		else:
			heart.texture = preload("res://art/ui/Heart-Empty.png")
