extends Node

# إدارة حالة اللعبة والتنقل بين المشاهد
signal scene_changed(new_scene_path: String)
signal experiment_started(experiment_id: String)
signal experiment_finished(experiment_id: String, stars: int)

var current_experiment_id: String = ""
var last_experiment_id: String = ""

# قائمة مسارات التجارب
const EXPERIMENTS: Dictionary = {
	"01_buoyancy": {
		"id": "01_buoyancy",
		"title": "قوة الطفو (أرخميدس)",
		"scene_path": "res://src/experiments/01_buoyancy/buoyancy_experiment.tscn",
		"description": "استكشف مبدأ أرخميدس وكيف تطفو وتغوص الأجسام المختلفة في السوائل."
	},
	"02_ph_scale": {
		"id": "02_ph_scale",
		"title": "مقياس الحموضة (pH)",
		"scene_path": "res://src/experiments/02_ph_scale/ph_experiment.tscn",
		"description": "تعرف على الأحماض والقلويات باستخدام كاشف الرقم الهيدروجيني."
	},
	"03_static_electricity": {
		"id": "03_static_electricity",
		"title": "الكهرباء الساكنة",
		"scene_path": "res://src/experiments/03_static_electricity/static_experiment.tscn",
		"description": "شحن الأجسام بالاحتكاك وجذب القصاصات والبالونات."
	},
	"04_color_vision": {
		"id": "04_color_vision",
		"title": "رؤية الألوان والضوء",
		"scene_path": "res://src/experiments/04_color_vision/color_vision.tscn",
		"description": "مزج أطياف الضوء الأساسية وفهم كيفية تكوين الألوان المختلفة."
	},
	"05_inside_cell": {
		"id": "05_inside_cell",
		"title": "رحلة داخل الخلية",
		"scene_path": "res://src/experiments/05_inside_cell/cell_experiment.tscn",
		"description": "استكشف عضيات الخلية النباتية والحيوانية ووظيفة كل منها."
	},
	"06_electric_circuits": {
		"id": "06_electric_circuits",
		"title": "الدوائر الكهربائية",
		"scene_path": "res://src/experiments/06_electric_circuits/circuit_experiment.tscn",
		"description": "تركيب الدوائر البسيطة والتوصيل على التوالي والتوازي لإضاءة المصابيح."
	}
}

const MAIN_MENU_SCENE: String = "res://src/ui/main_menu/main_menu.tscn"

func change_scene(scene_path: String) -> void:
	var err = get_tree().change_scene_to_file(scene_path)
	if err == OK:
		scene_changed.emit(scene_path)
	else:
		push_error("فشل الانتقال إلى المشهد: " + scene_path)

func open_main_menu() -> void:
	current_experiment_id = ""
	change_scene(MAIN_MENU_SCENE)

func start_experiment(exp_id: String) -> void:
	if EXPERIMENTS.has(exp_id):
		current_experiment_id = exp_id
		last_experiment_id = exp_id
		experiment_started.emit(exp_id)
		change_scene(EXPERIMENTS[exp_id]["scene_path"])
	else:
		push_error("التجربة غير موجودة: " + exp_id)

func finish_current_experiment(stars: int, score: int = 0) -> void:
	if current_experiment_id != "":
		SaveSystem.complete_experiment(current_experiment_id, stars, score)
		experiment_finished.emit(current_experiment_id, stars)
