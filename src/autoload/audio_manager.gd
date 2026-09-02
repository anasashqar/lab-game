extends Node

# مشغلات الصوت العامة
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 12

# إعدادات مستوى الصوت
var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0

# مكتبة المؤثرات الصوتية مسبقة التحميل في الذاكرة
var sfx_library: Dictionary = {}
var bgm_stream: AudioStream = null

const SFX_FILES: Dictionary = {
	"button_click": "res://assets/audio/sfx/button_click.wav",
	"button_hover": "res://assets/audio/sfx/button_hover.wav",
	"card_select": "res://assets/audio/sfx/card_select.wav",
	"card_open": "res://assets/audio/sfx/card_open.wav",
	"bubble_pop": "res://assets/audio/sfx/bubble_pop.wav",
	"sparkle": "res://assets/audio/sfx/sparkle.wav",
	"success": "res://assets/audio/sfx/success.wav",
	"back": "res://assets/audio/sfx/back.wav",
	"slider_tick": "res://assets/audio/sfx/slider_tick.wav",
	"mascot_boing": "res://assets/audio/sfx/mascot_boing.wav"
}

const DEFAULT_BGM: String = "res://assets/audio/music/calm_lab_bgm.wav"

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
	
	# تحميل جميع المؤثرات مسبقاً في الذاكرة
	_preload_all_audio()
	
	# تطبيق إعدادات الحفظ
	_load_initial_settings()
	
	# تشغيل الموسيقى الهادئة تلقائياً
	call_deferred("play_default_bgm")

func _preload_all_audio() -> void:
	for sfx_name in SFX_FILES:
		var path = SFX_FILES[sfx_name]
		var stream = load_audio_file(path, false)
		if stream:
			sfx_library[sfx_name] = stream
			
	bgm_stream = load_audio_file(DEFAULT_BGM, true)

func _load_initial_settings() -> void:
	if SaveSystem and SaveSystem.data and SaveSystem.data.has("settings"):
		var settings = SaveSystem.data["settings"]
		set_master_volume(settings.get("master_volume", 1.0))
		set_music_volume(settings.get("music_volume", 0.8))
		set_sfx_volume(settings.get("sfx_volume", 1.0))

func play_default_bgm() -> void:
	if bgm_stream:
		play_music(bgm_stream, true)
	else:
		play_music(DEFAULT_BGM, true)

func play_music(stream: Variant, loop: bool = true) -> void:
	var audio_stream: AudioStream = null
	if stream is AudioStream:
		audio_stream = stream
	elif stream is String:
		if stream == DEFAULT_BGM and bgm_stream != null:
			audio_stream = bgm_stream
		else:
			audio_stream = load_audio_file(stream, loop)
	
	if audio_stream == null:
		return
	if music_player.stream == audio_stream and music_player.playing:
		return
		
	music_player.stream = audio_stream
	_update_music_volume()
	music_player.play()
	
	# ضبط التكرار
	if loop:
		if not music_player.finished.is_connected(_on_music_finished):
			music_player.finished.connect(_on_music_finished)
	else:
		if music_player.finished.is_connected(_on_music_finished):
			music_player.finished.disconnect(_on_music_finished)

func _on_music_finished() -> void:
	if music_player and music_player.stream:
		music_player.play()

func stop_music() -> void:
	music_player.stop()

