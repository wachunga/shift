extends BaseMap

@onready var storm: Node2D = $Storm

const INTRO_DIALOGUE = preload("res://dialogue/intro.dialogue")
const SIMPLE_BALLOON_PATH = "res://dialogue/ui/balloon-transparent.tscn"

signal dialogue_done

var player: Player

func _ready() -> void:
	super()
	
	# CameraShake.shake()
	player = get_tree().get_first_node_in_group("player")
	
	storm.start_sandstorm()
	# TODO: get the player walking right
	
	FadeTransition.fade_in(2)
	
	await wait(1)
	play_dialogue()
	await dialogue_done
	
	end_intro()
	
func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout
	
func play_dialogue() -> void:
	# TODO: should we autoadvance the dialogue?
	var balloon = DialogueManager.show_dialogue_balloon_scene(
		SIMPLE_BALLOON_PATH,
		INTRO_DIALOGUE, "start")

	await balloon.tree_exited
	
	dialogue_done.emit()
	
@onready var transfer: RPGMapTransfer = $RPGMapTransfer

func end_intro() -> void:
	print("fading out")

	FadeTransition.fade_out(5)
	await FadeTransition.on_fade_transition_complete
	transfer._on_body_entered(player)
	
