extends Node

# مشغلات الصوت العامة
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 8

# قاموس المؤثرات الصوتية الشائعة
var sfx_library: Dictionary = {}

func _ready() -> void:
	# إعداد مشغل الموسيقى
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	
	# إعداد مجمع مشغلات المؤثرات الصوتية (Audio Pooling)
	for i in range(SFX_POOL_SIZE):
		var player = AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		sfx_players.append(player)

func play_music(stream: Variant, loop: bool = true) -> void:
	var audio_stream: AudioStream = null
	if stream is AudioStream:
		audio_stream = stream
	elif stream is String and ResourceLoader.exists(stream):
		audio_stream = load(stream) as AudioStream
	
	if audio_stream == null:
		return
	if music_player.stream == audio_stream and music_player.playing:
		return
	music_player.stream = audio_stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_sfx(sound: Variant, pitch_scale: float = 1.0) -> void:
	var audio_stream: AudioStream = null
	if sound is AudioStream:
		audio_stream = sound
	elif sound is String:
		if sfx_library.has(sound):
			audio_stream = sfx_library[sound]
		elif ResourceLoader.exists(sound):
			audio_stream = load(sound) as AudioStream
		elif ResourceLoader.exists("res://assets/audio/sfx/" + sound + ".wav"):
			audio_stream = load("res://assets/audio/sfx/" + sound + ".wav") as AudioStream
		elif ResourceLoader.exists("res://assets/audio/sfx/" + sound + ".ogg"):
			audio_stream = load("res://assets/audio/sfx/" + sound + ".ogg") as AudioStream
		elif ResourceLoader.exists("res://assets/audio/sfx/" + sound + ".mp3"):
			audio_stream = load("res://assets/audio/sfx/" + sound + ".mp3") as AudioStream
	
	if audio_stream == null:
		return
		
	for player in sfx_players:
		if not player.playing:
			player.stream = audio_stream
			player.pitch_scale = pitch_scale
			player.play()
			return
	# إذا كانت جميع المشغلات مشغولة، استخدم الأول
	sfx_players[0].stream = audio_stream
	sfx_players[0].pitch_scale = pitch_scale
	sfx_players[0].play()

func set_master_volume(linear_val: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		var clamped: float = clamp(linear_val, 0.0, 1.0)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(clamped))
