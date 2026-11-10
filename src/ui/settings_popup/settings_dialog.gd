extends Control

## نافذة الإعدادات بأسلوب ألعاب: لوحة بنفسجية لامعة تقفز للظهور فوق خلفية معتمة،
## ثلاثة منزلقات صوت كبيرة، والضغط على أيقونة الصف يكتم/يعيد الصوت.

signal closed

const ROWS := [
	{"key": "master_volume", "title": "مستوى الصوت العام", "icon": "🔊", "off": "🔇", "color": Color(0.20, 0.62, 1.0), "default": 1.0},
	{"key": "music_volume", "title": "الموسيقى الخلفية", "icon": "🎵", "off": "🔇", "color": Color(0.95, 0.35, 0.65), "default": 0.8},
	{"key": "sfx_volume", "title": "المؤثرات الصوتية", "icon": "🔔", "off": "🔕", "color": Color(1.0, 0.65, 0.12), "default": 1.0},
]

var _dim: ColorRect
var _panel: PanelContainer
var _sliders: Dictionary = {}
var _value_labels: Dictionary = {}
var _icon_btns: Dictionary = {}
var _last_nonzero: Dictionary = {}
var _tw: Tween
var _loading: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 100
	visible = false
	_build()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(0.02, 0.02, 0.12, 0.7)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close())
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = GameUI.card_panel("purple", 30)
	_panel.custom_minimum_size = Vector2(620, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_panel.add_child(v)

	# الترويسة: شريط العنوان + زر إغلاق دائري
	var head := Control.new()
	head.custom_minimum_size = Vector2(0, 86)
	v.add_child(head)
	var ribbon := Control.new()
	ribbon.set_script(preload("res://src/ui/components/title_ribbon.gd"))
	ribbon.text = "⚙ الإعدادات"
	ribbon.color = Color(0.36, 0.20, 0.85)
	ribbon.anchor_left = 0.5
	ribbon.anchor_right = 0.5
	ribbon.offset_left = -170
	ribbon.offset_right = 170
	ribbon.offset_top = 0
	ribbon.offset_bottom = 82
	head.add_child(ribbon)
	var x := GameUI.round_button("✕", Color(0.92, 0.25, 0.30), 58, 26)
	x.position = Vector2(0, 12)
	x.pressed.connect(close)
	head.add_child(x)

	var sub := GameUI.label("إعدادات الصوت", 22, Color(1, 0.93, 0.7), Color(0.22, 0.05, 0.45), 6)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)

	var settings: Dictionary = SaveSystem.data.get("settings", {})
	_loading = true
	for row in ROWS:
		v.add_child(_make_row(row, float(settings.get(row["key"], row["default"]))))
	_loading = false

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	v.add_child(spacer)
	var done := GameUI.glossy_button("حفظ وإغلاق", "green", 28, Vector2(380, 96))
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	done.pressed.connect(close)
	v.add_child(done)


func _make_row(row: Dictionary, value: float) -> Control:
	var key: String = row["key"]
	var col: Color = row["color"]
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", GameUI.inset(0.32, 22, 14))
	var h := HBoxContainer.new()
	h.layout_direction = Control.LAYOUT_DIRECTION_RTL
	h.add_theme_constant_override("separation", 14)
	box.add_child(h)

	var icon := GameUI.round_button(row["icon"], col, 70, 30)
	icon.tooltip_text = "اضغط للكتم أو التشغيل"
	icon.pressed.connect(func() -> void: _toggle_mute(key))
	h.add_child(icon)
	_icon_btns[key] = icon

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	var top := HBoxContainer.new()
	top.layout_direction = Control.LAYOUT_DIRECTION_RTL
	v.add_child(top)
	var t := GameUI.label(row["title"], 21, Color.WHITE, Color(0.12, 0.04, 0.35), 6)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var val := GameUI.label("", 21, GameUI.GOLD, Color(0.35, 0.18, 0.0), 6)
	top.add_child(val)
	_value_labels[key] = val

	var s := _make_slider(col)
	s.value = value
	s.value_changed.connect(func(x: float) -> void: _on_value(key, x))
	v.add_child(s)
	_sliders[key] = s
	_last_nonzero[key] = value if value > 0.01 else float(row["default"])
	_refresh_row(key)
	return box


