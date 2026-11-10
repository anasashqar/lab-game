extends Control

## سجل التجارب — بطاقة لامعة لكل تجربة بلونها وأيقونتها ونجومها وحالتها، مع زر تشغيل مباشر.

const CARD_SCRIPT := preload("res://src/ui/components/experiment_card.gd")

var _rows: Array = []


func _ready() -> void:
	GameUI.add_background(self, 0.5)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18
	root.offset_right = -18
	root.offset_bottom = -18
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	root.add_child(GameUI.header("سجل التجارب", _on_back_pressed))
	root.add_child(_summary())

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	sc.add_child(list)

	var n := 1
	for exp_id in GameManager.EXPERIMENTS:
		var row := _row(exp_id, n)
		list.add_child(row)
		_rows.append(row)
		n += 1
	GameUI.stagger_in(_rows, 0.07, 0.15)


func _summary() -> Control:
	var done := 0
	var stars := 0
	for id in GameManager.EXPERIMENTS:
		var d: Dictionary = SaveSystem.get_experiment_data(id)
		if d.get("completed", false):
			done += 1
		stars += int(d.get("stars", 0))
	var total := GameManager.EXPERIMENTS.size()
	var p := GameUI.card_panel("blue", 22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	h.add_child(_stat("🧪", "التجارب المكتملة", "%d / %d" % [done, total]))
	h.add_child(_stat("⭐", "النجوم المجموعة", "%d / %d" % [stars, total * 3]))
	v.add_child(GameUI.progress_bar(float(stars) / maxf(1.0, total * 3.0)))
	return p


func _stat(icon: String, title_text: String, value: String) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", GameUI.inset(0.3, 18, 10))
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 10)
	box.add_child(h)
	var i := GameUI.label(icon, 34, Color.WHITE, Color(0, 0, 0, 0), 0)
	h.add_child(i)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -6)
	h.add_child(v)
	v.add_child(GameUI.label(title_text, 15, Color(0.85, 0.93, 1.0), Color(0.03, 0.15, 0.4), 4))
	v.add_child(GameUI.label(value, 26, Color.WHITE, Color(0.03, 0.15, 0.4), 7))
	return box


func _row(exp_id: String, number: int) -> Control:
	var cfg: Dictionary = CARD_SCRIPT.CONFIGS.get(exp_id, {})
	var info: Dictionary = GameManager.EXPERIMENTS[exp_id]
	var data: Dictionary = SaveSystem.get_experiment_data(exp_id)
	var completed: bool = data.get("completed", false)
	var stars := int(data.get("stars", 0))
	var color_key := str(cfg.get("bg_texture", "card_bg_blue.png")).get_file().get_basename().replace("card_bg_", "")
	var outline: Color = cfg.get("outline_color", GameUI.INK)

	var p := GameUI.card_panel(color_key, 20)
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 14)
	p.add_child(h)

	# أيقونة التجربة داخل إطار مع رقمها
	var frame := PanelContainer.new()
	var fs := GameUI.inset(0.22, 22, 6)
	fs.bg_color = Color(1, 1, 1, 0.22)
	fs.border_color = Color(1, 1, 1, 0.7)
	frame.add_theme_stylebox_override("panel", fs)
	frame.custom_minimum_size = Vector2(120, 120)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(frame)
	var icon := TextureRect.new()
	var icon_path: String = cfg.get("icon", "")
	if icon_path != "" and ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(icon)
	var badge := GameUI.label(str(number), 20, cfg.get("badge_color", GameUI.INK), Color.WHITE, 8)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	frame.add_child(badge)

	# النصوص
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	h.add_child(v)
	v.add_child(GameUI.label(str(cfg.get("title", info.get("title", ""))), 26, Color.WHITE, outline, 8))
	var desc := GameUI.wrap_label(str(info.get("description", "")), 15, Color(1, 1, 1, 0.95), outline)
	v.add_child(desc)
	var bottom := HBoxContainer.new()
	bottom.layout_direction = Control.LAYOUT_DIRECTION_RTL
	bottom.add_theme_constant_override("separation", 10)
	v.add_child(bottom)
	bottom.add_child(GameUI.stars_row(stars, 3, 30))
	bottom.add_child(_status_chip(completed, stars))

	# زر التشغيل
	var play := GameUI.round_button("▶", Color(0.25, 0.75, 0.2), 66, 26)
	play.tooltip_text = "ابدأ التجربة"
	play.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	play.pressed.connect(func() -> void: _launch(exp_id))
	h.add_child(play)
	return p


func _status_chip(completed: bool, stars: int) -> Control:
	var text := "جديدة"
	var col := Color(0.25, 0.55, 1.0)
	if completed and stars >= 3:
		text = "✔ مكتملة"
		col = Color(0.22, 0.72, 0.28)
	elif completed:
		text = "حسّن نتيجتك"
		col = Color(0.98, 0.6, 0.1)
	var chip := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(16)
	s.border_color = Color(1, 1, 1, 0.9)
	s.set_border_width_all(2)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 0
	s.content_margin_bottom = 2
	s.anti_aliasing = true
	chip.add_theme_stylebox_override("panel", s)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(GameUI.label(text, 16, Color.WHITE, col.darkened(0.5), 5))
	return chip


func _launch(exp_id: String) -> void:
	if AudioManager:
		AudioManager.play_sfx("card_open")
	GameManager.start_experiment(exp_id)


func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	GameManager.open_main_menu()
