extends CanvasLayer

signal on_fade_out_complete
signal on_fade_in_complete
signal on_fade_transition_complete

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var color_rect: ColorRect = $ColorRect

func _ready() -> void:
	anim.animation_finished.connect(on_animation_finished)

func on_animation_finished(animation_name):
	if animation_name == "fade_out":
		on_fade_out_complete.emit()
	if animation_name == "fade_in":
		on_fade_in_complete.emit()
	
	if anim.get_queue().is_empty():
		on_fade_transition_complete.emit()

func fade_out_in(seconds: float = 0.5):
	reset_speed()
	
	if seconds:
		var original_duration = anim.get_animation("fade_out").length
		anim.speed_scale = original_duration / seconds
	
	if is_faded_out():
		# Already black: skip straight to fading in instead of restarting from transparent
		anim.play("fade_in")
		on_fade_out_complete.emit.call_deferred()
		return

	anim.play("fade_out")
	anim.queue("fade_in")

func fade_out(seconds: float = 0.5):
	reset_speed()
	
	if seconds:
		var original_duration = anim.get_animation("fade_out").length
		anim.speed_scale = original_duration / seconds

	if is_faded_out():
		# Deferred so callers can await the signals after calling this
		on_fade_out_complete.emit.call_deferred()
		on_fade_transition_complete.emit.call_deferred()
		return

	anim.play("fade_out")

func is_faded_out() -> bool:
	return not anim.is_playing() and color_rect.color.a >= 1.0
	
func fade_in(seconds: float = 0.5):
	reset_speed()

	if seconds:
		var original_duration = anim.get_animation("fade_in").length
		anim.speed_scale = original_duration / seconds
		
	anim.play("fade_in")
	
func reset_speed():
	anim.speed_scale = 1
