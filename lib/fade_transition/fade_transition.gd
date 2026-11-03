extends CanvasLayer

signal on_fade_out_complete
signal on_fade_in_complete
signal on_fade_transition_complete

func _ready() -> void:
	$AnimationPlayer.animation_finished.connect(on_animation_finished)

func on_animation_finished(animation_name):
	if animation_name == "fade_out":
		on_fade_out_complete.emit()
	if animation_name == "fade_in":
		on_fade_in_complete.emit()
	
	if $AnimationPlayer.get_queue().is_empty():
		on_fade_transition_complete.emit()


func fade_out_in():
	$AnimationPlayer.play("fade_out")
	$AnimationPlayer.queue("fade_in")

func fade_out():
	$AnimationPlayer.play("fade_out")
	
func fade_in():
	$AnimationPlayer.play("fade_in")
