extends CanvasLayer

@onready var menu_panel = $MenuPanel
@onready var continue_btn = $MenuPanel/ContinueButton
@onready var save_btn = $MenuPanel/SaveButton
@onready var settings_btn = $MenuPanel/SettingsButton
@onready var quit_btn = $MenuPanel/QuitButton

var is_paused = false
var save_screen = null
var settings_screen = null
var quit_warning_screen = null

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	self.layer = 10
	
	print("=== ИНИЦИАЛИЗАЦИЯ МЕНЮ ПАУЗЫ ===")
	
	if not menu_panel:
		print("✗ ОШИБКА: MenuPanel не найден в сцене!")
		return
	
	print("✓ MenuPanel найден")
	menu_panel.visible = false
	
	_connect_buttons()
	
	print("Меню паузы готово!")

func _connect_buttons():
	if continue_btn:
		if not continue_btn.pressed.is_connected(_on_continue_pressed):
			continue_btn.pressed.connect(_on_continue_pressed)
		print("✓ ContinueButton подключен")
	else:
		print("⚠ ContinueButton не найден")
	
	if save_btn:
		if not save_btn.pressed.is_connected(_on_save_pressed):
			save_btn.pressed.connect(_on_save_pressed)
		print("✓ SaveButton подключен")
	else:
		print("⚠ SaveButton не найден")
	
	if settings_btn:
		if not settings_btn.pressed.is_connected(_on_settings_pressed):
			settings_btn.pressed.connect(_on_settings_pressed)
		print("✓ SettingsButton подключен")
	else:
		print("⚠ SettingsButton не найден")
	
	if quit_btn:
		if not quit_btn.pressed.is_connected(_on_quit_pressed):
			quit_btn.pressed.connect(_on_quit_pressed)
		print("✓ QuitButton подключен")
	else:
		print("⚠ QuitButton не найден")

func _input(event):
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if save_screen != null or settings_screen != null or quit_warning_screen != null:
			_close_all_windows()
		else:
			toggle_pause()

func toggle_pause():
	if not menu_panel:
		return
	
	is_paused = !is_paused
	
	if is_paused:
		menu_panel.visible = true
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		print(">>> ИГРА НА ПАУЗЕ")
	else:
		menu_panel.visible = false
		get_tree().paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		print(">>> ИГРА ПРОДОЛЖЕНА")

func _on_continue_pressed():
	print("Кнопка 'Продолжить' нажата")
	toggle_pause()

# ============================================
# СОХРАНЕНИЕ
# ============================================

func _on_save_pressed():
	print("\n=== СОХРАНЕНИЕ ИГРЫ ===")
	
	if save_screen != null:
		print("⚠ Экран сохранений уже открыт")
		return
	
	menu_panel.visible = false
	
	var player = get_tree().get_first_node_in_group("player")
	var player_data = {}
	
	if player:
		player_data = {
			"scene": get_tree().current_scene.scene_file_path,
			"position": player.global_position,
			"health": player.health if player.has_method("get_health") else 100,
			"playtime": player.playtime if player.has_method("get_playtime") else 0,
			"score": player.score if player.has_method("get_score") else 0,
			"level": player.current_level if player.has_method("get_level") else 1,
			"evidence_count": player.evidence_count if player.has_method("get_evidence_count") else 0
		}
		print("✅ Данные игрока получены")
	
	_create_save_window(player_data)

