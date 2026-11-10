extends Node

## «بنفوش» على شاشة اختيار التجربة — حسب «دليل سلوك المساعد الذكي»:
## • تظهر الفقاعة بعد استقرار البطاقة بـ ٠٫٤ ثانية، والسكرول السريع يلغيها.
## • تبقى حتى تتغيّر البطاقة. جملة تعريف أول مرة، ثم زيارة، ثم إنجاز.
## • يلتفت نحو البطاقة ويأخذ التعبير المحدّد لها (شارة تعبير + وضعية جسم).
## • ٥ ضغطات خلال ٣ ثوانٍ = «مضحك». زر «اختر تجربة» = قفز بسعادة + «هيّا نلبس النظارة ونبدأ!».
## ملاحظة: اللوحة الحالية صورة واحدة للشخصية؛ التعبيرات تُعرض كشارة + حركة،
## وعند توفّر صور التعبيرات تُضاف إلى EXPRESSION_TEXTURES فتتبدّل تلقائياً.

const Lines := preload("res://src/ui/main_menu/guide_lines.gd")
const Bubble := preload("res://src/ui/components/speech_bubble.gd")

const BADGES := {
	"happy": "😊", "surprised": "❗", "wink": "😉", "thinking": "❓", "wonder": "❓",
	"sad": "😢", "angry": "💢", "funny": "😆", "idea": "💡", "jump": "🎉",
	"flask": "🧪", "point": "👉", "read": "📖",
}

## مسارات صور التعبيرات (اختيارية) — مثال: "surprised": "res://assets/ui/characters/banfoosh/surprised.png"
const EXPRESSION_TEXTURES := {}

const SEEN_KEY := "guide_seen_cards"

var monster: TextureRect
var canvas: Control
var bubble: Control
var badge: Label

# وضعية متحرّكة تُركَّب كل إطار
var lean: float = 0.0
var hop: float = 0.0
var squash: Vector2 = Vector2.ONE
var wiggle: float = 0.0

var _base_pos: Vector2
var _base_tex: Texture2D
var _t: float = 0.0
var _token: int = 0
var _pose_tw: Tween
var _badge_tw: Tween
var _taps: Array = []
var _last_tickle: String = ""


func setup(monster_rect: TextureRect, parent_canvas: Control) -> void:
	monster = monster_rect
	canvas = parent_canvas
	_base_pos = monster.position
	_base_tex = monster.texture
	monster.pivot_offset = Vector2(monster.size.x * 0.5, monster.size.y * 0.92)

	bubble = Control.new()
	bubble.set_script(Bubble)
	bubble.z_index = 30
	canvas.add_child(bubble)
	bubble.anchor_bottom_right = Vector2(712, 236)

	badge = Label.new()
	badge.add_theme_font_size_override("font_size", 40)
	badge.add_theme_constant_override("outline_size", 10)
	badge.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.9))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	badge.z_index = 31
	canvas.add_child(badge)


func _process(delta: float) -> void:
	if monster == null:
		return
	_t += delta
	var breathe := 1.0 + sin(_t * 1.8) * 0.01
	monster.scale = Vector2(squash.x * (2.0 - breathe), squash.y * breathe)
	monster.rotation = lean + sin(_t * 26.0) * wiggle
	monster.position = _base_pos + Vector2(0, hop + sin(_t * 1.25) * 2.0)
	if badge.visible:
		badge.position = monster.position + Vector2(monster.size.x * 0.78, -6.0 + sin(_t * 3.0) * 3.0)
		badge.pivot_offset = badge.size * 0.5


# ─────────────────────────── أحداث البطاقات ───────────────────────────
func on_cards_moving() -> void:
	_token += 1
	bubble.hide_bubble()
	_hide_badge()
	_pose(0.0, 0.0, Vector2.ONE, 0.25)


func on_card_settled(exp_id: String) -> void:
	_token += 1
	var my := _token
	await get_tree().create_timer(0.4).timeout
	if my != _token or not is_inside_tree():
		return
	var cfg: Dictionary = Lines.CARDS.get(exp_id, {})
	if cfg.is_empty():
		return
	var info: Dictionary = SaveSystem.get_experiment_data(exp_id) if SaveSystem else {}
	var stars := int(info.get("stars", 0))
	var text: String
	var moods: Array = cfg["mood"]
	if bool(info.get("completed", false)):
		if stars >= 3:
			text = cfg["done"]
			moods = ["jump", "happy"]
		else:
			text = Lines.stars_line(stars)
			moods = ["wink"]
	elif _seen(exp_id):
		text = cfg["visit"]
	else:
		text = cfg["first"]
		_mark_seen(exp_id)
	_speak(text, moods, my)


func say_launch() -> void:
	_token += 1
	_speak(Lines.LAUNCH, ["jump"], _token)


