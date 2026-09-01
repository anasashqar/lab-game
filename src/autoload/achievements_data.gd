extends Node

# بيانات الإنجازات والجوائز المتاحة في اللعبة
const ACHIEVEMENTS: Dictionary = {
	"first_experiment": {
		"id": "first_experiment",
		"title": "العالم المبتدئ",
		"description": "أكملت أول تجربة علمية لك بنجاح!",
		"icon": "res://icon.svg",
		"reward_stars": 1
	},
	"buoyancy_master": {
		"id": "buoyancy_master",
		"title": "قاهر الأمواج",
		"description": "أتقنت تجربة الطفو وقانون أرخميدس.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"ph_master": {
		"id": "ph_master",
		"title": "خبير الكيمياء",
		"description": "تعرفت على درجات الحموضة والقواعد بدقة.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"static_master": {
		"id": "static_master",
		"title": "صاعقة البرق",
		"description": "أتممت تجربة الكهرباء الساكنة بالكامل.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"color_master": {
		"id": "color_master",
		"title": "فنان الأطياف",
		"description": "خلطت أطياف الضوء واكتشفت الألوان الأساسية.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"cell_master": {
		"id": "cell_master",
		"title": "مستكشف الأحياء",
		"description": "استكشفت جميع عضيات الخلية الحية.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"circuit_master": {
		"id": "circuit_master",
		"title": "مهندس الدوائر",
		"description": "قمت بتوصيل دارة كهربائية مغلقة وأضأت المصباح.",
		"icon": "res://icon.svg",
		"reward_stars": 3
	},
	"all_experiments_completed": {
		"id": "all_experiments_completed",
		"title": "العالم العبقري",
		"description": "أتممت جميع تجارب المختبر العلمي بنجاح باهر!",
		"icon": "res://icon.svg",
		"reward_stars": 5
	}
}

func get_achievement_info(achievement_id: String) -> Dictionary:
	return ACHIEVEMENTS.get(achievement_id, {})

func get_all_achievements() -> Dictionary:
	return ACHIEVEMENTS
