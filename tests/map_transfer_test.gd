extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game_scene := load("res://scenes/game.tscn") as PackedScene
	var game = game_scene.instantiate()
	root.add_child(game)
	current_scene = game
	var player: CharacterBody2D = game.player
	var player_id := player.get_instance_id()
	player.player_health = 73

	await _settle()
	player.global_position = Vector2(-8, 152)
	await _settle()
	if not _check(game, player_id, "shore"):
		quit(1)
		return

	player.global_position = Vector2(408, 152)
	await _settle()
	if not _check(game, player_id, "world"):
		quit(1)
		return

	print("PASS: world-shore-world transfers stay stable and preserve the player")
	quit(0)


func _settle() -> void:
	for frame_index in range(12):
		await physics_frame


func _check(game: Node2D, player_id: int, map_name: String) -> bool:
	var players := get_nodes_in_group("player")
	if players.size() != 1 or players[0].get_instance_id() != player_id:
		push_error("Transfer must preserve the single player instance")
		return false
	if game.current_map.name != map_name:
		push_error("Expected stable arrival on %s, got %s" % [map_name, game.current_map.name])
		return false
	if game.player.player_health != 73:
		push_error("Transfer must preserve player health")
		return false
	return true
