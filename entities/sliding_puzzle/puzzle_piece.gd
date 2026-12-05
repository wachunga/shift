@tool
extends StaticBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var blue_texture = preload("res://art/objects/puzzle-pieces-blue.png")

var puzzle_manager: Node

## determines which sprite to show, 1-7 (not unique)
@export var piece_id: int = 1:
	set(value):
		piece_id = value
		apply_appearance()

## where the piece is in the grid, 0-15 (unique)
var position_id: int

const HIGHLIGHT_COLOR := Color(1.2, 1.2, 1.2)

## brightened to show this is the piece the player would push
var highlighted := false:
	set(value):
		if highlighted == value:
			return
		highlighted = value
		modulate = HIGHLIGHT_COLOR if value else Color.WHITE

@export var columns := 4
@export var rows := 4

func _ready():
	sprite.hframes = columns
	sprite.vframes = rows
	apply_appearance()

func apply_appearance():
	if not is_node_ready():
		return
	
	sprite.frame = piece_id

func action():
	if puzzle_manager:
		puzzle_manager.try_push(position_id)

# light up blue
func glow() -> void:
	sprite.texture = blue_texture
