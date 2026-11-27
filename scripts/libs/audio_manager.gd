extends Node

var available_players: Array[AudioStreamPlayer] = []
const POOL_SIZE = 8

func _ready():
	for i in range(POOL_SIZE):
		var player = AudioStreamPlayer.new()
		add_child(player)
		available_players.append(player)

## Play a sound file from the audio folder
## For volume:
## 0 mean original volume
## 6.0 is louder
## -3.0 is quieter (71%)
func play_sfx(path: String, volume_db: float = -24.0, pitch: float = 1.0):
	var actual_path = path
	if not path.begins_with("res://"):
		actual_path = "res://audio/" + path
	
	var sound = load(actual_path) as AudioStream
	if sound:
		play_sfx_stream(sound, volume_db, pitch)
	else:
		push_warning("No sound found: " + path)

func play_sfx_stream(sound: AudioStream, volume_db: float = 0.0, pitch: float = 1.0):
	for player in available_players:
		if not player.playing:
			player.stream = sound
			player.volume_db = volume_db
			player.pitch_scale = pitch
			player.play()
			return

	print("No available audio players!")
