extends Control

signal card_clicked(experiment_id: String)

@export var experiment_id: String = ""
@export var card_number: int = 1

@onready var card_bg: TextureRect         = $CardBg
@onready var select_border: Panel         = $SelectBorder
@onready var icon_rect: TextureRect       = $IconRect
@onready var title_label: Label           = $TextContainer/TitleLabel
@onready var subtitle_label: Label        = $TextContainer/SubtitleLabel
@onready var number_label: Label          = $BadgePanel/NumberLabel

const CONFIGS: Dictionary = {
	"01_buoyancy": {
		"n": 1,
		"title": "الطفو",
		"subtitle": "(تجربة أرخميدس)",
		"icon": "res://assets/ui/icons/exp_paper_boat.png",
		"bg_texture": "res://assets/ui/cards/card_bg_blue.png"
	},
	"02_ph_scale": {
		"n": 2,
		"title": "الأس الهيدروجيني",
		"subtitle": "(حمضي . متعادل . قاعدي)",
		"icon": "res://assets/ui/icons/exp_test_tubes.png",
		"bg_texture": "res://assets/ui/cards/card_bg_green.png"
	},
	"03_static_electricity": {
		"n": 3,
		"title": "الكهرباء الساكنة",
		"subtitle": "(البالونات والشحنات)",
		"icon": "res://assets/ui/icons/exp_static_balloon.png",
		"bg_texture": "res://assets/ui/cards/card_bg_orange.png"
	},
	"04_color_vision": {
		"n": 4,
		"title": "رؤية الألوان",
		"subtitle": "(كيف يراها الدماغ)",
		"icon": "res://assets/ui/icons/exp_brain_prism.png",
		"bg_texture": "res://assets/ui/cards/card_bg_pink.png"
	},
	"05_inside_cell": {
		"n": 5,
		"title": "رحلة داخل الخلية",
		"subtitle": "(من نقطة ماء إلى العضيات)",
		"icon": "res://assets/ui/icons/exp_cell_diagram.png",
		"bg_texture": "res://assets/ui/cards/card_bg_cyan.png"
	},
	"06_electric_circuits": {
		"n": 6,
		"title": "الدوائر الكهربائية",
		"subtitle": "(بناء وفحص الدوائر - قانون أوم)",
		"icon": "res://assets/ui/icons/exp_electric_circuit.png",
		"bg_texture": "res://assets/ui/cards/card_bg_purple.png"
	}
}

var is_selected: bool = false
var hover_tw: Tween

func _ready() -> void:
	mouse_entered.connect(_on_hover)
	mouse_exited.connect(_on_unhover)
	gui_input.connect(_on_input)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_apply()

func setup(id: String, _t: String, num: int = 1) -> void:
	experiment_id = id
	card_number = num
	if is_inside_tree():
		_apply()

func _apply() -> void:
	if not is_inside_tree() or not is_node_ready():
		return
	var cfg: Dictionary = CONFIGS.get(experiment_id, {})
	if cfg.is_empty():
		return

	if number_label:
		number_label.text = str(cfg.get("n", card_number))
	if title_label:
		title_label.text = cfg.get("title", "")
	if subtitle_label:
		subtitle_label.text = cfg.get("subtitle", "")

	var icon_path: String = cfg.get("icon", "")
	if icon_rect and icon_path != "" and ResourceLoader.exists(icon_path):
		icon_rect.texture = load(icon_path)

	var bg_path: String = cfg.get("bg_texture", "")
	if card_bg and bg_path != "" and ResourceLoader.exists(bg_path):
		card_bg.texture = load(bg_path)

func set_selected(sel: bool) -> void:
	is_selected = sel
	if select_border:
		select_border.visible = sel
	
	if sel:
		scale = Vector2(1.04, 1.04)
	else:
		scale = Vector2(1.0, 1.0)

func _on_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		card_clicked.emit(experiment_id)
		if AudioManager:
			AudioManager.play_sfx("button_click")
		var tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2(0.95, 0.95), 0.07)
		var target_scale = Vector2(1.06, 1.06) if is_selected else Vector2(1.03, 1.03)
		tw.tween_property(self, "scale", target_scale, 0.12)
		var rest_scale = Vector2(1.04, 1.04) if is_selected else Vector2(1.0, 1.0)
		tw.tween_property(self, "scale", rest_scale, 0.09)

func _on_hover() -> void:
	if hover_tw and hover_tw.is_valid():
		hover_tw.kill()
	hover_tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hover_tw.tween_property(self, "scale", Vector2(1.06, 1.06), 0.14)
	if AudioManager:
		AudioManager.play_sfx("button_hover")

func _on_unhover() -> void:
	if hover_tw and hover_tw.is_valid():
		hover_tw.kill()
	hover_tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var rest_scale = Vector2(1.04, 1.04) if is_selected else Vector2(1.0, 1.0)
	hover_tw.tween_property(self, "scale", rest_scale, 0.14)
