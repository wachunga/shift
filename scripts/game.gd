extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var current_map: BaseMap = $world


func _ready() -> void:
	player.global_position = Vector2(Global.player_start_posx, Global.player_start_posy)
	Global.game_first_loading = false
	player.reparent(current_map, true)

func load_map(scene_path: String) -> void:
	player.reparent(self, true)
	remove_child(current_map)
	current_map.queue_free()

	var map_scene := load(scene_path) as PackedScene
	assert(map_scene, "Map scene must exist")
	var next_map := map_scene.instantiate() as BaseMap
	add_child(next_map)
	current_map = next_map
	player.reparent(current_map, true)

func _process(_delta):
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
