class_name DissolveComponent extends Node

@export var sprite: AnimatedSprite2D
@export var flash_duration: float = 0.1

#var flash_tween: Tween
var shader_material: ShaderMaterial
var previous_material: Material

const DISSOLVE_SHADER = preload("res://lib/dissolve/Dissolve.gdshader")
const SHADER_PARAMETER_NAME := "progress"

func _ready() -> void:
	shader_material = ShaderMaterial.new()
	shader_material.shader = DISSOLVE_SHADER
	
	# uniforms aren't tweenable until explicitly set
	shader_material.set_shader_parameter(SHADER_PARAMETER_NAME, 0.0)

func run() -> void:
	# stop anything running
	#if flash_tween and flash_tween.is_running():
		#flash_tween.kill()

	# the sprite can only have one material, so only apply ours while dissolved
	if sprite.material != shader_material:
		previous_material = sprite.material
		sprite.material = shader_material
	
	var disappear = create_tween()
	disappear.tween_property(
		shader_material,
		"shader_parameter/" + SHADER_PARAMETER_NAME,
		1.0,
		1.25
	)

	await disappear.finished
	#await get_tree().create_timer(2).timeout

	

func undo() -> void:
	print('now reappearing')
	
	var appear = create_tween()
	appear.tween_property(
		shader_material,
		"shader_parameter/" + SHADER_PARAMETER_NAME,
		0.0,
		1.0
	)
	
	await appear.finished

	# progress 0 isn't a no-op in this shader, so put the original material back
	if sprite.material == shader_material:
		sprite.material = previous_material
	previous_material = null
