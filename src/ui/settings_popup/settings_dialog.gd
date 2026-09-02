extends Window

@onready var master_slider: HSlider = $MarginContainer/VBoxContainer/MasterVolume/HSlider
@onready var music_slider: HSlider = $MarginContainer/VBoxContainer/MusicVolume/HSlider
@onready var sfx_slider: HSlider = $MarginContainer/VBoxContainer/SFXVolume/HSlider
@onready var close_button: Button = $MarginContainer/VBoxContainer/CloseButton

func _ready() -> void:
	close_requested.connect(_on_close_requested)
	if close_button:
		close_button.pressed.connect(_on_close_requested)
	
	# قراءة القيم الحالية من SaveSystem
	var settings = SaveSystem.data.get("settings", {})
	if master_slider:
		master_slider.value = settings.get("master_volume", 1.0)
		master_slider.value_changed.connect(_on_master_slider_changed)
	if music_slider:
		music_slider.value = settings.get("music_volume", 0.8)
		music_slider.value_changed.connect(_on_music_slider_changed)
	if sfx_slider:
		sfx_slider.value = settings.get("sfx_volume", 1.0)
		sfx_slider.value_changed.connect(_on_sfx_slider_changed)

func _on_close_requested() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	hide()

func _on_master_slider_changed(value: float) -> void:
	SaveSystem.data["settings"]["master_volume"] = value
	if AudioManager:
		AudioManager.set_master_volume(value)
		AudioManager.play_sfx("slider_tick", 1.0, 0.0, -6.0)
	SaveSystem.save_game()

func _on_music_slider_changed(value: float) -> void:
	SaveSystem.data["settings"]["music_volume"] = value
	if AudioManager:
		AudioManager.set_music_volume(value)
	SaveSystem.save_game()

func _on_sfx_slider_changed(value: float) -> void:
	SaveSystem.data["settings"]["sfx_volume"] = value
	if AudioManager:
		AudioManager.set_sfx_volume(value)
		AudioManager.play_sfx("slider_tick", 1.0, 0.0, -6.0)
	SaveSystem.save_game()
