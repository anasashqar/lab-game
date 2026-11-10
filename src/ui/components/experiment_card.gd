extends Control

signal card_clicked(experiment_id: String)

@export var experiment_id: String = ""
@export var card_number: int = 1
@export var title_font_size: int = 23

@onready var card_bg: TextureRect         = $CardBg
@onready var select_border: Panel         = $SelectBorder
@onready var icon_rect: TextureRect       = $IconRect
@onready var title_label: Label           = $TextContainer/TitleLabel
@onready var number_label: Label          = $BadgePanel/NumberLabel

const CONFIGS: Dictionary = {
	"01_buoyancy": {
		"n": 1,
		"title": "الطفو",
		"icon": "res://assets/ui/icons/exp_paper_boat.png",
		"bg_texture": "res://assets/ui/cards/card_bg_blue.png",
		"outline_color": Color(0.04, 0.22, 0.44, 1),
		"badge_color": Color(0.08, 0.28, 0.65, 1),
		"glow_color": Color(0.15, 0.70, 1.0, 0.9),
		"border_color": Color(0.75, 0.95, 1.0, 1.0)
	},
	"02_ph_scale": {
		"n": 2,
		"title": "الأس الهيدروجيني",
		"icon": "res://assets/ui/icons/exp_test_tubes.png",
		"bg_texture": "res://assets/ui/cards/card_bg_green.png",
		"outline_color": Color(0.12, 0.34, 0.10, 1),
		"badge_color": Color(0.14, 0.45, 0.14, 1),
		"glow_color": Color(0.35, 1.0, 0.30, 0.9),
		"border_color": Color(0.80, 1.0, 0.80, 1.0)
	},
	"03_static_electricity": {
		"n": 3,
		"title": "الكهرباء الساكنة",
		"icon": "res://assets/ui/icons/exp_static_balloon.png",
		"bg_texture": "res://assets/ui/cards/card_bg_orange.png",
		"outline_color": Color(0.54, 0.24, 0.0, 1),
		"badge_color": Color(0.72, 0.32, 0.0, 1),
		"glow_color": Color(1.0, 0.72, 0.08, 0.9),
		"border_color": Color(1.0, 0.93, 0.70, 1.0)
	},
	"04_color_vision": {
		"n": 4,
		"title": "رؤية الألوان",
		"icon": "res://assets/ui/icons/exp_brain_prism.png",
		"bg_texture": "res://assets/ui/cards/card_bg_pink.png",
		"outline_color": Color(0.48, 0.07, 0.29, 1),
		"badge_color": Color(0.65, 0.12, 0.40, 1),
		"glow_color": Color(1.0, 0.30, 0.65, 0.9),
		"border_color": Color(1.0, 0.80, 0.92, 1.0)
	},
	"05_inside_cell": {
		"n": 5,
		"title": "رحلة داخل الخلية",
		"icon": "res://assets/ui/icons/exp_cell_diagram.png",
		"bg_texture": "res://assets/ui/cards/card_bg_cyan.png",
		"outline_color": Color(0.02, 0.33, 0.39, 1),
		"badge_color": Color(0.04, 0.42, 0.50, 1),
		"glow_color": Color(0.05, 0.95, 0.95, 0.9),
		"border_color": Color(0.70, 1.0, 1.0, 1.0)
	},
	"06_electric_circuits": {
		"n": 6,
		"title": "الدوائر الكهربائية",
		"icon": "res://assets/ui/icons/exp_electric_circuit.png",
		"bg_texture": "res://assets/ui/cards/card_bg_purple.png",
		"outline_color": Color(0.31, 0.08, 0.41, 1),
		"badge_color": Color(0.42, 0.12, 0.55, 1),
		"glow_color": Color(0.85, 0.40, 1.0, 0.9),
		"border_color": Color(0.92, 0.78, 1.0, 1.0)
	}
}

var is_selected: bool = false
var hover_tw: Tween
var pulse_tw: Tween
var stars_box: PanelContainer
var star_labels: Array[Label] = []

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

	var outline_col: Color = cfg.get("outline_color", Color(0.04, 0.08, 0.18, 1))
	var badge_col: Color = cfg.get("badge_color", Color(0.12, 0.28, 0.65, 1))

	if number_label:
		number_label.text = str(cfg.get("n", card_number))
		number_label.add_theme_color_override("font_color", badge_col)

	if title_label:
		title_label.text = cfg.get("title", "")
		title_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
		title_label.add_theme_color_override("font_outline_color", outline_col)
		title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		title_label.add_theme_constant_override("outline_size", 7)
		title_label.add_theme_constant_override("shadow_offset_y", 2)
		title_label.add_theme_font_size_override("font_size", title_font_size)

	var icon_path: String = cfg.get("icon", "")
	if icon_rect and icon_path != "" and ResourceLoader.exists(icon_path):
		icon_rect.texture = load(icon_path)

	var bg_path: String = cfg.get("bg_texture", "")
	if card_bg and bg_path != "" and ResourceLoader.exists(bg_path):
		card_bg.texture = load(bg_path)

	_update_stars(outline_col)

	if select_border:
		var sb: StyleBoxFlat
		var current_sb = select_border.get_theme_stylebox("panel")
		if current_sb is StyleBoxFlat:
			sb = current_sb.duplicate()
		else:
			sb = StyleBoxFlat.new()
			sb.bg_color = Color(1, 1, 1, 0)
			sb.border_width_left = 3
			sb.border_width_top = 3
			sb.border_width_right = 3
			sb.border_width_bottom = 3
			sb.corner_radius_top_left = 22
			sb.corner_radius_top_right = 22
			sb.corner_radius_bottom_right = 22
			sb.corner_radius_bottom_left = 22
			sb.expand_margin_left = 3.0
			sb.expand_margin_top = 3.0
			sb.expand_margin_right = 3.0
			sb.expand_margin_bottom = 3.0
			sb.shadow_size = 14
		
		sb.border_color = cfg.get("border_color", Color(1, 1, 1, 0.95))
		sb.shadow_color = cfg.get("glow_color", Color(0.2, 0.75, 1.0, 0.8))
		select_border.add_theme_stylebox_override("panel", sb)

