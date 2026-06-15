extends CanvasLayer

# UI элементы
@onready var panel = $Panel
@onready var title_label = $Panel/TitleLabel
@onready var main_container = $Panel/MainContainer
@onready var slots_container = $Panel/MainContainer/SlotsContainer
@onready var buttons_container = $Panel/MainContainer/ButtonsContainer
@onready var buttons_panel = $Panel/ButtonsPanel
@onready var back_button = $Panel/ButtonsPanel/BackButton
@onready var new_game_button = $Panel/ButtonsPanel/NewGameButton
@onready var confirmation_dialog = $ConfirmationDialog
@onready var info_dialog = $InfoDialog

# Кнопки для каждой ячейки
var play_buttons = []
var save_buttons = []
var delete_buttons = []

# Данные ячеек
var save_slots = []
var slot_panels = []
var current_action_slot = -1
var pending_player_data = null

# ВАЖНО: Объявляем эти переменные
var current_mode = "load"  # "load" или "save"
var is_from_pause = false  # true если вызвано из меню паузы

# Пути к файлам сохранений
const SAVE_SLOTS_PATHS = [
	"user://save_slot_1.dat",
	"user://save_slot_2.dat", 
	"user://save_slot_3.dat"
]

class SaveSlotInfo:
	var slot_number: int
	var exists: bool
	var scene_path: String
	var scene_name: String
	var timestamp: int
	var date: String
	var time: String
	var datetime: String
	var position: Vector2
	var health: int
	var playtime: float
	var level: int
	var score: int
	var evidence_count: int
	
	func _init(num: int):
		slot_number = num
		exists = false
		scene_path = ""
		scene_name = ""
		timestamp = 0
		date = ""
		time = ""
		datetime = ""
		position = Vector2.ZERO
		health = 100
		playtime = 0
		level = 1
		score = 0
		evidence_count = 0

func _ready():
	print("=== УНИВЕРСАЛЬНАЯ СЦЕНА ЗАГРУЗКИ/СОХРАНЕНИЯ ===")
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	self.layer = 15
	visible = true
	
	# Проверяем наличие узлов
	if not slots_container:
		print("❌ ОШИБКА: SlotsContainer не найден!")
		return
	
	if not back_button:
		print("⚠ BackButton не найден по прямому пути!")
	else:
		print("✅ BackButton найден")
	
	if not new_game_button:
		print("⚠ NewGameButton не найден по прямому пути!")
	else:
		print("✅ NewGameButton найден")
	
	setup_styles()
	init_slots()
	setup_buttons()
	refresh_all_slots()
	
	if current_mode == "save":
		title_label.text = "СОХРАНЕНИЕ ИГРЫ"
		print("✅ Режим СОХРАНЕНИЯ активен")
	else:
		title_label.text = "ЗАГРУЗКА ИГРЫ"
	
	print("✅ Сцена готова")

func setup_styles():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.12, 0.15, 0.95)
	panel_style.set_corner_radius_all(15)
	panel_style.set_border_width_all(2)
	panel_style.border_color = Color(0.4, 0.6, 0.8)
	panel.add_theme_stylebox_override("panel", panel_style)
	
	title_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	title_label.add_theme_font_size_override("font_size", 14)
	
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0.2, 0.25, 0.3)
	btn_style.set_border_width_all(1)
	btn_style.border_color = Color(0.4, 0.5, 0.6)
	btn_style.set_corner_radius_all(6)
	
	if back_button:
		back_button.add_theme_stylebox_override("normal", btn_style)
		back_button.add_theme_font_size_override("font_size", 10)
	if new_game_button:
		new_game_button.add_theme_stylebox_override("normal", btn_style)
		new_game_button.add_theme_font_size_override("font_size", 10)

func setup_buttons():
	if back_button:
		if back_button.pressed.is_connected(_on_back_pressed):
			back_button.pressed.disconnect(_on_back_pressed)
		back_button.pressed.connect(_on_back_pressed)
		print("✅ BackButton подключен")
	else:
		print("⚠ BackButton НЕ НАЙДЕН!")
	
	if new_game_button:
		if new_game_button.pressed.is_connected(_on_new_game_pressed):
			new_game_button.pressed.disconnect(_on_new_game_pressed)
		new_game_button.pressed.connect(_on_new_game_pressed)
		print("✅ NewGameButton подключен")
	else:
		print("⚠ NewGameButton НЕ НАЙДЕН!")
	
	if confirmation_dialog:
		confirmation_dialog.get_ok_button().pressed.connect(_on_confirm_action)
		confirmation_dialog.get_cancel_button().pressed.connect(_on_cancel_action)

