extends Control

## طاولة المختبر التي تتّكئ عليها الشخصيتان في الواجهة الرئيسية.
## part = "back": سطح الطاولة (يُرسم خلف الشخصيتين) + ظلال تلامس الأيدي.
## part = "front": الحافة الأمامية اللامعة + الواجهة (تُرسم أمامهما وتغطي أسفل الصورتين).

@export_enum("back", "front") var part: String = "back"
@export var top_y: float = 452.0      # الحافة الخلفية لسطح الطاولة
@export var lip_y: float = 480.0      # بداية الحافة الأمامية
@export var lip_h: float = 18.0
@export var face_fade_to: float = 1090.0
## مواضع ظلال التلامس تحت الأيدي (x، عرض)
@export var contact_shadows: Array[Vector2] = [Vector2(120, 150), Vector2(300, 70), Vector2(470, 70), Vector2(640, 70)]

const X0 := -500.0
const X1 := 1220.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if part == "back":
		_draw_top()
	else:
		_draw_front()


func _draw_top() -> void:
	# سطح الطاولة بمنظور بسيط: أفتح في الخلف وأغمق قرب الحافة
	var back := Color(0.50, 0.56, 1.0)
	var near := Color(0.33, 0.38, 0.90)
	draw_polygon(PackedVector2Array([Vector2(X0, top_y), Vector2(X1, top_y), Vector2(X1, lip_y + 2), Vector2(X0, lip_y + 2)]),
		PackedColorArray([back, back, near, near]))
	# خط ضوء على الحافة الخلفية
	draw_line(Vector2(X0, top_y), Vector2(X1, top_y), Color(0.80, 0.88, 1.0, 0.9), 2.0)
	# انعكاسات خفيفة على السطح
	for i in 5:
		var x := 40.0 + i * 160.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, top_y + 4), Vector2(x + 70, top_y + 4), Vector2(x + 40, lip_y - 2), Vector2(x - 30, lip_y - 2)]),
			Color(1, 1, 1, 0.07))
	# ظلال التلامس تحت الأيدي
	for s in contact_shadows:
		var pts := PackedVector2Array()
		for k in 24:
			var a := TAU * k / 24.0
			pts.append(Vector2(s.x + cos(a) * s.y * 0.5, lip_y - 3 + sin(a) * 6.0))
		draw_colored_polygon(pts, Color(0.05, 0.03, 0.25, 0.30))


func _draw_front() -> void:
	# الواجهة الأمامية (تتلاشى نحو الأسفل كي تظهر أرضية المختبر)
	var face_top := lip_y + lip_h
	var c0 := Color(0.13, 0.16, 0.50, 0.96)
	var c1 := Color(0.08, 0.10, 0.34, 0.0)
	draw_polygon(PackedVector2Array([Vector2(X0, face_top), Vector2(X1, face_top), Vector2(X1, face_fade_to), Vector2(X0, face_fade_to)]),
		PackedColorArray([c0, c0, c1, c1]))
	# شريط ضوئي نيوني تحت الحافة (طابع مختبر)
	draw_rect(Rect2(X0, face_top + 10, X1 - X0, 4), Color(0.35, 0.85, 1.0, 0.55))
	draw_rect(Rect2(X0, face_top + 8, X1 - X0, 8), Color(0.35, 0.85, 1.0, 0.12))
	# ظل الحافة على الواجهة
	draw_polygon(PackedVector2Array([Vector2(X0, face_top), Vector2(X1, face_top), Vector2(X1, face_top + 18), Vector2(X0, face_top + 18)]),
		PackedColorArray([Color(0, 0, 0.1, 0.45), Color(0, 0, 0.1, 0.45), Color(0, 0, 0.1, 0.0), Color(0, 0, 0.1, 0.0)]))
	# الحافة الأمامية الدائرية اللامعة (bullnose)
	var lip_top := Color(0.70, 0.78, 1.0)
	var lip_mid := Color(0.42, 0.50, 0.98)
	var lip_bot := Color(0.22, 0.26, 0.72)
	var mid := lip_y + lip_h * 0.45
	draw_polygon(PackedVector2Array([Vector2(X0, lip_y), Vector2(X1, lip_y), Vector2(X1, mid), Vector2(X0, mid)]),
		PackedColorArray([lip_top, lip_top, lip_mid, lip_mid]))
	draw_polygon(PackedVector2Array([Vector2(X0, mid), Vector2(X1, mid), Vector2(X1, face_top), Vector2(X0, face_top)]),
		PackedColorArray([lip_mid, lip_mid, lip_bot, lip_bot]))
	draw_line(Vector2(X0, lip_y + 1), Vector2(X1, lip_y + 1), Color(1, 1, 1, 0.85), 2.0)
	draw_line(Vector2(X0, face_top), Vector2(X1, face_top), Color(0.05, 0.05, 0.25, 0.8), 2.0)
