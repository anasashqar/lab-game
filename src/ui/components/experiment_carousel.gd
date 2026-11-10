extends Control

## دوّارة بطاقات التجارب الأفقية: بطاقة مركزية كبيرة وجاراتها مائلة خلفها،
## أسهم للتنقّل، نقاط مؤشّرة، سحب بالإصبع، وحركة نابضية ناعمة بين البطاقات.
## مؤثرات: ميلان مع السرعة، عمق (parallax) لرسمة البطاقة، لمعة تمرّ على البطاقة
## عند استقرارها، ونثرة نجوم صغيرة حولها.

signal selection_changed(experiment_id: String)
signal launch_requested(experiment_id: String)
signal moving
signal settled(experiment_id: String)

const CARD := preload("res://src/ui/components/experiment_card.tscn")
const ARROW := preload("res://src/ui/components/carousel_arrow.gd")
const CARD_SCRIPT := preload("res://src/ui/components/experiment_card.gd")

const CARD_SIZE := Vector2(350, 428)
const SPACING := 290.0
const SIDE_SCALE := 0.76
const DOTS_H := 44.0
const CORNER := 30.0

var ids: Array = []
var slots: Array = []        # Control حاوية لكل بطاقة
var cards: Array = []
var _icon_base: Array = []   # [offset_left, offset_right] لرسمة كل بطاقة

var pos: float = 0.0         # موضع مستمر (غير محدود، يلتفّ حول العدد)
var target: float = 0.0
var vel: float = 0.0
var current: int = 0

var _dragging: bool = false
var _moved: bool = false
var _press_x: float = 0.0
var _press_pos: float = 0.0
var _t: float = 0.0
var _dot_w: Array = []
var _prev_pos: float = 0.0
var _vis_vel: float = 0.0
var _resting: bool = false

var _shine: float = -1.0     # تقدّم اللمعة (‑1 = متوقفة)
var _particles: Array = []
var _fx: Control

var left_btn: Button
var right_btn: Button


func _ready() -> void:
	clip_contents = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_layout_arrows)


func setup(experiment_ids: Array, start_index: int = 0) -> void:
	ids = experiment_ids
	for s in slots:
		s.queue_free()
	slots.clear()
	cards.clear()
	_icon_base.clear()
	_dot_w.clear()
	var i := 1
	for id in ids:
		var slot := Control.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.size = CARD_SIZE
		slot.pivot_offset = CARD_SIZE * 0.5
		add_child(slot)
		var card := CARD.instantiate()
		card.title_font_size = 30
		slot.add_child(card)
		card.setup(id, "", i)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.custom_minimum_size = Vector2.ZERO
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.pivot_offset = CARD_SIZE * 0.5
		slots.append(slot)
		cards.append(card)
		_icon_base.append([card.icon_rect.offset_left, card.icon_rect.offset_right] if card.icon_rect else [0.0, 0.0])
		_dot_w.append(14.0)
		i += 1

	# طبقة المؤثرات فوق البطاقات
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.z_index = 30
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fx)
	_fx.draw.connect(_draw_fx)

	left_btn = Button.new()
	left_btn.set_script(ARROW)
	left_btn.direction = -1
	add_child(left_btn)
	left_btn.pressed.connect(func() -> void: step(-1))
	right_btn = Button.new()
	right_btn.set_script(ARROW)
	right_btn.direction = 1
	add_child(right_btn)
	right_btn.pressed.connect(func() -> void: step(1))
	_layout_arrows()

	current = clampi(start_index, 0, ids.size() - 1)
	pos = current
	target = current
	_prev_pos = pos
	_apply_selection(false)
	_layout_cards()


func _layout_arrows() -> void:
	if left_btn == null:
		return
	var cy := (size.y - DOTS_H) * 0.5 - 40.0
	left_btn.position = Vector2(-2, cy)
	right_btn.position = Vector2(size.x - 78, cy)


func current_id() -> String:
	return ids[current] if not ids.is_empty() else ""


# ─────────────────────────── التنقّل ───────────────────────────
func step(dir: int) -> void:
	go_to(int(round(target)) + dir)


func go_to(t: int) -> void:
	target = t
	var idx := posmod(t, ids.size())
	if idx != current:
		current = idx
		_apply_selection(true)


