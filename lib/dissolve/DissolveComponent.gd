class_name DissolveComponent extends Node

@export var sprite: AnimatedSprite2D
@export var flash_duration: float = 0.1

#var flash_tween: Tween
var shader_material: ShaderMaterial

const DISSOLVE_SHADER = preload("res://lib/dissolve/Dissolve.gdshader")
const SHADER_PARAMETER_NAME := "progress"

func _ready() -> void:
	pass
	#shader_material = ShaderMaterial.new()
	#shader_material.shader = DISSOLVE_SHADER
	#sprite.material = shader_material

# FIXME NOT WORKING!
func run() -> void:
	# stop anything running
	#if flash_tween and flash_tween.is_running():
		#flash_tween.kill()
	
	var material = sprite.material
	
   # Disappear
	var tween = create_tween()
	tween.tween_property(
		material,
		"shader_parameter/progress",
		1.0,
		1.25
	)

	await tween.finished
	
	## instantly turn white
	#shader_material.set_shader_parameter(SHADER_PARAMETER_NAME, 1.0)
	#
	## gradually fade
	#flash_tween = create_tween()
	#flash_tween.tween_property(shader_material, "shader_parameter/" + SHADER_PARAMETER_NAME, 0.0, flash_duration)
