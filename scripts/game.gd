extends Node2D

@onready var player: CharacterBody2D = $Player

var current_map: BaseMap

const STARTING_POSITION_SCENE := "res://lib/starting_position/starting_position.tscn"

# The first map is whichever one has the StartingPosition marker
func _ready() -> void:
	var start_map_path := find_map_with_player_start()
	if not start_map_path:
		push_warning("No StartingPosition found in any map")
		return

	load_map(start_map_path)
	var spawn := find_player_start()
	if spawn:
		player.global_position = spawn.global_position
		
		
	

func load_map(scene_path: String) -> void:
	var map_scene := load(scene_path) as PackedScene
	assert(map_scene, "Map scene must exist")
	var instance := map_scene.instantiate()
	var next_map := instance as BaseMap
	if not next_map:
		push_error("Map '%s' root node must use a BaseMap script" % scene_path)
		instance.free()
		return

	player.reparent(self, true)
	if current_map:
		remove_child(current_map)
		current_map.queue_free()

	add_child(next_map)
	current_map = next_map
	player.reparent(current_map, true)

func _process(_delta):
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func find_player_start() -> Marker2D:
	var markers := get_tree().get_nodes_in_group("player_start")

	if markers.is_empty():
		return null

	if markers.size() > 1:
		push_warning("Found %d StartingPositions. Using the first." % markers.size())

	return markers[0] as Marker2D


# Inspects registered map scenes (without instantiating) for a StartingPosition
func find_map_with_player_start() -> String:
	var found: Array[String] = []
	for scene_path: String in SceneManager.map_scenes.values():
		var packed := load(scene_path) as PackedScene
		if packed and _scene_has_player_start(packed.get_state()):
			found.append(scene_path)

	if found.size() > 1:
		push_warning("Multiple maps contain a StartingPosition: %s. Using the first." % [found])
	return found[0] if found.size() > 0 else ""


func _scene_has_player_start(state: SceneState) -> bool:
	for i in state.get_node_count():
		var instance := state.get_node_instance(i)
		if instance and instance.resource_path == STARTING_POSITION_SCENE:
			return true
	return false
