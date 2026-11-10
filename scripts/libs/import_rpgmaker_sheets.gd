
@tool
extends EditorScript

const SOURCE_DIR := "res://art/characters/import-mz"
const OUTPUT_DIR := "res://spriteframes"

const WALK_FPS := 6.0

const DIRECTIONS := [
	"down",
	"left",
	"right",
	"up"
]

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)

	for filename in DirAccess.get_files_at(SOURCE_DIR):
		if filename.get_extension().to_lower() != "png":
			continue

		var source_path := SOURCE_DIR.path_join(filename)
		var character_name := filename.get_basename()

		# RPG Maker uses $ for single-character sheets.
		character_name = character_name.trim_prefix("$")

		var output_path := OUTPUT_DIR.path_join(
			character_name + "_frames.tres"
		)

		# Don't accidentally overwrite customized resources.
		if ResourceLoader.exists(output_path):
			print("Skipping existing: ", output_path)
			continue

		import_character(source_path, output_path)


func import_character(
	source_path: String,
	output_path: String
) -> void:
	var texture := load(source_path) as Texture2D

	if texture == null:
		push_error("Cannot load: " + source_path)
		return

	var image_size := texture.get_size()

	if int(image_size.x) % 3 != 0 or int(image_size.y) % 4 != 0:
		push_error("Invalid 3x4 sheet: " + source_path)
		return

	var frame_size := Vector2i(
		int(image_size.x) / 3,
		int(image_size.y) / 4
	)

	var frames := SpriteFrames.new()
	frames.remove_animation("default")

	for row in range(4):
		var direction: String = DIRECTIONS[row]

		# Idle: middle column
		var idle_name := "idle_" + direction
		frames.add_animation(idle_name)
		frames.set_animation_loop(idle_name, false)

		frames.add_frame(
			idle_name,
			make_frame(texture, frame_size, 1, row)
		)

		# Walk: RPG Maker MZ sequence, starting neutral.
		var walk_name := "walk_" + direction
		frames.add_animation(walk_name)
		frames.set_animation_speed(walk_name, WALK_FPS)
		frames.set_animation_loop(walk_name, true)

		for col in [1, 0, 1, 2]:
			frames.add_frame(
				walk_name,
				make_frame(texture, frame_size, col, row)
			)

	var result := ResourceSaver.save(frames, output_path)

	if result == OK:
		print("Created: ", output_path)
	else:
		push_error("Could not save: " + output_path)


func make_frame(
	texture: Texture2D,
	frame_size: Vector2i,
	column: int,
	row: int
) -> AtlasTexture:
	var frame := AtlasTexture.new()

	frame.atlas = texture
	frame.region = Rect2(
		Vector2(column, row) * Vector2(frame_size),
		Vector2(frame_size)
	)

	return frame
