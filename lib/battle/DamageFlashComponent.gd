class_name DamageFlashComponent extends Node

@export var sprite: AnimatedSprite2D
@export var flash_duration: float = 0.1
@export var flash_color: Color = Color.WHITE
@export var health_component: HealthComponent

var flash_tween: Tween
var shader_material: ShaderMaterial
var previous_material: Material

const DAMAGE_FLASH_SHADER = preload("res://lib/battle/DamageFlash.gdshader")
const SHADER_PARAMETER_NAME := "flash_amount"
const COLOR_PARAMETER_NAME := "flash_color"

func _ready() -> void:
	shader_material = ShaderMaterial.new()
	shader_material.shader = DAMAGE_FLASH_SHADER
	shader_material.set_shader_parameter(SHADER_PARAMETER_NAME, 0.0)
	if health_component:
		health_component.hurt.connect(_on_hurt)

func flash() -> void:
	# stop anything running
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()

	# the sprite can only have one material, so only apply ours while flashing
	if sprite.material != shader_material:
		previous_material = sprite.material
		sprite.material = shader_material
	
	# instantly switch to the flash colour
	shader_material.set_shader_parameter(COLOR_PARAMETER_NAME, flash_color)
	shader_material.set_shader_parameter(SHADER_PARAMETER_NAME, 1.0)
	
	# gradually fade
	flash_tween = create_tween()
	flash_tween.tween_property(shader_material, "shader_parameter/" + SHADER_PARAMETER_NAME, 0.0, flash_duration)
	flash_tween.finished.connect(_restore_material)

func _restore_material() -> void:
	if sprite.material == shader_material:
		sprite.material = previous_material
	previous_material = null

func _on_hurt(_amount: int):
	flash()
