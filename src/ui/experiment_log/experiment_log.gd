extends Control

@onready var back_button: Button = $VBoxContainer/TopBar/BackButton
@onready var logs_container: VBoxContainer = $VBoxContainer/ScrollContainer/LogsList

func _ready() -> void:
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
		back_button.mouse_entered.connect(func():
			if AudioManager:
				AudioManager.play_sfx("button_hover")
		)
	populate_logs()

func _on_back_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("back")
	GameManager.open_main_menu()

func populate_logs() -> void:
	for child in logs_container.get_children():
		child.queue_free()
	
	for exp_id in GameManager.EXPERIMENTS:
		var info = GameManager.EXPERIMENTS[exp_id]
		var exp_data = SaveSystem.get_experiment_data(exp_id)
		var completed = exp_data.get("completed", false)
		var stars = exp_data.get("stars", 0)
		
		var panel = PanelContainer.new()
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 15)
		margin.add_theme_constant_override("margin_right", 15)
		margin.add_theme_constant_override("margin_top", 12)
		margin.add_theme_constant_override("margin_bottom", 12)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 15)
		
		var status_label = Label.new()
		status_label.text = "✅ مكتملة" if completed else "⏳ قيد الانتظار"
		status_label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.4) if completed else Color(0.7, 0.7, 0.7))
		
		var vbox = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var title_label = Label.new()
		title_label.text = info.get("title", "")
		title_label.add_theme_font_size_override("font_size", 18)
		
		var desc_label = Label.new()
		desc_label.text = info.get("description", "")
		desc_label.add_theme_font_size_override("font_size", 13)
		
		vbox.add_child(title_label)
		vbox.add_child(desc_label)
		
		var stars_label = Label.new()
		stars_label.text = "النجوم: " + str(stars) + "/3 ⭐"
		
		hbox.add_child(status_label)
		hbox.add_child(vbox)
		hbox.add_child(stars_label)
		margin.add_child(hbox)
		panel.add_child(margin)
		logs_container.add_child(panel)
