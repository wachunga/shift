extends CharacterBody2D

var player_camp := false
var game_saved = false

func _ready() -> void:
	$AnimatedSprite2D.play("default")
	$save_game.visible = false
	$saved.visible = false
	
func _physics_process(_delta: float) -> void:
	save_game()
	#print(Global.game_has_savegame)
	
func save_game():
	if not player_camp: return
	if game_saved: return
	
	$save_game.visible = true
	if Input.is_action_just_pressed("Yes"):
		Global.game_has_savegame = true
		FileExport.save_game()
		$save_game.visible = false
		$saved.visible = true
		game_saved = true


func _on_nearby_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player_camp = true


func _on_nearby_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_camp = false
		$save_game.visible = false
