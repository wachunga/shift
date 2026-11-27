extends Node

var camera: Camera2D
var original_position: Vector2
var shake_tween: Tween
var stop_requested := false

func register_camera(cam: Camera2D):
	camera = cam
	original_position = camera.position

#					Intensity	Duration
# Gentle feedback	1.5			0.2
# Heavy impact		5.0			0.5
# Explosion			9.0			0.6
func shake(intensity: float = 2.0, duration: float = 0.35):
	if camera == null:
		return

	if shake_tween and shake_tween.is_running():
		shake_tween.kill()

	camera.position = original_position

	shake_tween = create_tween()

	var shake_count = 8
	var shake_time = duration / shake_count

	for i in range(shake_count):
		var offset = Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)

		shake_tween.tween_property(
			camera,
			"position",
			original_position + offset,
			shake_time
		)

	shake_tween.tween_property(
		camera,
		"position",
		original_position,
		shake_time
	)

func shake_forever(intensity, duration):
	while true:
		if stop_requested:
			stop_requested = false
			if shake_tween and shake_tween.is_running():
				shake_tween.kill()
			break
		shake(intensity, duration)
		await get_tree().create_timer(duration).timeout

func stop_shake():
	stop_requested = true
	if shake_tween and shake_tween.is_running():
		shake_tween.kill()
