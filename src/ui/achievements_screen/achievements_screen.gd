extends Control

@onready var back_button: Button = $VBoxContainer/TopBar/BackButton
@onready var achievements_container: VBoxContainer = $VBoxContainer/ScrollContainer/AchievementsList
@onready var total_stars_label: Label = $VBoxContainer/TopBar/TotalStarsLabel

func _ready() -> void:
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
		back_button.mouse_entered.connect(func():
			if AudioManager:
				AudioManager.play_sfx("button_hover")
		)
	populate_achievements()

func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	GameManager.open_main_menu()

func populate_achievements() -> void:
	if total_stars_label:
		total_stars_label.text = "مجموع النجوم ⭐: " + str(SaveSystem.data.get("stars", 0))
	
	# مسح العناصر القديمة
	for child in achievements_container.get_children():
		child.queue_free()
	
	var achievements = AchievementsData.get_all_achievements()
	for ach_id in achievements:
		var info = achievements[ach_id]
		var is_unlocked = SaveSystem.is_achievement_unlocked(ach_id)
		
		var panel = PanelContainer.new()
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 15)
		margin.add_theme_constant_override("margin_right", 15)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 15)
		
		var status_icon = Label.new()
		status_icon.text = "🏆" if is_unlocked else "🔒"
		status_icon.add_theme_font_size_override("font_size", 28)
		
		var vbox = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var title_label = Label.new()
		title_label.text = info.get("title", "")
		title_label.add_theme_font_size_override("font_size", 18)
		if is_unlocked:
			title_label.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
		
		var desc_label = Label.new()
		desc_label.text = info.get("description", "")
		desc_label.add_theme_font_size_override("font_size", 14)
		
		vbox.add_child(title_label)
		vbox.add_child(desc_label)
		
		var reward_label = Label.new()
		reward_label.text = "+" + str(info.get("reward_stars", 1)) + " ⭐"
		reward_label.add_theme_font_size_override("font_size", 16)
		
		hbox.add_child(status_icon)
		hbox.add_child(vbox)
		hbox.add_child(reward_label)
		margin.add_child(hbox)
		panel.add_child(margin)
		achievements_container.add_child(panel)
