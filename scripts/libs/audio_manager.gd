extends Node

var available_players: Array[AudioStreamPlayer] = []
const POOL_SIZE = 8

const BGM_VOLUME_MODIFIER = -10.0

# only play 1 bgm at a time
var current_bgm: String = ""
var bgm_player: AudioStreamPlayer

func _ready():
	for i in range(POOL_SIZE):
		var player = AudioStreamPlayer.new()
		add_child(player)
		available_players.append(player)
		
	bgm_player = AudioStreamPlayer.new()
	bgm_player.bus = "Music"
	add_child(bgm_player)

## Play a sound file from the audio folder
## For volume:
## 0 mean original volume
## 6.0 is louder
## -3.0 is quieter (71%)
func play_sfx(path: String, volume_db: float = -10.0, pitch: float = 1.0):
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

## start new bgm from silence
func play_bgm(stream: AudioStream, track_name: String, fade_duration: float = 2.0):
	if current_bgm == track_name:
		return

	current_bgm = track_name
	
	bgm_player.stream = stream
	# start out very quiet
	bgm_player.volume_db = -80.0
	bgm_player.play()
	
	var fade_in = create_tween()
	fade_in.tween_property(
		bgm_player,
		"volume_db",
		BGM_VOLUME_MODIFIER,
		fade_duration
	)

func stop_bgm():
	var tween = create_tween()

	# fade out current music
	tween.tween_property(bgm_player, "volume_db", -80.0, 1.0)
	await tween.finished
	bgm_player.stop()
	
	current_bgm = ""


## fade out current music, start new music
func change_bgm(stream: AudioStream, track_name: String):
	# fade out current music, unless it's already stopped (e.g. respawning after death)
	if bgm_player.playing:
		var tween = create_tween()
		tween.tween_property(bgm_player, "volume_db", -80.0, 1.0)
		await tween.finished
	current_bgm = ""

	# fade in new music
	play_bgm(stream, track_name, 1.0)
