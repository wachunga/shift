## Handles transferring the player between maps.
@tool
class_name RPGMapTransfer
extends Area2D

const MapArrival = preload("res://lib/map_transfer/map_arrival.gd")

## The map the player should be transferred to.
@export var destination: SceneManager.MAPS:
	set(value):
		destination = value
		notify_property_list_changed()
		if is_inside_tree():
			update_configuration_warnings()

## The Arrival Id of an RPGMapArrival on the destination map.
@export var marker: String:
	set(value):
		marker = value
		if is_inside_tree():
			update_configuration_warnings()

## Should the player arrive at the same X coord as they left?
@export var preserve_x := false

## Should the player arrive at the same Y coord as they left?
@export var preserve_y := false

@export var sound: String = ""

func _validate_property(property: Dictionary) -> void:
	if property.name == "marker":
		var arrival_ids := _get_arrival_ids()
		if not marker.is_empty() and not arrival_ids.has(marker):
			arrival_ids.append(marker)
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = "," + ",".join(arrival_ids)

func _get_arrival_ids() -> PackedStringArray:
	var scene_path: String = SceneManager.map_scenes.get(destination, "")
	if scene_path.is_empty():
		return PackedStringArray()
	var scene := load(scene_path) as PackedScene
	if not scene:
		return PackedStringArray()
	var arrival_ids := PackedStringArray()
	_collect_arrival_ids(scene.get_state(), arrival_ids)
	arrival_ids.sort()
	return arrival_ids

func _collect_arrival_ids(state: SceneState, arrival_ids: PackedStringArray, root_id: Variant = null) -> void:
	for node_index in range(state.get_node_count()):
		var arrival_id: Variant = root_id if node_index == 0 else null
		var node_script: Script = null
		for property_index in range(state.get_node_property_count(node_index)):
			var property_name := state.get_node_property_name(node_index, property_index)
			var value: Variant = state.get_node_property_value(node_index, property_index)
			if property_name == "arrival_id" and arrival_id == null:
				arrival_id = value
			elif property_name == "script":
				node_script = value as Script
		var instance := state.get_node_instance(node_index)
		if instance:
			_collect_arrival_ids(instance.get_state(), arrival_ids, arrival_id)
		elif node_script == MapArrival and arrival_id is String:
			if not arrival_id.is_empty() and not arrival_ids.has(arrival_id):
				arrival_ids.append(arrival_id)

func _get_configuration_warnings() -> PackedStringArray:
	if marker.is_empty():
		return PackedStringArray(["Select a destination arrival point in Marker."])
	if not _get_arrival_ids().has(marker):
		return PackedStringArray(["Arrival Id '%s' does not exist on the destination map." % marker])
	return PackedStringArray()

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	var has_collision := false
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.z_as_relative = false
			child.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
			has_collision = true
	if not has_collision:
		var collision := CollisionShape2D.new()
		collision.name = "shape"
		collision.z_as_relative = false
		collision.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
		collision.debug_color = Color("#f0009d6b")
		var rectangle := RectangleShape2D.new()
		rectangle.resource_local_to_scene = true
		rectangle.size = Vector2(32, 32)
		collision.shape = rectangle
		add_child(collision)
		if Engine.is_editor_hint():
			collision.owner = get_tree().edited_scene_root
	# Check if we are running inside the Godot Editor
	if Engine.is_editor_hint():
		var parent = get_parent()
		if parent and not scene_file_path.is_empty():
			# Force the editor to treat this instance's children as editable
			# which allows the dimensions to be resized easily
			parent.set_editable_instance(self, true)

func _on_body_entered(body: Node2D) -> void:
	if not Engine.is_editor_hint() and body.is_in_group("player"):
		_transfer_player.call_deferred(body)

func _transfer_player(player: Player) -> void:
	if not is_inside_tree():
		return

	var player_position := player.global_position
	_freeze_player(player)
	
	if sound != "":
		AudioManager.play_sfx(sound)
		
	if SceneManager.current_map_id == destination:
		SceneManager.teleport_player(marker, player_position, preserve_x, preserve_y)
	else:
		SceneManager.change_map(
			destination,
			marker,
			player_position,
			preserve_x,
			preserve_y,
		)

## Stops the player during the fade so they don't keep walking
func _freeze_player(player: Player) -> void:
	player.halt()
	if player.locked:
		return # someone else (eg a cutscene) owns the lock
	player.lock_movement()
	FadeTransition.on_fade_in_complete.connect(player.unlock_movement, CONNECT_ONE_SHOT)
