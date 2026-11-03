extends Node

const PATH = "user://gamesave.tres"

var data : Data 

func _init() -> void:
	new_game()
	
func new_game():
	data = Data.new()
	
func save_game():
	data.player_xp = Global.player_xp
	data.player_level = Global.player_level
	data.inventory = Global.inventory
	data.game_has_savegame = Global.game_has_savegame
	ResourceSaver.save(data, PATH)
	print("game saved")
	
func load_game():
	# FIXME: we should load the player at a certain position in the game
	if ResourceLoader.exists(PATH):
		data = ResourceLoader.load(PATH)
		Global.player_xp = data.player_xp
		Global.player_level = data.player_level
		Global.inventory = data.inventory
		Global.game_has_savegame = data.game_has_savegame
		print("loaded saved game")

func pre_load():
	if ResourceLoader.exists(PATH):
		data = ResourceLoader.load(PATH)
		Global.game_has_savegame = data.game_has_savegame
