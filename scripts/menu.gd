extends CanvasLayer

# Кнопки меню
@onready var continue_btn = $MenuUI/ColorRect/ContinueButton
@onready var new_game_btn = $MenuUI/ColorRect/NewGameButton
@onready var load_game_btn = $MenuUI/ColorRect/LoadGameButton
@onready var quit_btn = $MenuUI/ColorRect/QuitButton
@onready var settings_btn = $MenuUI/ColorRect/SettingsButton

var save_screen = null
var current_dialog = null
var save_system = null

func _ready():
	print("=== ГЛАВНОЕ МЕНЮ ===")
	
	# НЕ создаем сетку, оставляем кнопки на своих местах
	
	# Проверяем наличие сохранений
	call_deferred("check_save_exists")
	
	# Подключаем сигналы кнопок
	setup_buttons()

func check_save_exists():
	"""Проверяем наличие сохранений и показываем/скрываем кнопку 'Продолжить'"""
	
	if not is_inside_tree():
		print("⚠ Узел еще не в дереве сцены, откладываем...")
		await ready
		check_save_exists()
		return
	
	if not continue_btn or not is_instance_valid(continue_btn):
		print("⚠ Кнопка continue_btn не найдена!")
		return
	
	var has_any_save = false
	
	# Проверяем через SaveSystem если есть
	if not save_system:
		var root = get_tree().root if is_inside_tree() else null
		if root:
			for node in root.get_children():
				if node.name == "SaveSystem":
					save_system = node
					print("✅ Найден SaveSystem:", node.name)
					break
	
	if save_system and save_system.has_method("has_save"):
		if save_system.has_save():
			has_any_save = true
			print("✅ Найдено основное сохранение")
	
	# Проверяем файлы сохранений
	var save_slots_paths = [
		"user://save_slot_1.dat",
		"user://save_slot_2.dat", 
		"user://save_slot_3.dat"
	]
	
	for slot_path in save_slots_paths:
		if FileAccess.file_exists(slot_path):
			has_any_save = true
			print("✅ Найдено сохранение в ячейке:", slot_path)
			break
	
	# Показываем или скрываем кнопку "Продолжить"
	if has_any_save:
		print("✅ Сохранение найдено, кнопка 'Продолжить' активна")
		continue_btn.visible = true
		continue_btn.disabled = false
	else:
		print("❌ Сохранений нет, кнопка 'Продолжить' скрыта")
		continue_btn.visible = false
		continue_btn.disabled = true

func setup_buttons():
	"""Подключаем сигналы кнопок"""
	if new_game_btn and is_instance_valid(new_game_btn):
		if not new_game_btn.pressed.is_connected(_on_new_game_pressed):
			new_game_btn.pressed.connect(_on_new_game_pressed)
		print("✅ NewGameButton подключен")
	
	if continue_btn and is_instance_valid(continue_btn):
		if not continue_btn.pressed.is_connected(_on_continue_pressed):
			continue_btn.pressed.connect(_on_continue_pressed)
		print("✅ ContinueButton подключен")
	
	if load_game_btn and is_instance_valid(load_game_btn):
		if not load_game_btn.pressed.is_connected(_on_load_game_pressed):
			load_game_btn.pressed.connect(_on_load_game_pressed)
		print("✅ LoadGameButton подключен")
	
	if quit_btn and is_instance_valid(quit_btn):
		if not quit_btn.pressed.is_connected(_on_quit_pressed):
			quit_btn.pressed.connect(_on_quit_pressed)
		print("✅ QuitButton подключен")
	
	if settings_btn and is_instance_valid(settings_btn):
		if not settings_btn.pressed.is_connected(_on_settings_pressed):
			settings_btn.pressed.connect(_on_settings_pressed)
		print("✅ SettingsButton подключен")

func _on_continue_pressed():
	"""Продолжить игру"""
	print("\n=== ПРОДОЛЖИТЬ ===")
	
	if not save_system:
		save_system = get_node_or_null("/root/SaveSystem")
	
	if save_system and save_system.has_method("has_save") and save_system.has_save():
		print("🔄 Загружаем последнее сохранение...")
		load_last_save()
		return
	
	print("🔄 Открываем экран выбора сохранения...")
	_on_load_game_pressed()

func load_last_save():
	"""Загружаем последнее сохранение"""
	print("Загрузка последнего сохранения...")
	
	if not save_system:
		save_system = get_node_or_null("/root/SaveSystem")
		
		if not save_system and ResourceLoader.exists("res://scripts/save_system.gd"):
			var save_script = load("res://scripts/save_system.gd")
			if save_script:
				save_system = save_script.new()
				get_tree().root.add_child(save_system)
	
	if save_system and save_system.has_method("has_save") and save_system.has_save():
		if save_system.has_method("load_game"):
			var save_data = save_system.load_game()
			if save_data and save_data.has("scene"):
				var scene_path = save_data.scene
				if ResourceLoader.exists(scene_path):
					print("✅ Загружаем сцену:", scene_path)
					get_tree().change_scene_to_file(scene_path)
					return
	
	print("⚠ Не удалось загрузить автосохранение, открываем выбор ячейки")
	_on_load_game_pressed()

