extends Control

## شريط عنوان بنفسجي بطرفين مطويّين (بنفس روح شريط شعار «مختبري») يُرسم بالكود.

@export var text: String = "":
	set(v):
		text = v
		queue_redraw()
@export var font_size: int = 32
@export var color: Color = Color(0.55, 0.27, 0.92)

var _t: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var bob := sin(_t * 1.6) * 1.5
	var tail := 34.0
	var band_h := h * 0.68
	var top := (h - band_h) * 0.5 + bob
	var dark := color.darkened(0.45)
	# الطرفان المطويّان (خلف الشريط)
	for side: float in [-1.0, 1.0]:
		var x0 := 0.0 if side == -1 else w
		var inner := x0 - side * (tail + 18.0)
		var ty := top + 14.0
		var outer := x0 + side * 6.0
		var notch := x0 - side * 12.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(inner, ty), Vector2(outer, ty), Vector2(notch, ty + band_h * 0.5),
			Vector2(outer, ty + band_h), Vector2(inner, ty + band_h)]), color.darkened(0.25))
		draw_colored_polygon(PackedVector2Array([
			Vector2(inner, ty + band_h), Vector2(x0 - side * tail, top + band_h), Vector2(inner, top + band_h)]), dark)
	# الشريط الرئيسي (منحني قليلاً)
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var n := 16
	var x_l := tail
	var x_r := w - tail
	for i in n + 1:
		var k := float(i) / n
		var x := lerpf(x_l, x_r, k)
		var arc := sin(k * PI) * -6.0
		pts.append(Vector2(x, top + arc))
		cols.append(color.lightened(0.18))
	for i in range(n, -1, -1):
		var k2 := float(i) / n
		var x2 := lerpf(x_l, x_r, k2)
		var arc2 := sin(k2 * PI) * -6.0
		pts.append(Vector2(x2, top + band_h + arc2))
		cols.append(color.darkened(0.08))
	draw_polygon(pts, cols)
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, Color(1, 1, 1, 0.9), 3.0, true)
	# لمعة
	draw_line(Vector2(x_l + 16, top + 7), Vector2(x_r - 16, top + 7), Color(1, 1, 1, 0.3), 3.0, true)
	# النص
	var font := get_theme_default_font()
	var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos := Vector2((w - ts.x) * 0.5, top + band_h * 0.5 + font_size * 0.36 - 4.0)
	draw_string_outline(font, pos + Vector2(0, 3), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 10, Color(0, 0, 0, 0.35))
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 9, color.darkened(0.6))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 0.97, 0.85))