func init_slots():
	save_slots.clear()
	slot_panels.clear()
	play_buttons.clear()
	save_buttons.clear()
	delete_buttons.clear()
	
	for i in range(3):
		save_slots.append(SaveSlotInfo.new(i + 1))
		
		# Получаем ячейку
		var slot_panel = slots_container.get_node("Slot%d" % (i + 1))
		if not slot_panel:
			print("❌ Слот %d не найден!" % (i + 1))
			continue
			
		slot_panels.append(slot_panel)
		
		# Получаем кнопки из правой колонки (ButtonsContainer)
		var play_btn = buttons_container.get_node("PlayButton%d" % (i + 1))
		var save_btn = buttons_container.get_node("SaveButton%d" % (i + 1))
		var delete_btn = buttons_container.get_node("DeleteButton%d" % (i + 1))
		
		if play_btn:
			if play_btn.pressed.is_connected(_on_play_slot):
				play_btn.pressed.disconnect(_on_play_slot)
			play_btn.pressed.connect(_on_play_slot.bind(i))
			play_buttons.append(play_btn)
			print("✅ PlayButton%d подключен" % (i + 1))
		
		if save_btn:
			if save_btn.pressed.is_connected(_on_save_slot):
				save_btn.pressed.disconnect(_on_save_slot)
			save_btn.pressed.connect(_on_save_slot.bind(i))
			save_buttons.append(save_btn)
			print("✅ SaveButton%d подключен" % (i + 1))
		
		if delete_btn:
			if delete_btn.pressed.is_connected(_on_delete_slot):
				delete_btn.pressed.disconnect(_on_delete_slot)
			delete_btn.pressed.connect(_on_delete_slot.bind(i))
			delete_buttons.append(delete_btn)
			print("✅ DeleteButton%d подключен" % (i + 1))
		
		# Настройка стилей кнопок
		var slot_btn_style = StyleBoxFlat.new()
		slot_btn_style.bg_color = Color(0.25, 0.3, 0.35)
		slot_btn_style.set_border_width_all(1)
		slot_btn_style.border_color = Color(0.5, 0.6, 0.7)
		slot_btn_style.set_corner_radius_all(4)
		
		for btn in [play_btn, save_btn, delete_btn]:
			if btn:
				btn.add_theme_stylebox_override("normal", slot_btn_style)
				btn.add_theme_font_size_override("font_size", 9)
		
		# Настройка стиля панели слота
		var slot_style = StyleBoxFlat.new()
		slot_style.bg_color = Color(0.12, 0.15, 0.18, 0.95)
		slot_style.set_border_width_all(1)
		slot_style.border_color = Color(0.3, 0.3, 0.4)
		slot_style.set_corner_radius_all(8)
		slot_panel.add_theme_stylebox_override("panel", slot_style)

func refresh_all_slots():
	print("\n=== ОБНОВЛЕНИЕ ЯЧЕЕК ===")
	
	for i in range(3):
		load_slot_info(i)
	
	update_all_slots_display()

func load_slot_info(slot_index: int):
	var slot = save_slots[slot_index]
	var save_path = SAVE_SLOTS_PATHS[slot_index]
	
	if not FileAccess.file_exists(save_path):
		slot.exists = false
		print("Ячейка %d: пусто" % (slot_index + 1))
		return
	
	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		slot.exists = false
		return
	
	var data = file.get_var()
	file.close()
	
	if not data:
		slot.exists = false
		return
	
	slot.exists = true
	slot.scene_path = data.get("scene", "")
	slot.scene_name = get_scene_display_name(slot.scene_path)
	slot.timestamp = data.get("timestamp", 0)
	slot.position = data.get("position", Vector2.ZERO)
	slot.health = data.get("health", 100)
	slot.playtime = data.get("playtime", 0)
	slot.level = data.get("level", 1)
	slot.score = data.get("score", 0)
	slot.evidence_count = data.get("evidence_count", 0)
	
	if slot.timestamp > 0:
		var datetime = Time.get_datetime_dict_from_unix_time(slot.timestamp)
		slot.date = "%02d.%02d.%04d" % [datetime.day, datetime.month, datetime.year]
		slot.time = "%02d:%02d" % [datetime.hour, datetime.minute]
		slot.datetime = "%s %s" % [slot.date, slot.time]
	else:
		slot.date = "Неизвестно"
		slot.time = ""
		slot.datetime = "Неизвестно"
	
	print("Ячейка %d: %s - %s" % [slot_index + 1, slot.scene_name, slot.datetime])

func update_all_slots_display():
	for i in range(3):
		update_slot_display(i)

