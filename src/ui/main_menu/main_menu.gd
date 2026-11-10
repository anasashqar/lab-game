extends Control

@onready var carousel: Control             = $MainCanvas/GridPanel/Carousel
@onready var settings_btn: TextureButton   = $MainCanvas/SettingsButton
@onready var trophy_btn: TextureButton     = $MainCanvas/TrophyButton
@onready var log_btn: TextureButton        = $MainCanvas/BottomBar/LogButton
@onready var main_btn: TextureButton       = $MainCanvas/BottomBar/MainActionButton
@onready var ach_btn: TextureButton        = $MainCanvas/BottomBar/AchievementsButton
@onready var flask_icon: TextureRect       = $MainCanvas/BottomBar/MainActionButton/FlaskIcon
@onready var settings_dialog: Control      = $SettingsDialog
@onready var boy: TextureRect              = $MainCanvas/BoyScientist
@onready var monster: TextureRect          = $MainCanvas/PurpleMonster

const Guide := preload("res://src/ui/main_menu/mascot_guide.gd")

var selected_id: String = ""
var guide: Node
var _launching: bool = false

func _ready() -> void:
	settings_btn.pressed.connect(_on_settings)
	settings_btn.mouse_entered.connect(_on_settings_hover)
	settings_btn.mouse_exited.connect(_on_settings_unhover)

	if trophy_btn:
		trophy_btn.pressed.connect(_on_ach)
		trophy_btn.mouse_entered.connect(func(): _hover(trophy_btn))
		trophy_btn.mouse_exited.connect(func(): _unhover(trophy_btn))

	log_btn.pressed.connect(_on_log)
	log_btn.mouse_entered.connect(_on_log_hover)
	log_btn.mouse_exited.connect(_on_log_unhover)

	main_btn.pressed.connect(_on_main_action)
	main_btn.mouse_entered.connect(_on_main_hover)
	main_btn.mouse_exited.connect(_on_main_unhover)

	ach_btn.pressed.connect(_on_ach)
	ach_btn.mouse_entered.connect(_on_ach_hover)
	ach_btn.mouse_exited.connect(_on_ach_unhover)

	if boy:
		boy.gui_input.connect(func(ev): _on_mascot_input(ev, boy))
	if monster:
		monster.gui_input.connect(_on_monster_input)

	guide = Guide.new()
	add_child(guide)
	guide.setup(monster, $MainCanvas)

	_populate()
	_start_mascots()
	_start_flask_idle()

	if AudioManager:
		AudioManager.play_default_bgm()

func _on_mascot_input(ev: InputEvent, mascot: TextureRect) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		if AudioManager:
			AudioManager.play_sfx("mascot_boing", 1.0, 0.08)
		var tw = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(mascot, "scale", Vector2(1.22, 0.82), 0.08)
		tw.tween_property(mascot, "scale", Vector2(0.92, 1.15), 0.12)
		tw.tween_property(mascot, "scale", Vector2(1.0, 1.0), 0.15)

# «بنفوش» يتولّى ردّ فعله بنفسه (دغدغة عند ٥ ضغطات خلال ٣ ثوانٍ)
func _on_monster_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
		guide.on_tap()

func _on_settings_hover() -> void:
	_hover(settings_btn)

func _on_settings_unhover() -> void:
	_unhover(settings_btn)

func _on_log_hover() -> void:
	_hover(log_btn)

func _on_log_unhover() -> void:
	_unhover(log_btn)

func _on_main_hover() -> void:
	_hover(main_btn)
	if flask_icon:
		var tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(flask_icon, "scale", Vector2(1.18, 1.18), 0.12)
		tw.parallel().tween_property(flask_icon, "rotation", 0.34, 0.12)

func _on_main_unhover() -> void:
	_unhover(main_btn)
	if flask_icon:
		var tw = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(flask_icon, "scale", Vector2(1.0, 1.0), 0.12)
		tw.parallel().tween_property(flask_icon, "rotation", 0.20, 0.12)

func _on_ach_hover() -> void:
	_hover(ach_btn)

func _on_ach_unhover() -> void:
	_unhover(ach_btn)

func _hover(b: Control) -> void:
	if AudioManager:
		AudioManager.play_sfx("button_hover")
	var tw = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", Vector2(1.06, 1.06), 0.12)

func _unhover(b: Control) -> void:
	var tw = create_tween()
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "scale", Vector2(1.0, 1.0), 0.12)

# حركة خمول هادئة للعالِم الصغير: طفو خفيف فقط (بدون تكبير وتصغير).
# «بنفوش» له حلقة خمول خاصة (تنفّس خفيف) داخل mascot_guide.
func _start_mascots() -> void:
	if boy:
		var y0: float = boy.position.y
		var tw_boy = create_tween().set_loops()
		tw_boy.set_trans(Tween.TRANS_SINE)
		tw_boy.set_ease(Tween.EASE_IN_OUT)
		tw_boy.tween_property(boy, "position:y", y0 - 4.0, 2.4)
		tw_boy.tween_property(boy, "position:y", y0, 2.4)

func _start_flask_idle() -> void:
	if flask_icon:
		var tw = create_tween().set_loops()
		tw.set_trans(Tween.TRANS_SINE)
		tw.set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(flask_icon, "rotation", 0.12, 1.4)
		tw.tween_property(flask_icon, "rotation", 0.28, 1.4)

func _populate() -> void:
	carousel.selection_changed.connect(_on_selection_changed)
	carousel.launch_requested.connect(_launch)
	carousel.moving.connect(guide.on_cards_moving)
	carousel.settled.connect(guide.on_card_settled)
	var ids: Array = GameManager.EXPERIMENTS.keys()
	var start: int = max(0, ids.find(GameManager.last_experiment_id))
	carousel.setup(ids, start)
	selected_id = carousel.current_id()

func _on_selection_changed(exp_id: String) -> void:
	selected_id = exp_id

func _on_main_action() -> void:
	var target: String = ""
	if selected_id != "":
		target = selected_id
	elif GameManager.EXPERIMENTS.size() > 0:
		target = GameManager.EXPERIMENTS.keys()[0]
	if target != "":
		_launch(target)

func _launch(exp_id: String) -> void:
	if _launching:
		return
	_launching = true
	if AudioManager:
		AudioManager.play_sfx("card_open")
	# قفز بسعادة + «هيّا نلبس النظارة ونبدأ!» ثم ندخل التجربة
	guide.say_launch()
	await get_tree().create_timer(0.9).timeout
	GameManager.start_experiment(exp_id)

func _on_ach() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	GameManager.change_scene("res://src/ui/achievements_screen/achievements_screen.tscn")

func _on_log() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	GameManager.change_scene("res://src/ui/experiment_log/experiment_log.tscn")

func _on_settings() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	if settings_dialog:
		settings_dialog.popup_centered()
