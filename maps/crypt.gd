extends BaseMap

@export var music: AudioStream

@onready var plate_group_ps: Node2D = $"Plates/PlateGroup-PS"

@onready var spike_group_1: Node2D = $Spikes/SpikeGroup1
@onready var spike_group_2: Node2D = $Spikes/SpikeGroup2
@onready var spike_group_3: Node2D = $Spikes/SpikeGroup3
@onready var spike_group_4: Node2D = $Spikes/SpikeGroup4
@onready var spike_group_5: Node2D = $Spikes/SpikeGroup5

func _ready() -> void:
	super()
	AudioManager.change_bgm(music, "crypt")

## called when any plates in PlateGroup1 are activated
func _on_pressure_plate_1_activated(_value: bool) -> void:
	check_spikes_1()
	
func check_spikes_1(): 
	if check_plates_all_down(plate_group_ps):
		drop_spikes_success("crypt_spikes1_down", spike_group_1)
	else:
		AudioManager.play_sfx("success.wav")
		GameState.crypt_spikes1_down = false
		spike_group_1.up()
		
func check_plates_all_down(group: Node2D):
	for plate in group.get_children():
		plate = plate as PressurePlate
		if not plate.on:
			return false
	
	return true


func _on_pressure_plate_2_activated(_value: bool) -> void:
	drop_spikes_success("crypt_spikes2_down", spike_group_2)

func _on_pressure_plate_bw_activated(_value: bool) -> void:
	drop_spikes_success("crypt_spikes3_down", spike_group_3)

func _on_pressure_plate_gs_activated(_value: bool) -> void:
	drop_spikes_success("crypt_spikes4_down", spike_group_4)

func _on_pressure_plate_bw2_activated(_value: bool) -> void:
	drop_spikes_success("crypt_spikes5_down", spike_group_5)


func drop_spikes_success(state_key: String, spike_group: Node2D):
	AudioManager.play_sfx("powerup.wav")
	GameState[state_key] = true
	spike_group.call("down")


# Teleporter stuff

## This function is called from crypt.dialogue files
## it's in context because of DialogueStateContext node which points here
func teleport(key: String):
	match key:
		"pn": transfer("tp-purple-north")
		"ps": transfer("tp-purple-south")
		"be": transfer("tp-blue-east")
		"bw": transfer("tp-blue-west")
		"gn": transfer("tp-green-north")
		"gs": transfer("tp-green-south")
		_: push_error("unknown teleport: " + key)

func transfer(marker_key: String):
	var player = get_tree().get_first_node_in_group("player") as Player	
	player.lock_movement()
	
	AudioManager.play_sfx("powerup.wav", -24.0, 0.6)
	await player.dissolve()
	
	await SceneManager.teleport_player(marker_key, player.global_position, false, false)
	
	AudioManager.play_sfx("powerup.wav", -24.0, 0.6)
	await player.undissolve()
	
	player.unlock_movement()

# Doors

@onready var door_south: Node2D = $Doors/DoorSouth
@onready var door_boss_north: SlideDoors = $Doors/DoorBossNorth
@onready var door_cube: SlideDoors = $Doors/DoorCube

var open_doors = {
	"south": true,
	"boss_north": false,
	"cube": false,
}

func _on_door_south_closer_body_entered(_body: Node2D) -> void:
	var door = door_south as SlideDoors
	if open_doors.south:
		open_doors.south = false
		door.close()
		await get_tree().create_timer(0.75).timeout
		CameraShake.shake(3)

func open_door(key: String):
	match key:
		"cube":
			open_doors["cube"] = true
			door_cube.open()
			AudioManager.play_sfx("powerup.wav")
		"boss_north":
			open_doors["boss_north"] = true
			door_boss_north.open()
		_:
			push_warning("no such door")


func _on_sliding_puzzle_puzzle_complete() -> void:
	open_door("cube")