func update_slot_display(slot_index: int):
	if slot_index >= slot_panels.size():
		return
	
	var slot = save_slots[slot_index]
	var slot_panel = slot_panels[slot_index]
	
	if not slot_panel:
		return
	
	var vbox = slot_panel.get_node("VBoxContainer")
	if not vbox:
		return
	
	var scene_label = vbox.get_node("SceneName")
	var date_label = vbox.get_node("DateTime")
	var stats_label = vbox.get_node("Stats")
	var empty_label = vbox.get_node("EmptyLabel")
	
	var play_btn = play_buttons[slot_index] if slot_index < play_buttons.size() else null
	var save_btn = save_buttons[slot_index] if slot_index < save_buttons.size() else null
	var delete_btn = delete_buttons[slot_index] if slot_index < delete_buttons.size() else null
	
	if slot.exists:
		if scene_label:
			scene_label.text = slot.scene_name
			scene_label.visible = true
		if date_label:
			date_label.text = "📅 %s" % slot.datetime
			date_label.visible = true
		if stats_label:
			var minutes = int(slot.playtime / 60)
			stats_label.text = "❤️ %d%%  ⏱️ %dмин" % [slot.health, minutes]
			stats_label.visible = true
		if empty_label:
			empty_label.visible = false
		if play_btn:
			play_btn.disabled = false
		if save_btn:
			save_btn.disabled = false
		if delete_btn:
			delete_btn.disabled = false
	else:
		if scene_label:
			scene_label.visible = false
		if date_label:
			date_label.visible = false
		if stats_label:
			stats_label.visible = false
		if empty_label:
			empty_label.visible = true
		if play_btn:
			play_btn.disabled = true
		if save_btn:
			save_btn.disabled = false
		if delete_btn:
			delete_btn.disabled = true

func get_scene_display_name(scene_path: String) -> String:
	var file_name = scene_path.get_file()
	var scene_id = file_name.replace(".tscn", "").replace(".scn", "")
	
	var names = {
		"street": "🏙️ Улица",
		"city": "🌆 Город", 
		"house": "🏠 Дом",
		"forest": "🌲 Лес",
		"cave": "🕳️ Пещера",
		"dungeon": "⚔️ Подземелье",
		"interrogation": "🔍 Допрос",
		"office": "📋 Кабинет"
	}
	
	return names.get(scene_id.to_lower(), "📍 " + scene_id)

func _on_play_slot(slot_index: int):
	print("\n=== ИГРАТЬ: ЯЧЕЙКА %d ===" % (slot_index + 1))
	
	var slot = save_slots[slot_index]
	
	if not slot.exists:
		show_message("❌ Ячейка %d пуста!" % (slot_index + 1))
		return
	
	print("Путь к сцене: ", slot.scene_path)
	
	if slot.scene_path == "":
		show_error("❌ Путь к сцене пустой!")
		return
	
	if ResourceLoader.exists(slot.scene_path):
		print("✅ Сцена найдена, загружаем...")
		queue_free()
		await get_tree().create_timer(0.2).timeout
		get_tree().paused = false
		get_tree().change_scene_to_file(slot.scene_path)
	else:
		show_error("❌ Сцена не найдена:\n%s" % slot.scene_path)

