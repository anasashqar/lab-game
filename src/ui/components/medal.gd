extends Control

## ميدالية إنجاز مرسومة: ذهبية بأشعة دوّارة إذا كانت مفتوحة، وقفل داكن إذا كانت مقفلة.

@export var emoji: String = "🏆"
@export var unlocked: bool = false

var _t: float = 0.0
var _icon: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon = Label.new()
	_icon.text = emoji if unlocked else "🔒"
	_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_icon.add_theme_font_size_override("font_size", 46 if unlocked else 38)
	_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not unlocked:
		_icon.modulate = Color(1, 1, 1, 0.85)
	add_child(_icon)


func _process(delta: float) -> void:
	if unlocked:
		_t += delta
		queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 6.0
	if unlocked:
		# أشعة دوّارة
		for i in 12:
			var a := _t * 0.5 + TAU * i / 12.0
			var p1 := c + Vector2(cos(a - 0.09), sin(a - 0.09)) * r * 0.6
			var p2 := c + Vector2(cos(a), sin(a)) * (r + 10.0)
			var p3 := c + Vector2(cos(a + 0.09), sin(a + 0.09)) * r * 0.6
			draw_colored_polygon(PackedVector2Array([p1, p2, p3]), Color(1, 0.95, 0.55, 0.35))
		# شريطا الميدالية
		draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.55, r * 0.4), c + Vector2(-r * 0.15, r * 0.6), c + Vector2(-r * 0.35, r * 1.25), c + Vector2(-r * 0.55, r * 1.05), c + Vector2(-r * 0.75, r * 1.2)]), Color(0.86, 0.18, 0.28))
		draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.55, r * 0.4), c + Vector2(r * 0.15, r * 0.6), c + Vector2(r * 0.35, r * 1.25), c + Vector2(r * 0.55, r * 1.05), c + Vector2(r * 0.75, r * 1.2)]), Color(0.2, 0.45, 0.95))
		draw_circle(c + Vector2(0, 4), r, Color(0.55, 0.30, 0.0), true, -1.0, true)
		draw_circle(c, r, Color(1.0, 0.72, 0.12), true, -1.0, true)
		draw_circle(c, r * 0.80, Color(1.0, 0.86, 0.35), true, -1.0, true)
		draw_arc(c, r * 0.80, 0, TAU, 48, Color(0.85, 0.55, 0.05), 3.0, true)
		draw_arc(c, r, 0, TAU, 48, Color(1, 1, 1, 0.9), 3.0, true)
		draw_arc(c, r * 0.62, PI * 1.1, PI * 1.6, 16, Color(1, 1, 1, 0.65), 4.0, true)
	else:
		draw_circle(c + Vector2(0, 4), r, Color(0, 0, 0, 0.3), true, -1.0, true)
		draw_circle(c, r, Color(0.16, 0.19, 0.38), true, -1.0, true)
		draw_circle(c, r * 0.80, Color(0.22, 0.26, 0.48), true, -1.0, true)
		var n := 24
		for i in n:
			if i % 2 == 0:
				var a0 := TAU * i / n
				draw_arc(c, r, a0, a0 + TAU / n, 4, Color(0.6, 0.68, 0.95, 0.8), 3.0, true)
