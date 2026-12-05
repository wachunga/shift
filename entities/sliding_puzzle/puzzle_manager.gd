extends Node

const GRID_SIZE := 4
const CELL_SIZE := 16
const EMPTY := -1

# Puzzle rule:
# A push succeeds if there's an empty cell somewhere along the direction of the push,
# with only pieces between the attacked piece and the empty cell.

# messed up starting position (as designed in level)
var grid: Array[int] = [
	5,  4,  1,    2,
	6,  5,  4,    3,
	2,  6,  7,    5,
	2,  7, EMPTY, 5 
]

const SOLUTION: Array[int] = [
	EMPTY,  1,  2,  3,
	4,      5,  4,  5,
	5,      6,  7,  5,
	6,      2,  2,  7
]

signal puzzle_completed

@export var piece_scene: PackedScene
@onready var pieces_container: Node2D = $"../Pieces"

var pieces: Dictionary = {}
var is_moving := false
var is_solved := false

func _ready():
	populate_pieces()

func _process(_delta: float) -> void:
	update_highlight()

## show the piece the player would push
func update_highlight() -> void:
	var target: Node = null
	if not is_moving and not is_solved:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			target = player.get_target_actionable()
	for piece in pieces.values():
		piece.highlighted = piece == target
	
func populate_pieces():
	for i in range(grid.size()):
		var piece_id = grid[i]
		if piece_id == EMPTY:
			continue

		var piece = piece_scene.instantiate()

		var cell := Vector2i(
			i % GRID_SIZE,
			i / GRID_SIZE
		)

		piece.position_id = i
		piece.piece_id = piece_id
		piece.position = cell_to_world(cell)
		piece.puzzle_manager = self

		pieces_container.add_child(piece)

		pieces[i] = piece
		
func get_player_direction() -> Vector2i:
	var direction: Vector2i

	var player = get_tree().get_first_node_in_group("player")
	match player.get_facing_name():
		"up":
			direction = Vector2i.UP
		"down":
			direction = Vector2i.DOWN
		"left":
			direction = Vector2i.LEFT
		"right":
			direction = Vector2i.RIGHT
	
	return direction
	

func try_push(position_id: int) -> void:
	if is_moving: return
	if is_solved: return
	
	var direction := get_player_direction()
	var cell := Vector2i(
		position_id % GRID_SIZE,
		position_id / GRID_SIZE
	)
	
	# Find the empty cell in the push direction
	var empty_cell := cell + direction

	while is_inside_grid(empty_cell):
		var target_index := cell_to_index(empty_cell)

		if grid[target_index] == EMPTY:
			break

		empty_cell += direction
	
	# No empty cell found
	if not is_inside_grid(empty_cell):
		print('no empty cell found')
		AudioManager.play_sfx("hurt.wav")
		return
	
	# Move all pieces toward the empty cell
	var move_cell := empty_cell

	while move_cell != cell:
		var previous_cell := move_cell - direction

		var previous_index := cell_to_index(previous_cell)
		var move_index := cell_to_index(move_cell)

		grid[move_index] = grid[previous_index]
		grid[previous_index] = EMPTY

		# update dictionary accordingly
		var piece = pieces[previous_index]
		pieces[move_index] = piece
		pieces.erase(previous_index)
		piece.position_id = move_index

		move_cell = previous_cell
	
	AudioManager.play_sfx("success.wav")
	
	# Animate all pieces to their new positions
	is_moving = true
	await animate_all_pieces()
	is_moving = false

	if check_solution():
		puzzle_solved()


func is_inside_grid(cell: Vector2i) -> bool:
	return (
		cell.x >= 0 and cell.x < GRID_SIZE
		and cell.y >= 0 and cell.y < GRID_SIZE
	)

func cell_to_index(cell: Vector2i) -> int:
	return cell.y * GRID_SIZE + cell.x


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(
		cell.x * CELL_SIZE,
		cell.y * CELL_SIZE
	)

func animate_all_pieces():
	#puzzle_solved()
	var tween := create_tween()

	for i in pieces:
		var piece = pieces[i]
		var cell := Vector2i(
			i % GRID_SIZE,
			i / GRID_SIZE
		)
		var target_position = cell_to_world(cell)

		tween.parallel().tween_property(
			piece,
			"position",
			target_position,
			0.15
		).set_ease(Tween.EASE_OUT)

	await tween.finished

func check_solution() -> bool:
	return grid == SOLUTION

func puzzle_solved():
	print("Puzzle solved!")
	is_solved = true
	
	# fill it up according to path
	for i in [4,8,12,13,14,15,11,7,3,2,1,5,9,10,6]:
		var piece = pieces[i]
		piece.glow()
		AudioManager.play_sfx("fail.wav")
		await get_tree().create_timer(0.5).timeout
	
	CameraShake.shake(2.5)
	puzzle_completed.emit()

func print_grid():
	for y in range(GRID_SIZE):
		var row = grid.slice(y * GRID_SIZE, (y + 1) * GRID_SIZE)
		print(row)