func on_tap() -> void:
	var now := _t
	_taps.append(now)
	_taps = _taps.filter(func(x): return now - float(x) <= 3.0)
	if AudioManager:
		AudioManager.play_sfx("mascot_boing", 1.0, 0.08)
	if _taps.size() >= 5:
		_taps.clear()
		var options: Array = Lines.TICKLE.filter(func(x): return x != _last_tickle)
		_last_tickle = options[randi() % options.size()]
		_token += 1
		_speak(_last_tickle, ["funny"], _token)
	else:
		_boing()


# ─────────────────────────── الكلام والتعبيرات ───────────────────────────
func _speak(text: String, moods: Array, my: int) -> void:
	bubble.say(text)
	if AudioManager:
		AudioManager.play_sfx("bubble_pop", 1.1, 0.05, -4.0)
	for i in moods.size():
		if my != _token or not is_inside_tree():
			return
		_express(str(moods[i]))
		if i < moods.size() - 1:
			await get_tree().create_timer(0.75).timeout


func _express(mood: String) -> void:
	_show_badge(BADGES.get(mood, "😊"))
	if EXPRESSION_TEXTURES.has(mood):
		monster.texture = load(EXPRESSION_TEXTURES[mood])
	else:
		monster.texture = _base_tex
	match mood:
		"surprised":
			_jump(-18.0, 1)
			_pose(-0.04, 0.0, Vector2(0.97, 1.0), 0.3)
		"wonder", "thinking":
			_pose(-0.10, 0.0, Vector2(0.96, 1.0), 0.5)
		"idea":
			_jump(-12.0, 1)
			_pose(-0.05, 0.0, Vector2(0.97, 1.0), 0.3)
		"flask", "point":
			_pose(-0.09, -4.0, Vector2(0.96, 1.0), 0.4)
		"read":
			_pose(-0.04, 4.0, Vector2(0.97, 0.99), 0.4)
		"jump":
			_jump(-30.0, 2)
		"funny":
			wiggle = 0.07
			var tw := create_tween()
			tw.tween_property(self, "wiggle", 0.0, 1.0).set_trans(Tween.TRANS_SINE)
			_jump(-10.0, 1)
		"wink", "happy":
			_jump(-8.0, 1)
			_pose(-0.03, 0.0, Vector2.ONE, 0.3)
		_:
			_pose(0.0, 0.0, Vector2.ONE, 0.3)


func _pose(to_lean: float, to_hop: float, to_squash: Vector2, t: float) -> void:
	if _pose_tw and _pose_tw.is_valid():
		_pose_tw.kill()
	_pose_tw = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pose_tw.tween_property(self, "lean", to_lean, t)
	_pose_tw.tween_property(self, "hop", to_hop, t)
	_pose_tw.tween_property(self, "squash", to_squash, t)


func _jump(height: float, times: int) -> void:
	if _pose_tw and _pose_tw.is_valid():
		_pose_tw.kill()
	_pose_tw = create_tween()
	for i in times:
		_pose_tw.tween_property(self, "squash", Vector2(1.08, 0.9), 0.07)
		_pose_tw.tween_property(self, "hop", height, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_pose_tw.parallel().tween_property(self, "squash", Vector2(0.94, 1.08), 0.16)
		_pose_tw.tween_property(self, "hop", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_pose_tw.tween_property(self, "squash", Vector2(1.06, 0.93), 0.06)
		_pose_tw.tween_property(self, "squash", Vector2.ONE, 0.18).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _boing() -> void:
	if _pose_tw and _pose_tw.is_valid():
		_pose_tw.kill()
	_pose_tw = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_pose_tw.tween_property(self, "squash", Vector2(1.18, 0.84), 0.08)
	_pose_tw.tween_property(self, "squash", Vector2(0.93, 1.12), 0.12)
	_pose_tw.tween_property(self, "squash", Vector2.ONE, 0.3)


func _show_badge(emoji: String) -> void:
	badge.text = emoji
	badge.visible = true
	badge.reset_size()
	badge.pivot_offset = badge.size * 0.5
	if _badge_tw and _badge_tw.is_valid():
		_badge_tw.kill()
	badge.scale = Vector2(0.2, 0.2)
	badge.modulate.a = 1.0
	_badge_tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_badge_tw.tween_property(badge, "scale", Vector2.ONE, 0.3)


func _hide_badge() -> void:
	if not badge.visible:
		return
	if _badge_tw and _badge_tw.is_valid():
		_badge_tw.kill()
	_badge_tw = create_tween()
	_badge_tw.tween_property(badge, "modulate:a", 0.0, 0.12)
	_badge_tw.tween_callback(func() -> void: badge.visible = false)
	monster.texture = _base_tex


# ─────────────────────────── ذاكرة المشاهدة ───────────────────────────
func _seen(exp_id: String) -> bool:
	if not SaveSystem:
		return false
	return exp_id in SaveSystem.data.get(SEEN_KEY, [])


func _mark_seen(exp_id: String) -> void:
	if not SaveSystem:
		return
	var arr: Array = SaveSystem.data.get(SEEN_KEY, [])
	if not exp_id in arr:
		arr.append(exp_id)
		SaveSystem.data[SEEN_KEY] = arr
		SaveSystem.save_game()
