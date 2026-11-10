class_name GameUI
extends RefCounted

## أدوات واجهة بهوية «مختبري»: بطاقات لامعة ملوّنة، أزرار زجاجية، شريط عنوان،
## عدّاد نجوم، وحركات دخول مرتدّة — تُستخدم في الإعدادات والإنجازات وسجل التجارب.

const BG := preload("res://assets/ui/backgrounds/main_background.png")
const STAR := preload("res://assets/ui/icons/icon_yellow_star.png")
const BTN_BLUE := preload("res://assets/ui/buttons/btn_small_blue.png")
const BTN_PINK := preload("res://assets/ui/buttons/btn_small_pink.png")
const BTN_GREEN := preload("res://assets/ui/buttons/btn_main_green.png")

const CARD_TEX := {
	"blue": "res://assets/ui/cards/card_bg_blue.png",
	"cyan": "res://assets/ui/cards/card_bg_cyan.png",
	"green": "res://assets/ui/cards/card_bg_green.png",
	"orange": "res://assets/ui/cards/card_bg_orange.png",
	"pink": "res://assets/ui/cards/card_bg_pink.png",
	"purple": "res://assets/ui/cards/card_bg_purple.png",
}

const INK := Color(0.07, 0.06, 0.25)
const GOLD := Color(1.0, 0.82, 0.18)


# ─────────────────────────── خلفيات ولوحات ───────────────────────────
## خلفية المختبر + طبقة تعتيم خفيفة.
static func add_background(parent: Control, dim: float = 0.45) -> void:
	var bg := TextureRect.new()
	bg.texture = BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.20, dim)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(shade)