func _on_load_game_pressed():
	"""Открыть экран загрузки с ячейками"""
	print("\n=== ОТКРЫТИЕ ЭКРАНА ЗАГРУЗКИ ===")
	
	if save_screen:
		print("⚠ Экран загрузки уже открыт")
		return
	
	var load_scene_paths = [
		"res://load_game.tscn",
		"res://scenes/load_game.tscn",
		"res://save_load_screen.tscn",
		"res://scenes/save_load_screen.tscn"
	]
	
	var load_screen_scene = null
	for path in load_scene_paths:
		if ResourceLoader.exists(path):
			load_screen_scene = load(path)
			print("✅ Найдена сцена:", path)
			break
	
	if not load_screen_scene:
		print("❌ Сцена загрузки не найдена!")
		create_load_screen_directly()
		return
	
	save_screen = load_screen_scene.instantiate()
	
	if save_screen.has_method("set_mode"):
		save_screen.set_mode("load")
	
	if save_screen.has_method("set_source"):
		save_screen.set_source(false)
	
	save_screen.visible = true
	save_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	
	get_tree().root.add_child(save_screen)
	save_screen.tree_exited.connect(_on_save_screen_closed)
	
	print("✅ Открыт экран загрузки")

func create_load_screen_directly():
	"""Создаём экран загрузки напрямую через код"""
	print("🔄 Создаём экран загрузки напрямую...")
	
	var load_screen = CanvasLayer.new()
	load_screen.name = "LoadScreen"
	load_screen.layer = 100
	
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1, 0.98)
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	load_screen.add_child(bg)
	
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
	panel.add_theme_stylebox_override("panel", panel_style)
	load_screen.add_child(panel)
	
	var title = Label.new()
	title.text = "ВЫБОР СОХРАНЕНИЯ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 20)
	title.size = Vector2(500, 40)
	title.add_theme_font_size_override("font_size", 20)
	panel.add_child(title)
	
	var slots_container = VBoxContainer.new()
	slots_container.position = Vector2(20, 60)
	slots_container.size = Vector2(460, 200)
	panel.add_child(slots_container)
	
	var save_slots_paths = [
		"user://save_slot_1.dat",
		"user://save_slot_2.dat", 
		"user://save_slot_3.dat"
	]
	
	for i in range(3):
		var slot_panel = PanelContainer.new()
		slot_panel.custom_minimum_size.y = 60
		
		var slot_style = StyleBoxFlat.new()
		slot_style.bg_color = Color(0.12, 0.15, 0.18, 0.95)
		slot_style.set_border_width_all(1)
		slot_style.border_color = Color(0.3, 0.3, 0.4)
		slot_style.set_corner_radius_all(8)
		slot_panel.add_theme_stylebox_override("panel", slot_style)
		
		var hbox = HBoxContainer.new()
		slot_panel.add_child(hbox)
		
		var info = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(info)
		
		var slot_title = Label.new()
		slot_title.text = "💾 ЯЧЕЙКА %d" % (i + 1)
		slot_title.add_theme_font_size_override("font_size", 14)
		info.add_child(slot_title)
		
		var slot_info = Label.new()
		if FileAccess.file_exists(save_slots_paths[i]):
			var file = FileAccess.open(save_slots_paths[i], FileAccess.READ)
			var data = file.get_var()
			file.close()
			var scene_name = data.get("scene", "").get_file().replace(".tscn", "")
			slot_info.text = "📁 %s" % scene_name
			slot_info.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
		else:
			slot_info.text = "📭 ПУСТО"
			slot_info.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		slot_info.add_theme_font_size_override("font_size", 11)
		info.add_child(slot_info)
		
		var load_btn = Button.new()
		load_btn.text = "ЗАГРУЗИТЬ"
		load_btn.custom_minimum_size = Vector2(100, 40)
		load_btn.pressed.connect(_load_from_slot.bind(save_slots_paths[i], load_screen))
		hbox.add_child(load_btn)
		
		slots_container.add_child(slot_panel)
		
		if i < 2:
			var sep = HSeparator.new()
			sep.custom_minimum_size.y = 5
			slots_container.add_child(sep)
	
	var back_btn = Button.new()
	back_btn.text = "◀ НАЗАД"
	back_btn.position = Vector2(150, 280)
	back_btn.size = Vector2(200, 40)
	back_btn.pressed.connect(func(): 
		load_screen.queue_free()
		save_screen = null
	)
	panel.add_child(back_btn)
	
	get_tree().root.add_child(load_screen)
	save_screen = load_screen
	
	print("✅ Создан простой экран загрузки")

func _load_from_slot(slot_path: String, load_screen: CanvasLayer):
	"""Загрузка из выбранного слота"""
	print("Загрузка из:", slot_path)
	
	var file = FileAccess.open(slot_path, FileAccess.READ)
	if file:
		var data = file.get_var()
		file.close()
		
		if data and data.has("scene"):
			var scene_path = data.scene
			if ResourceLoader.exists(scene_path):
				print("✅ Загружаем сцену:", scene_path)
				load_screen.queue_free()
				save_screen = null
				get_tree().change_scene_to_file(scene_path)
				return
	
	show_error("Не удалось загрузить сохранение!")

