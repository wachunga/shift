extends BaseMap

@onready var storm: Node2D = $Storm

const INTRO_DIALOGUE = preload("res://dialogue/intro.dialogue")
const SIMPLE_BALLOON_PATH = "res://dialogue/ui/balloon-transparent.tscn"
@onready var walk_destination: Marker2D = $WalkDestination

signal dialogue_done

var player: Player

func _ready() -> void:
	super()
	
	player = get_tree().get_first_node_in_group("player")
	player.turn_right()
	player.lock_movement()
	get_tree().call_group("hud", "hide")
	await wait(0.1)
	player.move_to(walk_destination.global_position, 20)
	
	storm.start_sandstorm()
	
	CameraShake.shake_forever(1.5, 2.0)
	FadeTransition.fade_in(2)
	
	await wait(1)
	play_dialogue()
	await dialogue_done
	player.cutscene_down()
	
	end_intro()
	
func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout
	
func play_dialogue() -> void:
	var balloon = DialogueManager.show_dialogue_balloon_scene(
		SIMPLE_BALLOON_PATH,
		INTRO_DIALOGUE, "start")

	await balloon.tree_exited
	
	dialogue_done.emit()

@onready var transfer: RPGMapTransfer = $RPGMapTransfer

func end_intro() -> void:
	print("fading out")

	FadeTransition.fade_out(4)
	await FadeTransition.on_fade_transition_complete
	player.stop_moving()
	CameraShake.stop_shake()
	transfer._on_body_entered(player)
	get_tree().call_group("hud", "show")
	player.unlock_movement()
	