## لوحة لامعة بنقشة بطاقات اللعبة (تتمدّد بأي حجم).
static func card_style(color_key: String, margin: float = 22.0, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(CARD_TEX.get(color_key, CARD_TEX["blue"]))
	s.texture_margin_left = 46
	s.texture_margin_right = 46
	s.texture_margin_top = 46
	s.texture_margin_bottom = 50
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.8
	s.content_margin_bottom = margin
	s.modulate_color = tint
	return s


static func card_panel(color_key: String, margin: float = 22.0, tint: Color = Color.WHITE) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", card_style(color_key, margin, tint))
	return p


## لوحة داخلية داكنة شفافة (لصفوف داخل البطاقات).
static func inset(alpha: float = 0.28, radius: int = 18, margin: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.02, 0.03, 0.18, alpha)
	s.set_corner_radius_all(radius)
	s.border_color = Color(1, 1, 1, 0.18)
	s.set_border_width_all(2)
	s.set_content_margin_all(margin)
	s.anti_aliasing = true
	return s


# ─────────────────────────── نصوص ───────────────────────────
static func label(text: String, size: int = 20, color: Color = Color.WHITE, outline: Color = INK, outline_size: int = 6) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline_size > 0:
		l.add_theme_color_override("font_outline_color", outline)
		l.add_theme_constant_override("outline_size", outline_size)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func wrap_label(text: String, size: int = 16, color: Color = Color(1, 1, 1, 0.95), outline: Color = INK) -> Label:
	var l := label(text, size, color, outline, 4)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


# ─────────────────────────── أزرار ───────────────────────────
static func _btn_tex_style(tex: Texture2D, mx: int, my: int, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = mx
	s.texture_margin_right = mx
	s.texture_margin_top = my
	s.texture_margin_bottom = my
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 4
	s.content_margin_bottom = 10
	s.modulate_color = tint
	return s


## زر زجاجي بنقشة أزرار اللعبة: "blue" | "pink" | "green".
static func glossy_button(text: String, kind: String = "blue", font_size: int = 22, min_size: Vector2 = Vector2(120, 76)) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var tex: Texture2D = BTN_BLUE
	var mx := 48
	var my := 40
	var outline := Color(0.03, 0.18, 0.45)
	if kind == "pink":
		tex = BTN_PINK
		outline = Color(0.45, 0.04, 0.24)
	elif kind == "green":
		tex = BTN_GREEN
		mx = 74
		my = 54
		outline = Color(0.10, 0.32, 0.02)
	b.add_theme_stylebox_override("normal", _btn_tex_style(tex, mx, my))
	b.add_theme_stylebox_override("hover", _btn_tex_style(tex, mx, my, Color(1.12, 1.12, 1.12)))
	b.add_theme_stylebox_override("pressed", _btn_tex_style(tex, mx, my, Color(0.85, 0.85, 0.85)))
	b.add_theme_stylebox_override("hover_pressed", _btn_tex_style(tex, mx, my, Color(0.85, 0.85, 0.85)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_outline_color", outline)
	b.add_theme_constant_override("outline_size", 8)
	b.add_theme_font_size_override("font_size", font_size)
	add_bounce(b)
	return b


## زر دائري ملوّن مرسوم (مثل الإغلاق ✕ أو التشغيل ▶).
static func round_button(text: String, color: Color, d: float = 64.0, font_size: int = 28) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(d, d)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var mk := func(c: Color, depth: int) -> StyleBoxFlat:
		var s := StyleBoxFlat.new()
		s.bg_color = c
		s.set_corner_radius_all(int(d))
		s.border_color = Color(1, 1, 1, 0.95)
		s.set_border_width_all(4)
		s.border_width_bottom = depth
		s.shadow_color = Color(0, 0, 0, 0.35)
		s.shadow_size = 5
		s.shadow_offset = Vector2(0, 3)
		s.anti_aliasing = true
		return s
	b.add_theme_stylebox_override("normal", mk.call(color, 7))
	b.add_theme_stylebox_override("hover", mk.call(color.lightened(0.12), 7))
	b.add_theme_stylebox_override("pressed", mk.call(color.darkened(0.1), 4))
	b.add_theme_stylebox_override("hover_pressed", mk.call(color.darkened(0.1), 4))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_outline_color", color.darkened(0.5))
	b.add_theme_constant_override("outline_size", 6)
	b.add_theme_font_size_override("font_size", font_size)
	add_bounce(b)
	return b


static func add_bounce(c: Control) -> void:
	c.resized.connect(func() -> void: c.pivot_offset = c.size * 0.5)
	c.mouse_entered.connect(func() -> void:
		_scale(c, Vector2(1.06, 1.06), 0.12, Tween.TRANS_BACK)
		if AudioManager:
			AudioManager.play_sfx("button_hover"))
	c.mouse_exited.connect(func() -> void: _scale(c, Vector2.ONE, 0.12, Tween.TRANS_CUBIC))
	if c is BaseButton:
		(c as BaseButton).button_down.connect(func() -> void: _scale(c, Vector2(0.92, 0.92), 0.06, Tween.TRANS_CUBIC))
		(c as BaseButton).button_up.connect(func() -> void: _scale(c, Vector2.ONE, 0.25, Tween.TRANS_ELASTIC))


static func _scale(c: Control, to: Vector2, t: float, trans: int) -> void:
	if not c.is_inside_tree():
		return
	c.create_tween().set_trans(trans).set_ease(Tween.EASE_OUT).tween_property(c, "scale", to, t)


# ─────────────────────────── ترويسة الشاشات ───────────────────────────
## ترويسة: زر رجوع (يمين) + شريط عنوان بنفسجي (وسط) + عدّاد نجوم (يسار).
static func header(title_text: String, on_back: Callable) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, 116)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var ribbon := Control.new()
	ribbon.set_script(preload("res://src/ui/components/title_ribbon.gd"))
	ribbon.text = title_text
	ribbon.anchor_left = 0.5
	ribbon.anchor_right = 0.5
	ribbon.offset_left = -190
	ribbon.offset_right = 190
	ribbon.offset_top = 18
	ribbon.offset_bottom = 100
	bar.add_child(ribbon)

	var back := glossy_button("رجوع ➜", "blue", 20, Vector2(124, 74))
	back.anchor_left = 1.0
	back.anchor_right = 1.0
	back.offset_left = -144
	back.offset_right = -18
	back.offset_top = 22
	back.offset_bottom = 96
	back.pressed.connect(on_back)
	bar.add_child(back)

	var pill := star_pill(int(SaveSystem.data.get("stars", 0)) if SaveSystem else 0)
	pill.offset_left = 18
	pill.offset_top = 30
	bar.add_child(pill)
	return bar


static func star_pill(count: int) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.08, 0.30, 0.92)
	s.set_corner_radius_all(30)
	s.border_color = GOLD
	s.set_border_width_all(3)
	s.content_margin_left = 10
	s.content_margin_right = 18
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	s.shadow_color = Color(0, 0, 0, 0.4)
	s.shadow_size = 6
	s.anti_aliasing = true
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var icon := TextureRect.new()
	icon.texture = STAR
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(42, 48)
	h.add_child(icon)
	var l := label(str(count), 26, Color.WHITE, Color(0.35, 0.2, 0.0), 6)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	return p


## صف نجوم ★★☆ ذهبية/باهتة.
static func stars_row(earned: int, total: int = 3, size: int = 30) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in total:
		var on := i < earned
		var l := label("★", size, GOLD if on else Color(0.12, 0.16, 0.42, 0.85), Color(0.5, 0.28, 0.0) if on else Color(1, 1, 1, 0.35), 6)
		h.add_child(l)
	return h


## شريط تقدّم سميك بلون ذهبي.
static func progress_bar(ratio: float, height: float = 26.0) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.set_meta("ratio", 0.0)
	bar.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, bar.size)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.02, 0.03, 0.18, 0.75)
		bg.set_corner_radius_all(int(height * 0.5))
		bg.border_color = Color(1, 1, 1, 0.55)
		bg.set_border_width_all(2)
		bg.anti_aliasing = true
		bar.draw_style_box(bg, r)
		var k: float = bar.get_meta("ratio")
		if k > 0.001:
			var w := maxf(height, (r.size.x - 6) * k)
			# الامتلاء من اليمين (اتجاه القراءة العربية)
			var fr := Rect2(r.size.x - 3 - w, 3, w, height - 6)
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color(1.0, 0.72, 0.1)
			fill.set_corner_radius_all(int(height * 0.5))
			fill.anti_aliasing = true
			bar.draw_style_box(fill, fr)
			var hl := StyleBoxFlat.new()
			hl.bg_color = Color(1, 0.95, 0.6, 0.65)
			hl.set_corner_radius_all(int(height * 0.25))
			bar.draw_style_box(hl, Rect2(fr.position + Vector2(8, 3), Vector2(maxf(0.0, fr.size.x - 16), (height - 6) * 0.3))))
	var setter := func(v: float) -> void:
		bar.set_meta("ratio", v)
		bar.queue_redraw()
	var target := clampf(ratio, 0.0, 1.0)
	bar.tree_entered.connect(func() -> void:
		var tw := bar.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(setter, 0.0, target, 0.9).set_delay(0.25))
	return bar


# ─────────────────────────── حركة الدخول ───────────────────────────
## ظهور متتابع مرتدّ لعناصر قائمة.
static func stagger_in(items: Array, delay: float = 0.06, start: float = 0.1) -> void:
	var i := 0
	for c in items:
		var ctrl: Control = c
		ctrl.modulate.a = 0.0
		ctrl.scale = Vector2(0.85, 0.85)
		var d := start + i * delay
		var tw := ctrl.create_tween()
		tw.tween_interval(d)
		tw.tween_callback(func() -> void: ctrl.pivot_offset = ctrl.size * 0.5)
		tw.tween_property(ctrl, "modulate:a", 1.0, 0.18)
		tw.parallel().tween_property(ctrl, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		i += 1