func _apply_selection(with_sound: bool) -> void:
	for k in cards.size():
		cards[k].set_selected(k == current)
	if with_sound and AudioManager:
		AudioManager.play_sfx("card_select", 1.0, 0.06)
	selection_changed.emit(current_id())


func _wrapped(i: int, p: float) -> float:
	var n := float(ids.size())
	return fposmod(i - p + n * 0.5, n) - n * 0.5


# ─────────────────────────── الحركة ───────────────────────────
func _process(delta: float) -> void:
	if ids.is_empty():
		return
	_t += delta
	var dt := minf(delta, 1.0 / 30.0)
	if not _dragging:
		# نابض خفيف التخميد: ارتداد بسيط عند الوصول
		var a := (target - pos) * 170.0 - vel * 22.0
		vel += a * dt
		pos += vel * dt
		if absf(target - pos) < 0.0005 and absf(vel) < 0.001:
			pos = target
			vel = 0.0
	# سرعة مرئية (تشمل السحب) لميلان البطاقات
	var inst := (pos - _prev_pos) / maxf(dt, 0.001)
	_prev_pos = pos
	_vis_vel = lerpf(_vis_vel, inst, minf(1.0, dt * 10.0))

	# كشف الاستقرار/الحركة
	var rest := not _dragging and absf(target - pos) < 0.02 and absf(vel) < 0.08
	if rest and not _resting:
		_resting = true
		_on_settle()
	elif not rest and _resting:
		_resting = false
		_shine = -1.0
		moving.emit()

	for k in _dot_w.size():
		_dot_w[k] = lerpf(_dot_w[k], 38.0 if k == current else 14.0, minf(1.0, dt * 12.0))
	if _shine >= 0.0:
		_shine += dt / 0.75
		if _shine > 1.0:
			_shine = -1.0
	for p in _particles:
		p["life"] -= dt
		p["pos"] += p["vel"] * dt
		p["vel"] *= 0.94
		p["rot"] += p["spin"] * dt
	_particles = _particles.filter(func(x): return x["life"] > 0.0)
	_layout_cards()
	queue_redraw()
	_fx.queue_redraw()


func _center() -> Vector2:
	return Vector2(size.x * 0.5, (size.y - DOTS_H) * 0.5 + 6.0)


func _layout_cards() -> void:
	if slots.is_empty():
		return
	var center := _center()
	var lean := clampf(-_vis_vel * 0.045, -0.16, 0.16)
	for k in slots.size():
		var slot: Control = slots[k]
		var d := _wrapped(k, pos)
		var ad := absf(d)
		var near := minf(ad, 1.0)
		var far := maxf(0.0, ad - 1.0)
		var sc := lerpf(1.0, SIDE_SCALE, near) * (1.0 - far * 0.18)
		var x := center.x + signf(d) * (near * SPACING + far * SPACING * 0.55)
		var y := center.y + near * 26.0 + far * 18.0
		# قوس خفيف: البطاقة المركزية تطفو قليلاً
		y += sin(_t * 1.6) * 3.0 * (1.0 - near)
		slot.position = Vector2(x, y) - CARD_SIZE * 0.5
		slot.scale = Vector2(sc, sc)
		slot.rotation = clampf(d, -1.0, 1.0) * 0.08 + lean
		var bright := 1.0 - near * 0.32
		slot.modulate = Color(bright, bright, bright * 1.03, clampf(1.9 - ad, 0.0, 1.0))
		slot.visible = ad < 1.95
		slot.z_index = 10 - int(round(ad * 4.0))
		# عمق: الرسمة تنزاح عكس الحركة
		var card: Control = cards[k]
		if card.icon_rect:
			var shift := clampf(d, -1.5, 1.5) * -24.0
			card.icon_rect.offset_left = _icon_base[k][0] + shift
			card.icon_rect.offset_right = _icon_base[k][1] + shift
	if left_btn:
		left_btn.z_index = 20
		right_btn.z_index = 20