func _create_save_window(player_data: Dictionary):
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 20
	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	
	var panel = Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250
	panel.offset_top = -200
	panel.offset_right = 250
	panel.offset_bottom = 200
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.12, 0.15, 0.95)
	panel_style.set_corner_radius_all(15)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color(0.4, 0.6, 0.8)
	panel.add_theme_stylebox_override("panel", panel_style)
	
	var title = Label.new()
	title.text = "СОХРАНЕНИЕ ИГРЫ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 15)
	title.size = Vector2(500, 40)
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	panel.add_child(title)
	
	var slots_container = VBoxContainer.new()
	slots_container.position = Vector2(20, 60)
	slots_container.size = Vector2(460, 180)
	panel.add_child(slots_container)
	
	for i in range(3):
		var slot = PanelContainer.new()
		slot.custom_minimum_size.y = 55
		
		var slot_style = StyleBoxFlat.new()
		slot_style.bg_color = Color(0.12, 0.15, 0.18, 0.95)
		slot_style.set_border_width_all(1)
		slot_style.border_color = Color(0.3, 0.3, 0.4)
		slot_style.set_corner_radius_all(8)
		slot.add_theme_stylebox_override("panel", slot_style)
		
		var hbox = HBoxContainer.new()
		slot.add_child(hbox)
		
		var info = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(info)
		
		var slot_title = Label.new()
		slot_title.text = "💾 ЯЧЕЙКА %d" % (i + 1)
		slot_title.add_theme_font_size_override("font_size", 14)
		slot_title.add_theme_color_override("font_color", Color(0.9, 0.8, 0.5))
		info.add_child(slot_title)
		
		var empty_label = Label.new()
		empty_label.text = "📭 ПУСТАЯ ЯЧЕЙКА"
		empty_label.add_theme_font_size_override("font_size", 11)
		empty_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		info.add_child(empty_label)
		
		var buttons_vbox = VBoxContainer.new()
		buttons_vbox.custom_minimum_size.x = 90
		hbox.add_child(buttons_vbox)
		
		var save_button = Button.new()
		save_button.text = "СОХРАНИТЬ"
		save_button.custom_minimum_size.y = 30
		save_button.pressed.connect(_on_save_to_slot.bind(i + 1, canvas_layer, player_data))
		buttons_vbox.add_child(save_button)
		
		slots_container.add_child(slot)
		
		if i < 2:
			var sep = HSeparator.new()
			sep.custom_minimum_size.y = 5
			slots_container.add_child(sep)
	
	var back_btn = Button.new()
	back_btn.text = "◀ НАЗАД"
	back_btn.position = Vector2(70, 270)
	back_btn.size = Vector2(100, 35)
	back_btn.pressed.connect(func(): 
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		save_screen = null
		if is_paused:
			menu_panel.visible = true
	)
	panel.add_child(back_btn)
	
	var new_game_btn = Button.new()
	new_game_btn.text = "✨ НОВАЯ ИГРА"
	new_game_btn.position = Vector2(280, 270)
	new_game_btn.size = Vector2(130, 35)
	new_game_btn.pressed.connect(func():
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		save_screen = null
		
		get_tree().paused = false
		
		var scenes_to_try = [
			"res://scenes/street.tscn",
			"res://scenes/crime_scene.tscn",
			"res://scenes/office.tscn",
			"res://menu.tscn",
			"res://scenes/menu.tscn"
		]
		
		var loaded = false
		for scene_path in scenes_to_try:
			if ResourceLoader.exists(scene_path):
				print("✅ Загружаем сцену:", scene_path)
				get_tree().change_scene_to_file(scene_path)
				loaded = true
				return
		
		if not loaded:
			print("❌ Нет доступных сцен для загрузки!")
			_go_to_main_menu()
	)
	panel.add_child(new_game_btn)
	
	canvas_layer.add_child(panel)
	get_tree().root.add_child(canvas_layer)
	save_screen = canvas_layer
	
	print("✅ Окно сохранения создано")