func set_selected(sel: bool) -> void:
	is_selected = sel
	
	if hover_tw and hover_tw.is_valid():
		hover_tw.kill()
	if pulse_tw and pulse_tw.is_valid():
		pulse_tw.kill()

	if sel:
		z_index = 5
		if select_border:
			select_border.visible = true
			select_border.modulate.a = 1.0
		
		# Animate entrance to selected state, then start gentle pulse
		var tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2(1.05, 1.05), 0.18)
		tw.tween_callback(_start_selection_pulse)
	else:
		z_index = 0
		if select_border:
			select_border.visible = false
		var tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.18)

func _start_selection_pulse() -> void:
	if not is_selected:
		return
	if pulse_tw and pulse_tw.is_valid():
		pulse_tw.kill()
	pulse_tw = create_tween().set_loops()
	pulse_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse_tw.tween_property(self, "scale", Vector2(1.06, 1.06), 0.9)
	if select_border:
		pulse_tw.parallel().tween_property(select_border, "modulate:a", 0.75, 0.9)
	pulse_tw.tween_property(self, "scale", Vector2(1.04, 1.04), 0.9)
	if select_border:
		pulse_tw.parallel().tween_property(select_border, "modulate:a", 1.0, 0.9)

func _on_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		card_clicked.emit(experiment_id)
		if hover_tw and hover_tw.is_valid():
			hover_tw.kill()
		if pulse_tw and pulse_tw.is_valid():
			pulse_tw.kill()
		var tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2(0.95, 0.95), 0.07)
		var target_scale = Vector2(1.07, 1.07) if is_selected else Vector2(1.04, 1.04)
		tw.tween_property(self, "scale", target_scale, 0.12)
		tw.tween_callback(func():
			if is_selected:
				_start_selection_pulse()
		)

func _on_hover() -> void:
	if pulse_tw and pulse_tw.is_valid():
		pulse_tw.kill()
	if hover_tw and hover_tw.is_valid():
		hover_tw.kill()
	hover_tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var target_scale = Vector2(1.08, 1.08) if is_selected else Vector2(1.05, 1.05)
	hover_tw.tween_property(self, "scale", target_scale, 0.14)
	if AudioManager:
		AudioManager.play_sfx("button_hover")

func _on_unhover() -> void:
	if hover_tw and hover_tw.is_valid():
		hover_tw.kill()
	if is_selected:
		_start_selection_pulse()
	else:
		var tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.14)


# شريط النجوم أسفل البطاقة (من بيانات الحفظ)
func _update_stars(outline_col: Color) -> void:
	if stars_box == null:
		if icon_rect:
			icon_rect.offset_bottom = -64.0
		stars_box = PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.02, 0.07, 0.24, 0.55)
		sb.set_corner_radius_all(20)
		sb.border_color = Color(1, 1, 1, 0.25)
		sb.set_border_width_all(2)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = -2
		sb.content_margin_bottom = 0
		stars_box.add_theme_stylebox_override("panel", sb)
		stars_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars_box.anchor_left = 0.5
		stars_box.anchor_right = 0.5
		stars_box.anchor_top = 1.0
		stars_box.anchor_bottom = 1.0
		stars_box.offset_left = -70.0
		stars_box.offset_right = 70.0
		stars_box.offset_top = -58.0
		stars_box.offset_bottom = -14.0
		stars_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
		add_child(stars_box)
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars_box.add_child(row)
		for i in 3:
			var l := Label.new()
			l.text = "★"
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.add_theme_font_size_override("font_size", 30)
			l.add_theme_constant_override("outline_size", 6)
			row.add_child(l)
			star_labels.append(l)
	var earned := 0
	if SaveSystem:
		earned = int(SaveSystem.get_experiment_data(experiment_id).get("stars", 0))
	for i in star_labels.size():
		var on := i < earned
		star_labels[i].add_theme_color_override("font_color", Color(1.0, 0.82, 0.15) if on else Color(0.20, 0.35, 0.70, 0.9))
		star_labels[i].add_theme_color_override("font_outline_color", Color(0.55, 0.30, 0.0) if on else outline_col.darkened(0.3))