func _on_settle() -> void:
	_shine = 0.0
	var c := _center()
	var cfg: Dictionary = CARD_SCRIPT.CONFIGS.get(ids[current], {})
	var glow: Color = cfg.get("glow_color", Color(0.4, 0.8, 1.0))
	for i in 18:
		var side := randi() % 4
		var p := Vector2.ZERO
		var hx := CARD_SIZE.x * 0.5
		var hy := CARD_SIZE.y * 0.5
		match side:
			0:
				p = Vector2(randf_range(-hx, hx), -hy)
			1:
				p = Vector2(randf_range(-hx, hx), hy)
			2:
				p = Vector2(-hx, randf_range(-hy, hy))
			_:
				p = Vector2(hx, randf_range(-hy, hy))
		var dir := p.normalized()
		_particles.append({
			"pos": c + p,
			"vel": dir * randf_range(90.0, 220.0),
			"life": randf_range(0.5, 0.9),
			"max": 0.9,
			"size": randf_range(6.0, 12.0),
			"rot": randf() * TAU,
			"spin": randf_range(-4.0, 4.0),
			"col": [Color(1, 0.86, 0.3), Color.WHITE, Color(glow.r, glow.g, glow.b)][i % 3],
		})
	if AudioManager:
		AudioManager.play_sfx("sparkle", 1.15, 0.05, -12.0)
	settled.emit(current_id())


# ─────────────────────────── الرسم ───────────────────────────
func _draw() -> void:
	if ids.is_empty():
		return
	var center := _center()
	# توهّج خلف البطاقة المركزية بلون التجربة
	var cfg: Dictionary = CARD_SCRIPT.CONFIGS.get(ids[current], {})
	var glow: Color = cfg.get("glow_color", Color(0.3, 0.7, 1.0, 0.9))
	var pulse := 0.85 + sin(_t * 2.4) * 0.15
	for i in 6:
		var r := CARD_SIZE.x * (0.42 + i * 0.07) * pulse
		draw_circle(center, r, Color(glow.r, glow.g, glow.b, 0.05), true, -1.0, true)
	# أشعة دوّارة ناعمة
	for i in 12:
		var a := _t * 0.22 + TAU * i / 12.0
		var p1 := center + Vector2(cos(a - 0.05), sin(a - 0.05)) * 70.0
		var p2 := center + Vector2(cos(a), sin(a)) * CARD_SIZE.y * 0.66
		var p3 := center + Vector2(cos(a + 0.05), sin(a + 0.05)) * 70.0
		draw_colored_polygon(PackedVector2Array([p1, p2, p3]), Color(1, 1, 1, 0.04))
	# ظل بيضاوي تحت البطاقة المركزية
	var shadow := PackedVector2Array()
	for i in 32:
		var a2 := TAU * i / 32.0
		shadow.append(center + Vector2(0, CARD_SIZE.y * 0.5 + 18) + Vector2(cos(a2) * CARD_SIZE.x * 0.42, sin(a2) * 14.0))
	draw_colored_polygon(shadow, Color(0, 0, 0.1, 0.28))
	# النقاط
	var total := 0.0
	for w in _dot_w:
		total += w
	total += (ids.size() - 1) * 10.0
	var x := (size.x - total) * 0.5
	var y := size.y - DOTS_H * 0.5 - 4.0
	for k in ids.size():
		var w: float = _dot_w[k]
		var r := Rect2(x, y - 7, w, 14)
		var col := Color(1.0, 0.82, 0.18) if k == current else Color(0.55, 0.72, 1.0, 0.75)
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_corner_radius_all(7)
		sb.border_color = Color(1, 1, 1, 0.9) if k == current else Color(0.15, 0.3, 0.7, 0.9)
		sb.set_border_width_all(2)
		sb.shadow_color = Color(0, 0, 0, 0.3)
		sb.shadow_size = 3
		sb.anti_aliasing = true
		draw_style_box(sb, r)
		x += w + 10.0