func _on_save_to_slot(slot_num: int, canvas_layer, player_data: Dictionary):
	print("Сохраняем в ячейку %d..." % slot_num)
	
	var save_data = {
		"scene": player_data.get("scene", ""),
		"position": player_data.get("position", Vector2(100, 100)),
		"timestamp": Time.get_unix_time_from_system(),
		"health": player_data.get("health", 100),
		"playtime": player_data.get("playtime", 0),
		"level": player_data.get("level", 1),
		"score": player_data.get("score", 0),
		"evidence_count": player_data.get("evidence_count", 0)
	}
	
	var file = FileAccess.open("user://save_slot_%d.dat" % slot_num, FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("✅ Сохранено в ячейку %d" % slot_num)
		
		await get_tree().create_timer(0.5).timeout
		
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		save_screen = null
		if is_paused:
			menu_panel.visible = true
	else:
		print("❌ Ошибка сохранения!")

# ============================================
# НАСТРОЙКИ
# ============================================

func _on_settings_pressed():
	print("\n=== ОТКРЫТИЕ НАСТРОЕК ===")
	
	if settings_screen != null:
		return
	
	menu_panel.visible = false
	
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 20
	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	
	var panel = Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -200
	panel.offset_top = -150
	panel.offset_right = 200
	panel.offset_bottom = 150
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.12, 0.15, 0.95)
	panel_style.set_corner_radius_all(15)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color(0.4, 0.6, 0.8)
	panel.add_theme_stylebox_override("panel", panel_style)
	
	var title = Label.new()
	title.text = "НАСТРОЙКИ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 15)
	title.size = Vector2(400, 40)
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	panel.add_child(title)
	
	var vol_label = Label.new()
	vol_label.text = "Громкость:"
	vol_label.position = Vector2(20, 70)
	vol_label.size = Vector2(360, 25)
	panel.add_child(vol_label)
	
	var volume_slider = HSlider.new()
	volume_slider.position = Vector2(20, 95)
	volume_slider.size = Vector2(360, 20)
	volume_slider.min_value = 0
	volume_slider.max_value = 100
	volume_slider.value = 70
	volume_slider.value_changed.connect(func(value):
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value / 100.0))
	)
	panel.add_child(volume_slider)
	
	var back_btn = Button.new()
	back_btn.text = "◀ НАЗАД"
	back_btn.position = Vector2(150, 230)
	back_btn.size = Vector2(100, 35)
	back_btn.pressed.connect(func():
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		settings_screen = null
		if is_paused:
			menu_panel.visible = true
	)
	panel.add_child(back_btn)
	
	canvas_layer.add_child(panel)
	get_tree().root.add_child(canvas_layer)
	settings_screen = canvas_layer
	
	print("✅ Окно настроек создано")

# ============================================
# ПРЕДУПРЕЖДЕНИЕ ПЕРЕД ВЫХОДОМ В МЕНЮ
# ============================================

func _on_quit_pressed():
	print("Кнопка 'Выйти в меню' нажата - показываем предупреждение")
	
	if quit_warning_screen != null:
		return
	
	menu_panel.visible = false
	
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 20
	canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	
	var panel = Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250
	panel.offset_top = -120
	panel.offset_right = 250
	panel.offset_bottom = 120
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.15, 0.08, 0.08, 0.95)
	panel_style.set_corner_radius_all(15)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color(0.8, 0.3, 0.3)
	panel.add_theme_stylebox_override("panel", panel_style)
	
	var title = Label.new()
	title.text = "⚠ ПРЕДУПРЕЖДЕНИЕ ⚠"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 20)
	title.size = Vector2(500, 40)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(1, 0.5, 0.3))
	panel.add_child(title)
	
	var warning_text = Label.new()
	warning_text.text = "Весь несохранённый прогресс будет потерян!"
	warning_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_text.position = Vector2(0, 70)
	warning_text.size = Vector2(500, 30)
	warning_text.add_theme_font_size_override("font_size", 16)
	warning_text.add_theme_color_override("font_color", Color(1, 0.8, 0.6))
	panel.add_child(warning_text)
	
	var warning_text2 = Label.new()
	warning_text2.text = "Вы уверены, что хотите выйти в главное меню?"
	warning_text2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_text2.position = Vector2(0, 95)
	warning_text2.size = Vector2(500, 30)
	warning_text2.add_theme_font_size_override("font_size", 14)
	warning_text2.add_theme_color_override("font_color", Color(0.9, 0.7, 0.5))
	panel.add_child(warning_text2)
	
	var cancel_btn = Button.new()
	cancel_btn.text = "◀ НЕТ, ОСТАТЬСЯ"
	cancel_btn.position = Vector2(40, 155)
	cancel_btn.size = Vector2(190, 35)
	cancel_btn.pressed.connect(func():
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		quit_warning_screen = null
		if is_paused:
			menu_panel.visible = true
	)
	
	var cancel_style = StyleBoxFlat.new()
	cancel_style.bg_color = Color(0.2, 0.2, 0.25)
	cancel_style.set_corner_radius_all(5)
	cancel_btn.add_theme_stylebox_override("normal", cancel_style)
	panel.add_child(cancel_btn)
	
	var confirm_btn = Button.new()
	confirm_btn.text = "ДА, ВЫЙТИ В МЕНЮ"
	confirm_btn.position = Vector2(260, 155)
	confirm_btn.size = Vector2(190, 35)
	confirm_btn.pressed.connect(func():
		print("Выход подтверждён - загружаем главное меню")
		
		if is_instance_valid(canvas_layer):
			canvas_layer.queue_free()
		quit_warning_screen = null
		
		get_tree().paused = false
		
		_close_all_windows()
		
		_go_to_main_menu()
	)
	
	var confirm_style = StyleBoxFlat.new()
	confirm_style.bg_color = Color(0.5, 0.1, 0.1)
	confirm_style.set_corner_radius_all(5)
	confirm_btn.add_theme_stylebox_override("normal", confirm_style)
	panel.add_child(confirm_btn)
	
	canvas_layer.add_child(panel)
	get_tree().root.add_child(canvas_layer)
	quit_warning_screen = canvas_layer
	
	print("✅ Окно предупреждения создано")