func play_sfx(sound: Variant, pitch_scale: float = 1.0, pitch_randomness: float = 0.04, volume_offset_db: float = 0.0) -> void:
	var audio_stream: AudioStream = null
	if sound is AudioStream:
		audio_stream = sound
	elif sound is String:
		if sfx_library.has(sound):
			audio_stream = sfx_library[sound]
		elif SFX_FILES.has(sound):
			audio_stream = load_audio_file(SFX_FILES[sound], false)
			if audio_stream:
				sfx_library[sound] = audio_stream
		else:
			audio_stream = load_audio_file(sound, false)
	
	if audio_stream == null:
		return
	
	# تنويع طبقة الصوت الطبيعي لمنع الرتابة والملل الحسي
	var final_pitch: float = pitch_scale
	if pitch_randomness > 0.0:
		final_pitch *= randf_range(1.0 - pitch_randomness, 1.0 + pitch_randomness)
	
	# حساب مستوى الصوت بالديسيبل
	var base_sfx_db: float = linear_to_db(sfx_volume) if sfx_volume > 0.001 else -80.0
	var final_volume_db: float = base_sfx_db + volume_offset_db
	
	for player in sfx_players:
		if not player.playing:
			player.stream = audio_stream
			player.pitch_scale = final_pitch
			player.volume_db = final_volume_db
			player.play()
			return
			
	# في حال انشغال جميع المشغلات، استخدم الأول
	sfx_players[0].stream = audio_stream
	sfx_players[0].pitch_scale = final_pitch
	sfx_players[0].volume_db = final_volume_db
	sfx_players[0].play()

func set_master_volume(linear_val: float) -> void:
	master_volume = clamp(linear_val, 0.0, 1.0)
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		var db_val: float = linear_to_db(master_volume) if master_volume > 0.001 else -80.0
		AudioServer.set_bus_volume_db(bus_idx, db_val)

func set_music_volume(linear_val: float) -> void:
	music_volume = clamp(linear_val, 0.0, 1.0)
	_update_music_volume()

func _update_music_volume() -> void:
	if music_player:
		var db_val: float = linear_to_db(music_volume) if music_volume > 0.001 else -80.0
		music_player.volume_db = db_val

func set_sfx_volume(linear_val: float) -> void:
	sfx_volume = clamp(linear_val, 0.0, 1.0)

# محمل ملفات الصوت الشامل والذكي (يدعم التحميل المباشر للـ WAV دون الاعتماد على استيراد المحرر)
func load_audio_file(path: String, is_loop: bool = false) -> AudioStream:
	# 1. محاولة التحميل كمورد مستورد إذا وجد
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is AudioStream:
			if is_loop and res is AudioStreamWAV:
				res.loop_mode = AudioStreamWAV.LOOP_FORWARD
			return res
			
	# 2. في حال لم يكن مستورداً بعد في المحرر، قراءة ملف الـ WAV مباشرة
	if not FileAccess.file_exists(path):
		# تجربة إضافة مسار المؤثرات الافتراضي
		if FileAccess.file_exists("res://assets/audio/sfx/" + path + ".wav"):
			path = "res://assets/audio/sfx/" + path + ".wav"
		else:
			return null
			
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
		
	var bytes: PackedByteArray = file.get_buffer(file.get_length())
	file.close()
	
	if bytes.size() < 44:
		return null
		
	if bytes.slice(0, 4).get_string_from_ascii() != "RIFF" or bytes.slice(8, 12).get_string_from_ascii() != "WAVE":
		return null
		
	var wav = AudioStreamWAV.new()
	var pos: int = 12
	var data_pos: int = 0
	var data_size: int = 0
	
	while pos + 8 <= bytes.size():
		var chunk_id = bytes.slice(pos, pos + 4).get_string_from_ascii()
		var chunk_size = bytes.decode_u32(pos + 4)
		pos += 8
		if chunk_id == "fmt ":
			var channels = bytes.decode_u16(pos + 2)
			var sample_rate = bytes.decode_u32(pos + 4)
			var bits = bytes.decode_u16(pos + 14)
			wav.stereo = (channels == 2)
			wav.mix_rate = int(sample_rate)
			if bits == 8:
				wav.format = AudioStreamWAV.FORMAT_8_BITS
			elif bits == 16:
				wav.format = AudioStreamWAV.FORMAT_16_BITS
		elif chunk_id == "data":
			data_pos = pos
			data_size = chunk_size
			break
		pos += chunk_size
		
	if data_pos > 0 and data_pos + data_size <= bytes.size():
		wav.data = bytes.slice(data_pos, data_pos + data_size)
		if is_loop:
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			var bytes_per_sample = 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
			var channel_mult = 2 if wav.stereo else 1
			wav.loop_end = wav.data.size() / (bytes_per_sample * channel_mult)
		return wav
		
	return null
