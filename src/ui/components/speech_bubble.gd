extends Control

## فقاعة كلام «بنفوش»: بيضاء بحدّ بنفسجي وذيل نحو المتكلّم، تظهر بارتداد وتُكتب حرفاً حرفاً.

const WIDTH := 262.0
const PAD := Vector2(16, 10)
const FONT_SIZE := 19
const TAIL_X := 64.0          # موضع الذيل من يسار الفقاعة
const TAIL_LEN := 24.0

var anchor_bottom_right: Vector2 = Vector2.ZERO   # زاوية الفقاعة اليمنى السفلى (بإحداثيات الأب)
var label: Label
var _tw: Tween
var _h: float = 60.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", Color(0.25, 0.09, 0.48))
	label.add_theme_constant_override("line_spacing", -4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	add_child(label)


func say(text: String) -> void:
	label.size = Vector2(WIDTH - PAD.x * 2.0, 10)
	label.text = text
	var lines := maxi(1, label.get_line_count())
	_h = lines * label.get_line_height() + PAD.y * 2.0 + (lines - 1) * -4.0
	size = Vector2(WIDTH, _h)
	position = anchor_bottom_right - size
	label.position = PAD
	label.size = Vector2(WIDTH - PAD.x * 2.0, _h - PAD.y * 2.0)
	pivot_offset = Vector2(TAIL_X, _h + TAIL_LEN)
	visible = true
	queue_redraw()
	if _tw and _tw.is_valid():
		_tw.kill()
	scale = Vector2(0.4, 0.4)
	modulate.a = 0.0
	label.visible_ratio = 0.0
	_tw = create_tween()
	_tw.set_parallel()
	_tw.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tw.tween_property(self, "modulate:a", 1.0, 0.15)
	_tw.tween_property(label, "visible_ratio", 1.0, clampf(text.length() * 0.028, 0.35, 1.4)).set_delay(0.12)


func hide_bubble() -> void:
	if not visible:
		return
	if _tw and _tw.is_valid():
		_tw.kill()
	_tw = create_tween().set_parallel()
	_tw.tween_property(self, "scale", Vector2(0.7, 0.7), 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tw.tween_property(self, "modulate:a", 0.0, 0.14)
	_tw.chain().tween_callback(func() -> void: visible = false)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, Vector2(WIDTH, _h))
	var tail := PackedVector2Array([Vector2(TAIL_X - 14, _h - 2), Vector2(TAIL_X + 16, _h - 2), Vector2(TAIL_X - 8, _h + TAIL_LEN)])
	# ظل
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(0.1, 0.0, 0.25, 0.28)
	sh.set_corner_radius_all(24)
	draw_style_box(sh, Rect2(r.position + Vector2(0, 5), r.size))
	# الذيل (حدّ ثم تعبئة)
	var tail_border := PackedVector2Array([tail[0] + Vector2(-3, 0), tail[1] + Vector2(3, 0), tail[2] + Vector2(-1, 4)])
	draw_colored_polygon(tail_border, Color(0.55, 0.27, 0.92))
	# الجسم
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1)
	sb.set_corner_radius_all(24)
	sb.border_color = Color(0.55, 0.27, 0.92)
	sb.set_border_width_all(3)
	sb.anti_aliasing = true
	draw_style_box(sb, r)
	draw_colored_polygon(tail, Color(1, 1, 1))
	# لمعة خفيفة
	var gl := StyleBoxFlat.new()
	gl.bg_color = Color(0.93, 0.89, 1.0, 0.7)
	gl.set_corner_radius_all(12)
	draw_style_box(gl, Rect2(Vector2(14, 6), Vector2(WIDTH * 0.35, 5)))
