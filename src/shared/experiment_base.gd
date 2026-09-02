class_name ExperimentBase
extends Control

@export var experiment_id: String = ""
@export var experiment_title: String = "تجربة علمية"

@onready var title_label: Label = $TopBar/MarginContainer/HBoxContainer/TitleLabel
@onready var back_button: Button = $TopBar/MarginContainer/HBoxContainer/BackButton
@onready var restart_button: Button = $TopBar/MarginContainer/HBoxContainer/RestartButton
@onready var help_button: Button = $TopBar/MarginContainer/HBoxContainer/HelpButton

func _ready() -> void:
	if title_label:
		title_label.text = experiment_title
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)
	if help_button:
		help_button.pressed.connect(_on_help_pressed)

func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	GameManager.open_main_menu()

func _on_restart_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("button_click")
	get_tree().reload_current_scene()

func _on_help_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("bubble_pop")

func complete_experiment(stars: int, score: int = 0) -> void:
	if AudioManager:
		AudioManager.play_sfx("success")
	GameManager.finish_current_experiment(stars, score)