func _on_save_screen_closed():
	"""Обработка закрытия экрана сохранений"""
	print("Экран сохранений закрыт")
	save_screen = null
	call_deferred("check_save_exists")

func _on_new_game_pressed():
	"""Новая игра"""
	print("\n=== НОВАЯ ИГРА ===")
	
	var dialog = ConfirmationDialog.new()
	dialog.title = "Новая игра"
	dialog.dialog_text = "✨ НАЧАТЬ НОВУЮ ИГРУ?\n\nВсе несохранённые данные будут потеряны.\n\nСохранения в ячейках останутся."
	dialog.get_ok_button().text = "ДА, НАЧАТЬ"
	dialog.get_cancel_button().text = "ОТМЕНА"
	
	if is_inside_tree():
		add_child(dialog)
	else:
		await ready
		add_child(dialog)
	
	current_dialog = dialog
	
	dialog.confirmed.connect(_on_new_game_confirmed)
	dialog.canceled.connect(_on_new_game_canceled)
	
	dialog.popup_centered()

func _on_new_game_confirmed():
	"""Подтверждение новой игры"""
	print("✅ Подтверждено начало новой игры")
	
	if current_dialog:
		current_dialog.queue_free()
		current_dialog = null
	
	start_new_game()

func _on_new_game_canceled():
	"""Отмена новой игры"""
	print("❌ Новая игра отменена")
	
	if current_dialog:
		current_dialog.queue_free()
		current_dialog = null

func _on_settings_pressed():
	"""Открытие настроек"""
	print("\n=== ОТКРЫТИЕ НАСТРОЕК ===")
	
	var settings_paths = [
		"res://settings.tscn",
		"res://scenes/settings.tscn",
		"res://options.tscn",
		"res://scenes/options.tscn"
	]
	
	var settings_scene = null
	for path in settings_paths:
		if ResourceLoader.exists(path):
			settings_scene = load(path)
			print("✅ Найдены настройки:", path)
			break
	
	if settings_scene:
		var settings = settings_scene.instantiate()
		if is_inside_tree():
			add_child(settings)
		else:
			await ready
			add_child(settings)
	else:
		print("❌ Сцена настроек не найдена!")
		show_error("Файл настроек не найден!")

func _on_quit_pressed():
	"""Выход из игры"""
	print("\n=== ВЫХОД ===")
	
	var dialog = ConfirmationDialog.new()
	dialog.title = "Выход"
	dialog.dialog_text = "ВЫЙТИ ИЗ ИГРЫ?\n\nВесь несохранённый прогресс будет потерян!"
	dialog.get_ok_button().text = "ДА, ВЫЙТИ"
	dialog.get_cancel_button().text = "ОТМЕНА"
	
	if is_inside_tree():
		add_child(dialog)
	else:
		await ready
		add_child(dialog)
	
	dialog.confirmed.connect(func(): get_tree().quit())
	dialog.popup_centered()

func start_new_game():
	"""Запуск новой игры"""
	print("Запуск новой игры...")
	
	if save_system and save_system.has_method("delete_save"):
		save_system.delete_save()
	
	var start_scene = "res://book_scene.tscn"
	
	if ResourceLoader.exists(start_scene):
		print("✅ Загрузка книги сюжетов:", start_scene)
		get_tree().change_scene_to_file(start_scene)
		return
	
	var start_scenes = [
		"res://scenes/street.tscn",
		"res://scenes/crime_scene.tscn",
		"res://scenes/office.tscn"
	]
	
	for scene_path in start_scenes:
		if ResourceLoader.exists(scene_path):
			print("✅ Сцена найдена:", scene_path)
			get_tree().change_scene_to_file(scene_path)
			return
	
	print("❌ Ни одна сцена не найдена!")
	find_and_load_any_scene()

func find_and_load_any_scene():
	"""Поиск любой игровой сцены"""
	print("🔍 Ищу любую игровую сцену...")
	
	var scenes_dir = "res://scenes/"
	if DirAccess.dir_exists_absolute(scenes_dir):
		var dir = DirAccess.open(scenes_dir)
		if dir:
			dir.list_dir_begin()
			var file_name = dir.get_next()
			while file_name != "":
				if file_name.ends_with(".tscn"):
					var scene_path = scenes_dir + file_name
					print("🎯 Нашел сцену:", scene_path)
					get_tree().change_scene_to_file(scene_path)
					return
				file_name = dir.get_next()
	
	show_error("Не найдено игровых сцен для запуска!")

func show_error(text: String):
	"""Показать сообщение об ошибке"""
	print("⚠ %s" % text)
	var dialog = AcceptDialog.new()
	dialog.dialog_text = text
	
	if is_inside_tree():
		add_child(dialog)
	else:
		await ready
		add_child(dialog)
	
	dialog.popup_centered()
	await dialog.confirmed
	dialog.queue_free()
