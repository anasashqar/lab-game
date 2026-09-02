extends Control

@onready var grid_container: GridContainer = $MainCanvas/GridPanel/GridMargin/GridContainer
@onready var settings_btn: TextureButton   = $MainCanvas/SettingsButton
@onready var trophy_btn: TextureButton     = $MainCanvas/TrophyButton
@onready var log_btn: TextureButton        = $MainCanvas/BottomBar/LogButton
@onready var main_btn: TextureButton       = $MainCanvas/BottomBar/MainActionButton
@onready var ach_btn: TextureButton        = $MainCanvas/BottomBar/AchievementsButton
@onready var flask_icon: TextureRect       = $MainCanvas/BottomBar/MainActionButton/FlaskIcon
@onready var settings_dialog: Window       = $SettingsDialog
@onready var boy: TextureRect              = $MainCanvas/BoyScientist
@onready var monster: TextureRect          = $MainCanvas/PurpleMonster

const CARD = preload("res://src/ui/components/experiment_card.tscn")

var selected_id: String = ""
var cards: Dictionary = {}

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
		monster.gui_input.connect(func(ev): _on_mascot_input(ev, monster))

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

func _start_mascots() -> void:
	if boy:
		var tw_boy = create_tween().set_loops()
		tw_boy.set_trans(Tween.TRANS_SINE)
		tw_boy.set_ease(Tween.EASE_IN_OUT)
		tw_boy.tween_property(boy, "scale", Vector2(1.04, 1.04), 2.2)
		tw_boy.tween_property(boy, "scale", Vector2(0.97, 0.97), 2.2)
	if monster:
		var tw_mon = create_tween().set_loops()
		tw_mon.set_trans(Tween.TRANS_SINE)
		tw_mon.set_ease(Tween.EASE_IN_OUT)
		tw_mon.tween_property(monster, "scale", Vector2(1.05, 1.05), 1.8)
		tw_mon.tween_property(monster, "scale", Vector2(0.96, 0.96), 1.8)

func _start_flask_idle() -> void:
	if flask_icon:
		var tw = create_tween().set_loops()
		tw.set_trans(Tween.TRANS_SINE)
		tw.set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(flask_icon, "rotation", 0.12, 1.4)
		tw.tween_property(flask_icon, "rotation", 0.28, 1.4)

func _populate() -> void:
	for c in grid_container.get_children():
		c.queue_free()
	cards.clear()
	var i: int = 1
	for exp_id in GameManager.EXPERIMENTS:
		var card = CARD.instantiate()
		grid_container.add_child(card)
		card.setup(exp_id, "", i)
		card.card_clicked.connect(_on_card)
		cards[exp_id] = card
		i += 1
	if cards.size() > 0:
		var first_id = GameManager.EXPERIMENTS.keys()[0]
		selected_id = first_id
		cards[first_id].set_selected(true)

func _on_card(exp_id: String) -> void:
	if selected_id == exp_id:
		_launch(exp_id)
	else:
		selected_id = exp_id
		for id in cards:
			cards[id].set_selected(id == exp_id)
		if AudioManager:
			AudioManager.play_sfx("card_select")
		_react_mascots()

func _react_mascots() -> void:
	for m in [boy, monster]:
		if m:
			var tw = create_tween()
			tw.set_trans(Tween.TRANS_BACK)
			tw.set_ease(Tween.EASE_OUT)
			tw.tween_property(m, "scale", Vector2(1.10, 1.10), 0.1)
			tw.tween_property(m, "scale", Vector2(1.0, 1.0), 0.16)

func _on_main_action() -> void:
	var target: String = ""
	if selected_id != "":
		target = selected_id
	elif GameManager.EXPERIMENTS.size() > 0:
		target = GameManager.EXPERIMENTS.keys()[0]
	if target != "":
		_launch(target)

func _launch(exp_id: String) -> void:
	if AudioManager:
		AudioManager.play_sfx("card_open")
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
