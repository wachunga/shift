extends BaseMap

var loading = false
var load_camp = false

func _ready() -> void:
	super()
	FileExport.pre_load()
	if Global.game_has_savegame:
		$load_game.visible = true
		loading = true
	else:
		$load_game.visible = false
		loading = false

func _process(_delta: float) -> void:
	if not loading: return
	
	if Input.is_action_just_pressed("Yes"):
		FileExport.load_game()
		load_camp = true
		$load_game.visible = false
	elif Input.is_action_just_pressed("No"):
		FileExport.new_game()
		$load_game.visible = false