func _make_slider(col: Color) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.01
	s.custom_minimum_size = Vector2(0, 48)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.focus_mode = Control.FOCUS_NONE
	s.layout_direction = Control.LAYOUT_DIRECTION_LTR
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.03, 0.03, 0.16, 0.85)
	track.set_corner_radius_all(12)
	track.border_color = Color(1, 1, 1, 0.35)
	track.set_border_width_all(2)
	track.content_margin_top = 9
	track.content_margin_bottom = 9
	track.anti_aliasing = true
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(12)
	fill.border_color = col.lightened(0.4)
	fill.border_width_top = 3
	fill.content_margin_top = 9
	fill.content_margin_bottom = 9
	fill.anti_aliasing = true
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	s.add_theme_icon_override("grabber", _knob(col, 44))
	s.add_theme_icon_override("grabber_highlight", _knob(col.lightened(0.15), 48))
	return s


static func _knob(c: Color, d: int) -> Texture2D:
	var img := Image.create(d, d, false, Image.FORMAT_RGBA8)
	var r := d * 0.5
	for y in d:
		for x in d:
			var dist := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			var a: float = clampf(r - dist, 0.0, 1.0)
			if a <= 0.0:
				continue
			var col := Color.WHITE
			if dist > r - 4.0:
				col = c.darkened(0.35)
			elif dist < r * 0.42:
				col = c
			else:
				col = Color(1, 1, 1).lerp(Color(0.85, 0.88, 0.95), y / float(d))
			col.a = a
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _on_value(key: String, value: float) -> void:
	if value > 0.01:
		_last_nonzero[key] = value
	SaveSystem.data["settings"][key] = value
	if AudioManager:
		match key:
			"master_volume":
				AudioManager.set_master_volume(value)
			"music_volume":
				AudioManager.set_music_volume(value)
			"sfx_volume":
				AudioManager.set_sfx_volume(value)
		if not _loading and key != "music_volume":
			AudioManager.play_sfx("slider_tick", 1.0, 0.0, -6.0)
	SaveSystem.save_game()
	_refresh_row(key)


func _toggle_mute(key: String) -> void:
	var s: HSlider = _sliders[key]
	if s.value > 0.01:
		s.value = 0.0
	else:
		s.value = _last_nonzero.get(key, 0.8)
	var b: Button = _icon_btns[key]
	b.pivot_offset = b.size * 0.5
	var tw := b.create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	b.rotation = -0.3
	tw.tween_property(b, "rotation", 0.0, 0.5)


func _refresh_row(key: String) -> void:
	if not _sliders.has(key):
		return
	var v: float = _sliders[key].value
	_value_labels[key].text = "%d%%" % int(round(v * 100.0))
	for row in ROWS:
		if row["key"] == key:
			var b: Button = _icon_btns[key]
			b.text = row["icon"] if v > 0.01 else row["off"]
			b.modulate = Color.WHITE if v > 0.01 else Color(0.7, 0.7, 0.8)


# ─────────────────────────── فتح / إغلاق ───────────────────────────
## تُستدعى من القائمة الرئيسية (نفس اسم دالة Window القديمة).
func popup_centered() -> void:
	if _tw and _tw.is_valid():
		_tw.kill()
	visible = true
	_dim.modulate.a = 0.0
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.6, 0.6)
	_panel.modulate.a = 0.0
	_tw = create_tween().set_parallel()
	_tw.tween_property(_dim, "modulate:a", 1.0, 0.2)
	_tw.tween_property(_panel, "modulate:a", 1.0, 0.15)
	_tw.tween_property(_panel, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().process_frame
	_panel.pivot_offset = _panel.size * 0.5


func close() -> void:
	if not visible:
		return
	if AudioManager:
		AudioManager.play_sfx("back")
	if _tw and _tw.is_valid():
		_tw.kill()
	_panel.pivot_offset = _panel.size * 0.5
	_tw = create_tween().set_parallel()
	_tw.tween_property(_dim, "modulate:a", 0.0, 0.18)
	_tw.tween_property(_panel, "modulate:a", 0.0, 0.18)
	_tw.tween_property(_panel, "scale", Vector2(0.7, 0.7), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_tw.chain().tween_callback(func() -> void:
		visible = false
		closed.emit())


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