# ============================================
# ПЕРЕХОД В ГЛАВНОЕ МЕНЮ
# ============================================

func _go_to_main_menu():
	print("Загрузка главного меню...")
	
	var menu_paths = [
		"res://menu.tscn",
		"res://scenes/menu.tscn",
		"res://main_menu.tscn",
		"res://scenes/main_menu.tscn",
		"res://Menu.tscn",
		"res://scenes/Menu.tscn",
		"res://ui/menu.tscn",
		"res://UI/menu.tscn"
	]
	
	for menu_path in menu_paths:
		if ResourceLoader.exists(menu_path):
			print("✅ Найдено главное меню: ", menu_path)
			get_tree().change_scene_to_file.call_deferred(menu_path)
			return
	
	print("🔍 Ищем сцену с 'menu' в названии в папке scenes...")
	var scenes_dir = "res://scenes/"
	if DirAccess.dir_exists_absolute(scenes_dir):
		var dir = DirAccess.open(scenes_dir)
		if dir:
			dir.list_dir_begin()
			var file_name = dir.get_next()
			while file_name != "":
				if file_name.ends_with(".tscn") and ("menu" in file_name.to_lower() or "main" in file_name.to_lower()):
					var scene_path = scenes_dir + file_name
					print("✅ Найдена сцена меню: ", scene_path)
					get_tree().change_scene_to_file.call_deferred(scene_path)
					return
				file_name = dir.get_next()
			dir.list_dir_end()
	
	print("🔍 Ищем любую сцену с 'menu' в названии в корне...")
	var root_dir = DirAccess.open("res://")
	if root_dir:
		root_dir.list_dir_begin()
		var file_name = root_dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn") and ("menu" in file_name.to_lower() or "main" in file_name.to_lower()):
				var scene_path = "res://" + file_name
				print("✅ Найдена сцена меню: ", scene_path)
				get_tree().change_scene_to_file.call_deferred(scene_path)
				return
			file_name = root_dir.get_next()
		root_dir.list_dir_end()
	
	print("⚠ Главное меню не найдено! Загружаем любую доступную сцену...")
	var any_scene = _find_any_scene()
	if any_scene != "":
		print("✅ Загружаем: ", any_scene)
		get_tree().change_scene_to_file.call_deferred(any_scene)
	else:
		print("❌ КРИТИЧЕСКАЯ ОШИБКА: Нет ни одной сцены для загрузки!")
		await get_tree().create_timer(2.0).timeout
		get_tree().quit()

func _find_any_scene() -> String:
	var search_dirs = ["res://", "res://scenes/", "res://levels/", "res://game/"]
	
	for dir_path in search_dirs:
		if DirAccess.dir_exists_absolute(dir_path):
			var dir = DirAccess.open(dir_path)
			if dir:
				dir.list_dir_begin()
				var file_name = dir.get_next()
				while file_name != "":
					if file_name.ends_with(".tscn") and file_name != "pause_menu.tscn":
						return dir_path + file_name
					file_name = dir.get_next()
				dir.list_dir_end()
	
	return ""

func _close_all_windows():
	if save_screen and is_instance_valid(save_screen):
		save_screen.queue_free()
		save_screen = null
	if settings_screen and is_instance_valid(settings_screen):
		settings_screen.queue_free()
		settings_screen = null
	if quit_warning_screen and is_instance_valid(quit_warning_screen):
		quit_warning_screen.queue_free()
		quit_warning_screen = null
	if is_paused:
		menu_panel.visible = true