## يرسم فوق البطاقات: لمعة مائلة تعبر البطاقة المركزية + نثرة نجوم.
func _draw_fx() -> void:
	if ids.is_empty():
		return
	if _shine >= 0.0:
		var slot: Control = slots[current]
		var xf := slot.get_transform()
		var card_poly := _rounded_rect_poly(Rect2(Vector2(6, 6), CARD_SIZE - Vector2(12, 12)), CORNER)
		var k := _shine * 1.6 - 0.3
		var bx := k * CARD_SIZE.x
		var band := PackedVector2Array([
			Vector2(bx - 40, -20), Vector2(bx + 10, -20),
			Vector2(bx - 120, CARD_SIZE.y + 20), Vector2(bx - 170, CARD_SIZE.y + 20)])
		var a := sin(clampf(_shine, 0.0, 1.0) * PI) * 0.38
		for poly in Geometry2D.intersect_polygons(band, card_poly):
			var tp := PackedVector2Array()
			for v in poly:
				tp.append(xf * v)
			_fx.draw_colored_polygon(tp, Color(1, 1, 1, a))
	for p in _particles:
		var life_k: float = clampf(p["life"] / p["max"], 0.0, 1.0)
		var s: float = p["size"] * (0.4 + life_k * 0.6)
		var col: Color = p["col"]
		col.a = life_k
		_sparkle(p["pos"], s, p["rot"], col)


func _sparkle(c: Vector2, s: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := rot + TAU * i / 8.0
		var r := s if i % 2 == 0 else s * 0.32
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	_fx.draw_colored_polygon(pts, col)


static func _rounded_rect_poly(r: Rect2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var corners := [
		[r.position + Vector2(r.size.x - rad, rad), -PI * 0.5],
		[r.position + Vector2(r.size.x - rad, r.size.y - rad), 0.0],
		[r.position + Vector2(rad, r.size.y - rad), PI * 0.5],
		[r.position + Vector2(rad, rad), PI],
	]
	for c in corners:
		for i in 7:
			var a: float = c[1] + (PI * 0.5) * i / 6.0
			pts.append(c[0] + Vector2(cos(a), sin(a)) * rad)
	return pts


func _dot_at(p: Vector2) -> int:
	var total := 0.0
	for w in _dot_w:
		total += w
	total += (ids.size() - 1) * 10.0
	var x := (size.x - total) * 0.5
	var y := size.y - DOTS_H * 0.5 - 4.0
	for k in ids.size():
		if Rect2(x - 4, y - 14, _dot_w[k] + 8, 28).has_point(p):
			return k
		x += _dot_w[k] + 10.0
	return -1


# ─────────────────────────── الإدخال (سحب + نقر) ───────────────────────────
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = true
			_moved = false
			_press_x = event.position.x
			_press_pos = pos
			vel = 0.0
			accept_event()
		elif _dragging:
			_dragging = false
			if _moved:
				var dx: float = event.position.x - _press_x
				var t := int(round(pos))
				if t == int(round(_press_pos)) and absf(dx) > 45.0:
					t -= int(signf(dx))
				vel = _vis_vel * 0.5
				go_to(t)
			else:
				_tap(event.position)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var dx2: float = event.position.x - _press_x
		if absf(dx2) > 10.0:
			_moved = true
		if _moved:
			pos = _press_pos - dx2 / SPACING
			target = pos
			var idx := posmod(int(round(pos)), ids.size())
			if idx != current:
				current = idx
				_apply_selection(true)
		accept_event()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN or event.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			step(1)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_LEFT:
			step(-1)
			accept_event()


func _tap(p: Vector2) -> void:
	var dot := _dot_at(p)
	if dot >= 0:
		go_to(int(round(target)) + int(round(_wrapped(dot, target))))
		return
	# البطاقة المركزية أولاً ثم الجانبيتان
	var order: Array = range(slots.size())
	order.sort_custom(func(a, b): return absf(_wrapped(a, pos)) < absf(_wrapped(b, pos)))
	for k in order:
		var slot: Control = slots[k]
		if not slot.visible:
			continue
		var local := slot.get_global_transform().affine_inverse() * (get_global_transform() * p)
		if Rect2(Vector2.ZERO, CARD_SIZE).has_point(local):
			if k == current:
				_bounce(slot)
				launch_requested.emit(ids[k])
			else:
				go_to(int(round(target)) + int(round(_wrapped(k, target))))
			return


func _bounce(slot: Control) -> void:
	var card: Control = slot.get_child(0)
	var tw := card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "scale", Vector2(0.92, 0.92), 0.07)
	tw.tween_property(card, "scale", Vector2(1.08, 1.08), 0.14)


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_right"):
		step(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		step(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept"):
		launch_requested.emit(current_id())
		get_viewport().set_input_as_handled()
