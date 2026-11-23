@tool
class_name StartingPosition extends Marker2D

@onready var editor_preview_sprite: Sprite2D = $EditorPreviewSprite

func _enter_tree() -> void:
	add_to_group("player_start")

func _ready():
	editor_preview_sprite.visible = Engine.is_editor_hint()