func _on_save_slot(slot_index: int):
	print("\n=== СОХРАНИТЬ: ЯЧЕЙКА %d ===" % (slot_index + 1))
	
	var player = get_tree().get_first_node_in_group("player")
	
	if not player and pending_player_data == null:
		show_message("❌ Нет активной игры для сохранения!")
		return
	
	var scene_path = ""
	var pos = Vector2(100, 100)
	var hp = 100
	var time_played = 0.0
	var lvl = 1
	var scr = 0
	var ev_cnt = 0
	
	if player:
		scene_path = get_tree().current_scene.scene_file_path
		pos = player.global_position
		hp = player.health if player.has_method("get_health") else 100
		time_played = player.playtime if player.has_method("get_playtime") else 0.0
		lvl = player.current_level if player.has_method("get_level") else 1
		scr = player.score if player.has_method("get_score") else 0
		ev_cnt = player.evidence_count if player.has_method("get_evidence_count") else 0
	elif pending_player_data != null:
		scene_path = pending_player_data.get("scene", "")
		pos = pending_player_data.get("position", Vector2(100, 100))
		hp = pending_player_data.get("health", 100)
		time_played = pending_player_data.get("playtime", 0.0)
		lvl = pending_player_data.get("level", 1)
		scr = pending_player_data.get("score", 0)
		ev_cnt = pending_player_data.get("evidence_count", 0)
	
	var save_data = {
		"scene": scene_path,
		"position": pos,
		"timestamp": Time.get_unix_time_from_system(),
		"health": hp,
		"playtime": time_played,
		"level": lvl,
		"score": scr,
		"evidence_count": ev_cnt
	}
	
	var file = FileAccess.open(SAVE_SLOTS_PATHS[slot_index], FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("✅ Сохранено в ячейку %d" % (slot_index + 1))
		load_slot_info(slot_index)
		update_slot_display(slot_index)
		show_message("✅ Сохранено в ячейку %d!" % (slot_index + 1))
		
		if current_mode == "save" and is_from_pause:
			await get_tree().create_timer(1.5).timeout
			_on_back_pressed()
	else:
		show_error("❌ Ошибка сохранения!")

func _on_delete_slot(slot_index: int):
	current_action_slot = slot_index
	var slot = save_slots[slot_index]
	
	if confirmation_dialog and slot.exists:
		confirmation_dialog.dialog_text = "🗑 УДАЛИТЬ СОХРАНЕНИЕ?\n\n%s\n%s" % [slot.scene_name, slot.datetime]
		confirmation_dialog.popup_centered()

func _on_confirm_action():
	if current_action_slot >= 0 and current_action_slot < 3:
		var save_path = SAVE_SLOTS_PATHS[current_action_slot]
		
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(save_path)
			print("✅ Ячейка %d удалена" % (current_action_slot + 1))
			load_slot_info(current_action_slot)
			update_slot_display(current_action_slot)
			show_message("🗑 Ячейка %d очищена!" % (current_action_slot + 1))
	
	current_action_slot = -1

func _on_cancel_action():
	print("Действие отменено")
	current_action_slot = -1

func set_player_data(player_data: Dictionary):
	pending_player_data = player_data
	print("✅ Получены данные игрока")

func set_mode(mode: String):
	current_mode = mode
	if title_label:
		if mode == "save":
			title_label.text = "СОХРАНЕНИЕ ИГРЫ"
		else:
			title_label.text = "ЗАГРУЗКА ИГРЫ"
	print("Установлен режим: ", mode)

func set_source(is_pause: bool):
	is_from_pause = is_pause
	print("Источник - из паузы: ", is_from_pause)

# ============================================
# ИСПРАВЛЕННАЯ ФУНКЦИЯ НАЗАД
# ============================================

func _on_back_pressed():
	print("\n=== КНОПКА НАЗАД НАЖАТА ===")
	print("is_from_pause = ", is_from_pause)
	print("current_mode = ", current_mode)
	
	if is_from_pause:
		print("Режим: из меню паузы -> просто закрываем окно")
		queue_free()
	else:
		print("Режим: из главного меню -> ищем главное меню")
		
		# Снимаем паузу если она есть
		get_tree().paused = false
		
		# Список возможных путей к главному меню
		var menu_paths = [
			"res://menu.tscn",
			"res://scenes/menu.tscn",
			"res://main_menu.tscn",
			"res://scenes/main_menu.tscn",
			"res://Menu.tscn",
			"res://scenes/Menu.tscn",
			"res://scenes/menu_screen.tscn",
			"res://ui/menu.tscn",
			"res://UI/menu.tscn"
		]
		
		var menu_found = false
		for menu_path in menu_paths:
			if ResourceLoader.exists(menu_path):
				print("✅ Найдено меню: ", menu_path)
				queue_free()
				await get_tree().create_timer(0.1).timeout
				get_tree().change_scene_to_file(menu_path)
				menu_found = true
				return
		
		if not menu_found:
			print("⚠ Меню не найдено по заданным путям, ищем в папке scenes...")
			
			# Ищем в папке scenes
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
							queue_free()
							await get_tree().create_timer(0.1).timeout
							get_tree().change_scene_to_file(scene_path)
							return
						file_name = dir.get_next()
					dir.list_dir_end()
			
			# Если ничего не нашли, просто закрываем окно
			print("⚠ Меню не найдено, просто закрываем окно")
			queue_free()

func _on_new_game_pressed():
	print("\n=== НОВАЯ ИГРА ===")
	
	queue_free()
	await get_tree().create_timer(0.1).timeout
	get_tree().paused = false
	
	var scenes_to_try = [
		"res://scenes/street.tscn",
		"res://scenes/crime_scene.tscn",
		"res://scenes/office.tscn",
		"res://menu.tscn",
		"res://scenes/menu.tscn"
	]
	
	for scene in scenes_to_try:
		if ResourceLoader.exists(scene):
			print("✅ Загружаем сцену: ", scene)
			get_tree().change_scene_to_file(scene)
			return
	
	show_error("Не найдено игровых сцен для запуска!")

func show_message(text: String):
	print("💬 ", text)
	if info_dialog:
		info_dialog.dialog_text = text
		info_dialog.popup_centered()

func show_error(text: String):
	print("❌ ", text)
	if info_dialog:
		info_dialog.dialog_text = text
		info_dialog.popup_centered()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
