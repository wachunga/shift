extends Node

signal map_changed(map: Node2D)

# NOTE: add new maps to the MAPS enum and map_scenes dictionary.
# Scenes save exported MAPS values as integers, so never change an existing value
enum MAPS {
	test = 0,
	intro = 1,
	desert = 2,
	crypt = 3,
	gameover = 4,
}

const map_scenes = {
	MAPS.test: "res://maps/test.tscn",
	MAPS.intro: "res://maps/intro.tscn",
	MAPS.desert: "res://maps/desert.tscn",
	MAPS.crypt: "res://maps/crypt.tscn",
	MAPS.gameover: "res://maps/gameover.tscn",
}

var pending_player_position := Vector2.ZERO
var pending_arrival_marker := ""
var pending_preserve_x := false
var pending_preserve_y := false

var current_map_id: MAPS
var current_map: BaseMap

## Where the player entered the current map; used to respawn after death
var respawn_position := Vector2.ZERO
var pending_respawn := false

func change_map(
	map: MAPS,
	arrival_marker: String,
	player_position: Vector2,
	preserve_x: bool,
	preserve_y: bool,
) -> void:
	pending_player_position = player_position
	pending_arrival_marker = arrival_marker
	pending_preserve_x = preserve_x
	pending_preserve_y = preserve_y

	var scene_to_load: String = map_scenes.get(map)
	assert(scene_to_load != null, "Map must exist")

	var map_host = get_tree().get_first_node_in_group("map_host")
	assert(map_host, "Map host must exist")
	
	FadeTransition.fade_out_in()
	await FadeTransition.on_fade_out_complete
	
	map_host.load_map(scene_to_load)
	
func teleport_player(
	arrival_marker: String,
	player_position: Vector2,
	preserve_x: bool,
	preserve_y: bool,
) -> void:
	assert(current_map, "A map must be loaded before teleporting")

	FadeTransition.fade_out_in()
	await FadeTransition.on_fade_out_complete

	position_player(current_map, arrival_marker, player_position, preserve_x, preserve_y)

## Reloads a fresh copy of the current map and respawns the player where they entered it
func restart_current_map(fade_seconds: float = 0.5) -> void:
	assert(current_map, "A map must be loaded before restarting")

	var map_host = get_tree().get_first_node_in_group("map_host")
	assert(map_host, "Map host must exist")

	FadeTransition.fade_out(fade_seconds)
	await FadeTransition.on_fade_out_complete

	pending_respawn = true
	map_host.load_map(map_scenes[current_map_id])

	FadeTransition.fade_in()
	await FadeTransition.on_fade_in_complete

# maps call this when they're ready
# this announces the transition to other things like player
func map_loaded(map: BaseMap) -> void:
	var map_id: Variant = map_scenes.find_key(map.scene_file_path)
	assert(map_id != null, "Map '%s' must be registered in map_scenes" % map.scene_file_path)
	current_map_id = map_id
	current_map = map

	var player = get_tree().get_first_node_in_group("player")

	if pending_respawn:
		if player:
			player.global_position = respawn_position
			player.revive()
	elif pending_arrival_marker:
		position_player(
			map,
			pending_arrival_marker,
			pending_player_position,
			pending_preserve_x,
			pending_preserve_y,
		)
		if player:
			respawn_position = player.global_position
	else:
		var start := find_starting_position(map)
		if start:
			respawn_position = start.global_position
			if player:
				player.global_position = respawn_position

	pending_respawn = false
	pending_player_position = Vector2.ZERO
	pending_arrival_marker = ""
	pending_preserve_x = false
	pending_preserve_y = false

	map_changed.emit(map)


func position_player(map: BaseMap, marker: String, old_position: Vector2, preserve_x: bool, preserve_y: bool) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var arrival_position := map.get_arrival_marker_position(marker)
		var destX = old_position.x if preserve_x else arrival_position.x
		var destY = old_position.y if preserve_y else arrival_position.y
		player.global_position = Vector2(destX, destY)
	else:
		push_error("Persistent player not found")


func find_starting_position(map: BaseMap) -> StartingPosition:
	for node in map.find_children("*", "Marker2D", true, false):
		if node is StartingPosition:
			return node
	return null
