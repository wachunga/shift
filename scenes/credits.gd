extends Control

@export var credits_music: AudioStream
@export var scroll_speed: float = 20.0 # pixels per second

@onready var credits: RichTextLabel = $credits

var done = false
var scrolling = false
var scroll_y: float 

func _ready() -> void:
	AudioManager.play_bgm(credits_music, "credits", 1.0)
	
	# wait a frame so fit_content has computed the label's height
	await get_tree().process_frame
	scroll_y = size.y
	credits.position.y = scroll_y
	
	await get_tree().create_timer(0.5).timeout
	scrolling = true

func _process(delta):
	if done or not scrolling: return
	
	scroll_y -= scroll_speed * delta
	credits.position.y = round(scroll_y)
	
	if scroll_y <= -credits.size.y:
		done = true
		back_to_title()

func back_to_title():
	await get_tree().create_timer(2).timeout
	FadeTransition.fade_out()
	await FadeTransition.on_fade_out_complete
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file("res://scenes/title.tscn")
	FadeTransition.fade_in()
