extends CharacterBody2D

func _ready() -> void:
	pass

func _physics_process(_delta: float) -> void:
	move_and_slide()

@onready var enemy_sound = $AudioStreamPlayer2D
@onready var onscreen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

func _process(_delta):
	if onscreen_notifier.is_on_screen():
		if not enemy_sound.playing:
			enemy_sound.play()
	else:
		enemy_sound.stop()
