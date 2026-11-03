extends Node

enum ItemType { Shrooms }

var inventory: Dictionary[ItemType, int] = {
	ItemType.Shrooms: 0,
}

var player_level := 1
var player_xp := 0

var player_alive := true

var game_first_loading := true

# game start coordinates
var player_start_posx := 184
var player_start_posy := 176

var player_current_attack = false
var enemy_current_attack = false

var enemy_well_placed = false
var shroom_well_placed = false

# save game stuff
var game_has_savegame := false
var save_loading := false
var player_load_posx := 190
var player_load_posy := 130


var dialogue_in_progress = false
