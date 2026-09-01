extends Node

# مسار ملف الحفظ
const SAVE_PATH: String = "user://save_data.json"

# البيانات الافتراضية
var data: Dictionary = {
	"stars": 0,
	"settings": {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"language": "ar"
	},
	"experiments": {
		"01_buoyancy": {"completed": false, "stars": 0, "high_score": 0},
		"02_ph_scale": {"completed": false, "stars": 0, "high_score": 0},
		"03_static_electricity": {"completed": false, "stars": 0, "high_score": 0},
		"04_color_vision": {"completed": false, "stars": 0, "high_score": 0},
		"05_inside_cell": {"completed": false, "stars": 0, "high_score": 0},
		"06_electric_circuits": {"completed": false, "stars": 0, "high_score": 0}
	},
	"unlocked_achievements": [],
	"experiment_notes": {}
}

signal data_saved
signal data_loaded

func _ready() -> void:
	load_game()

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(data, "\t")
		file.store_string(json_string)
		file.close()
		data_saved.emit()
	else:
		push_error("فشل في حفظ البيانات: " + str(FileAccess.get_open_error()))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var content = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(content)
		if parse_result == OK and typeof(json.data) == TYPE_DICTIONARY:
			# دمج البيانات مع الحفاظ على المفاتيح الجديدة في حال التحديث
			_merge_dict(data, json.data)
			data_loaded.emit()
		else:
			push_error("فشل قراءة ملف الحفظ، استعادة الإعدادات الافتراضية.")
	else:
		push_error("فشل فتح ملف الحفظ.")

func complete_experiment(exp_id: String, stars: int, score: int = 0) -> void:
	if not data["experiments"].has(exp_id):
		data["experiments"][exp_id] = {"completed": false, "stars": 0, "high_score": 0}
	
	var exp_info = data["experiments"][exp_id]
	exp_info["completed"] = true
	if stars > exp_info["stars"]:
		var stars_diff = stars - exp_info["stars"]
		data["stars"] += stars_diff
		exp_info["stars"] = stars
	
	if score > exp_info["high_score"]:
		exp_info["high_score"] = score
		
	save_game()

func unlock_achievement(achievement_id: String) -> bool:
	if not achievement_id in data["unlocked_achievements"]:
		data["unlocked_achievements"].append(achievement_id)
		var ach_info = AchievementsData.get_achievement_info(achievement_id)
		if ach_info.has("reward_stars"):
			data["stars"] += ach_info["reward_stars"]
		save_game()
		return true
	return false

func is_achievement_unlocked(achievement_id: String) -> bool:
	return achievement_id in data["unlocked_achievements"]

func get_experiment_data(exp_id: String) -> Dictionary:
	return data["experiments"].get(exp_id, {"completed": false, "stars": 0, "high_score": 0})

func _merge_dict(target: Dictionary, source: Dictionary) -> void:
	for key in source:
		if target.has(key) and typeof(target[key]) == TYPE_DICTIONARY and typeof(source[key]) == TYPE_DICTIONARY:
			_merge_dict(target[key], source[key])
		else:
			target[key] = source[key]
