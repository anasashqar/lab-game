extends Control

## لوحة الإنجازات والجوائز — بطاقات ميداليات لامعة بهوية «مختبري».

const Medal := preload("res://src/ui/components/medal.gd")

const ICONS := {
	"first_experiment": "🔬",
	"buoyancy_master": "⛵",
	"ph_master": "🧪",
	"static_master": "⚡",
	"color_master": "🌈",
	"cell_master": "🦠",
	"circuit_master": "💡",
	"all_experiments_completed": "👑",
}

var _tiles: Array = []


func _ready() -> void:
	GameUI.add_background(self, 0.5)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18
	root.offset_right = -18
	root.offset_bottom = -18
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	root.add_child(GameUI.header("الإنجازات", _on_back_pressed))
	root.add_child(_summary())

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	grid.layout_direction = Control.LAYOUT_DIRECTION_RTL
	sc.add_child(grid)

	var all: Dictionary = AchievementsData.get_all_achievements()
	for ach_id in all:
		var tile := _tile(ach_id, all[ach_id])
		grid.add_child(tile)
		_tiles.append(tile)
	GameUI.stagger_in(_tiles, 0.07, 0.15)


func _summary() -> Control:
	var all: Dictionary = AchievementsData.get_all_achievements()
	var unlocked := 0
	for id in all:
		if SaveSystem.is_achievement_unlocked(id):
			unlocked += 1
	var p := GameUI.card_panel("purple", 24)
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 16)
	p.add_child(h)
	var m := Control.new()
	m.set_script(Medal)
	m.emoji = "🏆"
	m.unlocked = unlocked > 0
	m.custom_minimum_size = Vector2(96, 96)
	h.add_child(m)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	h.add_child(v)
	v.add_child(GameUI.label("جوائزك العلمية", 26, Color.WHITE, Color(0.25, 0.05, 0.45), 8))
	v.add_child(GameUI.label("فتحت %d من %d إنجازات" % [unlocked, all.size()], 18, Color(1, 0.93, 0.7), Color(0.25, 0.05, 0.45), 5))
	v.add_child(GameUI.progress_bar(float(unlocked) / maxf(1.0, all.size())))
	return p


func _tile(ach_id: String, info: Dictionary) -> Control:
	var on: bool = SaveSystem.is_achievement_unlocked(ach_id)
	var p := GameUI.card_panel("orange" if on else "blue", 18, Color.WHITE if on else Color(0.62, 0.66, 0.82))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)

	var m := Control.new()
	m.set_script(Medal)
	m.emoji = ICONS.get(ach_id, "🏆")
	m.unlocked = on
	m.custom_minimum_size = Vector2(0, 112)
	v.add_child(m)

	var outline := Color(0.45, 0.20, 0.0) if on else Color(0.08, 0.10, 0.32)
	var t := GameUI.label(str(info.get("title", "")), 22, Color.WHITE, outline, 7)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var d := GameUI.wrap_label(str(info.get("description", "")), 15, Color(1, 1, 1, 0.95), outline)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.custom_minimum_size = Vector2(0, 46)
	v.add_child(d)

	# جائزة النجوم
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", GameUI.inset(0.35, 20, 4))
	pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 4)
	pill.add_child(ph)
	var star := TextureRect.new()
	star.texture = GameUI.STAR
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.custom_minimum_size = Vector2(28, 28)
	ph.add_child(star)
	var reward := GameUI.label("+" + str(int(info.get("reward_stars", 1))), 20, GameUI.GOLD if on else Color(0.85, 0.88, 1.0), Color(0.3, 0.15, 0.0) if on else Color(0.05, 0.07, 0.25), 5)
	ph.add_child(reward)
	if on:
		ph.add_child(GameUI.label("✔", 20, Color(0.55, 1.0, 0.5), Color(0.05, 0.3, 0.05), 5))
	v.add_child(pill)

	p.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			_poke(p, on))
	return p


func _poke(p: Control, on: bool) -> void:
	if AudioManager:
		AudioManager.play_sfx("sparkle" if on else "button_click", 1.0, 0.06)
	p.pivot_offset = p.size * 0.5
	var tw := p.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", Vector2(0.94, 0.94), 0.07)
	tw.tween_property(p, "scale", Vector2(1.04, 1.04), 0.14)
	tw.tween_property(p, "scale", Vector2.ONE, 0.12)
	if not on:
		var tw2 := p.create_tween()
		for i in 3:
			tw2.tween_property(p, "rotation", 0.03, 0.04)
			tw2.tween_property(p, "rotation", -0.03, 0.04)
		tw2.tween_property(p, "rotation", 0.0, 0.04)


func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	GameManager.open_main_menu()
