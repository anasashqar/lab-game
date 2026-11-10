extends Button

## زر سهم دائري لامع للتنقّل بين بطاقات التجارب (يُرسم بالكود).

@export var direction: int = 1  # 1 = يمين، -1 = يسار

var _t: float = 0.0
var _hovered: bool = false


func _ready() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(80, 80)
	size = custom_minimum_size
	pivot_offset = size * 0.5
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_enter)
	mouse_exited.connect(_on_exit)
	button_down.connect(_on_down)
	button_up.connect(_on_up)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _tw(to: Vector2, t: float, trans: int) -> void:
	var tw := create_tween().set_trans(trans).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", to, t)


func _on_enter() -> void:
	_hovered = true
	_tw(Vector2(1.12, 1.12), 0.14, Tween.TRANS_BACK)
	if AudioManager:
		AudioManager.play_sfx("button_hover")


func _on_exit() -> void:
	_hovered = false
	_tw(Vector2.ONE, 0.14, Tween.TRANS_CUBIC)


func _on_down() -> void:
	_tw(Vector2(0.86, 0.86), 0.06, Tween.TRANS_CUBIC)


func _on_up() -> void:
	_tw(Vector2(1.12, 1.12) if _hovered else Vector2.ONE, 0.22, Tween.TRANS_ELASTIC)


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5 - 4.0
	# ظل
	draw_circle(c + Vector2(0, 4), r, Color(0, 0, 0, 0.35), true, -1.0, true)
	# حلقة بيضاء خارجية
	draw_circle(c, r, Color(0.92, 0.97, 1.0), true, -1.0, true)
	# جسم أزرق متدرّج
	var inner := r - 4.0
	draw_circle(c, inner, Color(0.07, 0.30, 0.78), true, -1.0, true)
	draw_circle(c - Vector2(0, inner * 0.12), inner * 0.86, Color(0.15, 0.48, 0.95), true, -1.0, true)
	# لمعة علوية
	var gl := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		gl.append(c + Vector2(cos(a) * inner * 0.7, sin(a) * inner * 0.45 - inner * 0.22))
	draw_colored_polygon(gl, Color(1, 1, 1, 0.22))
	# السهم (يتحرّك بخفّة باتجاهه)
	var nudge := sin(_t * 4.0) * 3.0 * direction
	var s := inner * 0.42
	var tip := c + Vector2(s * 0.62 * direction + nudge, 0)
	var pts := PackedVector2Array([tip + Vector2(-s * direction, -s), tip, tip + Vector2(-s * direction, s)])
	draw_polyline(pts, Color(0.02, 0.12, 0.35, 0.45), 11.0, true)
	draw_polyline(pts, Color.WHITE, 8.0, true)
	draw_circle(pts[0], 4.0, Color.WHITE, true, -1.0, true)
	draw_circle(pts[1], 4.0, Color.WHITE, true, -1.0, true)
	draw_circle(pts[2], 4.0, Color.WHITE, true, -1.0, true)
	if disabled:
		draw_circle(c, r, Color(0.1, 0.1, 0.2, 0.45), true, -1.0, true)
