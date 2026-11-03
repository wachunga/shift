class_name BaseMap
extends Node2D

const ArrivalPoint = preload("res://lib/map_transfer/map_arrival.gd")

# TileMapLayer named "base" is used to determine camera limits
@onready var tile_map: TileMapLayer = $base

func _ready() -> void:
	SceneManager.map_loaded(self)

func get_arrival_marker_position(marker_name: String) -> Vector2:
	if marker_name:
		for node in find_children("*", "Marker2D", true, false):
			if node is ArrivalPoint and node.arrival_id == marker_name:
				return node.global_position
		assert(
			false,
			"Arrival marker '%s' not found on map '%s'" % [marker_name, name]
		)

	return Vector2.ZERO

func get_camera_bounds() -> Rect2:
	var used_rect := tile_map.get_used_rect()
	var tile_size := tile_map.tile_set.tile_size

	var top_left := tile_map.to_global(
		tile_map.map_to_local(used_rect.position)
	)

	var bottom_right := tile_map.to_global(
		tile_map.map_to_local(used_rect.end - Vector2i.ONE)
	) + Vector2(tile_size)

	return Rect2(
		top_left - Vector2(tile_size) / 2.0,
		bottom_right - top_left
	)
