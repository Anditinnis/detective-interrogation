extends Control

# ============================================
# УНИВЕРСАЛЬНАЯ СЦЕНА ЗАГРУЗКИ/СОХРАНЕНИЯ
# ============================================

# UI Элементы
var background: ColorRect
var panel: Panel
var title_label: Label
var slots_container: VBoxContainer
var buttons_panel: HBoxContainer
var back_button: Button
var new_game_button: Button
var loading_indicator: Control
var confirmation_dialog: ConfirmationDialog
var info_dialog: AcceptDialog

# Данные ячеек
var save_slots = []
var slot_panels = []
var current_action_slot = -1
var pending_player_data = null
var current_mode = "load"
var is_from_pause = false

# Параметры UI
var panel_width = 400
var panel_height = 700
var panel_padding = 20
var slot_height = 100

# Пути к файлам сохранений
const SAVE_SLOTS_PATHS = [
	"user://save_slot_1.dat",
	"user://save_slot_2.dat", 
	"user://save_slot_3.dat"
]

# Информация о ячейке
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

# ============================================
# ИНИЦИАЛИЗАЦИЯ
# ============================================

func _ready():
	print("=== УНИВЕРСАЛЬНАЯ СЦЕНА ЗАГРУЗКИ/СОХРАНЕНИЯ ===")
	
	get_tree().root.connect("size_changed", _on_window_resized)
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	create_ui()
	init_slots()
	setup_buttons()
	refresh_all_slots()
	
	await get_tree().process_frame
	update_ui_size()
	
	print("✅ Сцена готова")
	print("Режим: %s" % ("СОХРАНЕНИЕ" if current_mode == "save" else "ЗАГРУЗКА"))

func _on_window_resized():
	call_deferred("update_ui_size")

func update_ui_size():
	var screen_size = get_viewport_rect().size
	
	panel_width = min(900, int(screen_size.x * 0.8))
	panel_height = min(700, int(screen_size.y * 0.8))
	panel_padding = min(20, int(screen_size.x * 0.02))
	slot_height = min(140, int(screen_size.y * 0.12))
	
	if panel:
		panel.position = Vector2((screen_size.x - panel_width) / 2, (screen_size.y - panel_height) / 2)
		panel.size = Vector2(panel_width, panel_height)
	
	if title_label:
		title_label.size = Vector2(panel_width, 60)
		title_label.position = Vector2(0, panel_padding)
		var font_size = clamp(int(panel_width * 0.035), 24, 36)
		title_label.add_theme_font_size_override("font_size", font_size)
	
	if slots_container:
		slots_container.position = Vector2(panel_padding, 80)
		slots_container.size = Vector2(panel_width - panel_padding * 2, panel_height - 140)
	
	for slot_panel in slot_panels:
		if slot_panel:
			slot_panel.custom_minimum_size.y = slot_height
	
	if back_button and new_game_button:
		var btn_width = min(150, int(panel_width * 0.17))
		var btn_height = min(45, int(screen_size.y * 0.06))
		var btn_font_size = clamp(int(panel_width * 0.02), 14, 18)
		
		for btn in [back_button, new_game_button]:
			btn.custom_minimum_size = Vector2(btn_width, btn_height)
			btn.add_theme_font_size_override("font_size", btn_font_size)
	
	if buttons_panel:
		buttons_panel.position = Vector2(panel_padding, panel_height - 70)
		buttons_panel.size = Vector2(panel_width - panel_padding * 2, 60)

func create_ui():
	print("Создаю UI...")
	
	background = ColorRect.new()
	background.name = "Background"
	background.color = Color(0.05, 0.05, 0.1, 0.98)
	background.anchor_right = 1.0
	background.anchor_bottom = 1.0
	add_child(background)
	
	panel = Panel.new()
	panel.name = "Panel"
	
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.1, 0.12, 0.15, 0.95)
	panel_style.corner_radius_top_left = 20
	panel_style.corner_radius_top_right = 20
	panel_style.corner_radius_bottom_left = 20
	panel_style.corner_radius_bottom_right = 20
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.4, 0.6, 0.8)
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)
	
	title_label = Label.new()
	title_label.name = "TitleLabel"
	title_label.text = "ЗАГРУЗКА ИГРЫ" if current_mode == "load" else "СОХРАНЕНИЕ ИГРЫ"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	panel.add_child(title_label)
	
	slots_container = VBoxContainer.new()
	slots_container.name = "SlotsContainer"
	slots_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slots_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slots_container.add_theme_constant_override("separation", 15)
	panel.add_child(slots_container)
	
	buttons_panel = HBoxContainer.new()
	buttons_panel.name = "ButtonsPanel"
	buttons_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons_panel.add_theme_constant_override("separation", 20)
	panel.add_child(buttons_panel)
	
	back_button = Button.new()
	back_button.name = "BackButton"
	back_button.text = "◀ НАЗАД"
	
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0.2, 0.25, 0.3)
	btn_style.border_width_left = 1
	btn_style.border_width_right = 1
	btn_style.border_width_top = 1
	btn_style.border_width_bottom = 1
	btn_style.border_color = Color(0.4, 0.5, 0.6)
	btn_style.corner_radius_top_left = 8
	btn_style.corner_radius_top_right = 8
	btn_style.corner_radius_bottom_left = 8
	btn_style.corner_radius_bottom_right = 8
	
	back_button.add_theme_stylebox_override("normal", btn_style)
	buttons_panel.add_child(back_button)
	
	new_game_button = Button.new()
	new_game_button.name = "NewGameButton"
	new_game_button.text = "✨ НОВАЯ ИГРА"
	new_game_button.add_theme_stylebox_override("normal", btn_style)
	buttons_panel.add_child(new_game_button)
	
	loading_indicator = Control.new()
	loading_indicator.name = "LoadingIndicator"
	loading_indicator.visible = false
	panel.add_child(loading_indicator)
	
	confirmation_dialog = ConfirmationDialog.new()
	confirmation_dialog.name = "ConfirmationDialog"
	add_child(confirmation_dialog)
	
	info_dialog = AcceptDialog.new()
	info_dialog.name = "InfoDialog"
	add_child(info_dialog)
	
	print("✅ UI создан")

func setup_buttons():
	back_button.pressed.connect(_on_back_pressed)
	new_game_button.pressed.connect(_on_new_game_pressed)
	
	if confirmation_dialog:
		confirmation_dialog.get_ok_button().pressed.connect(_on_confirm_action)
		confirmation_dialog.get_cancel_button().pressed.connect(_on_cancel_action)
	
	if info_dialog:
		info_dialog.get_ok_button().pressed.connect(_on_info_dialog_closed)

func init_slots():
	save_slots.clear()
	slot_panels.clear()
	
	for i in range(3):
		save_slots.append(SaveSlotInfo.new(i + 1))
		create_slot_widget(i)

func create_slot_widget(slot_index: int):
	var slot_panel = PanelContainer.new()
	slot_panel.name = "Slot_%d" % (slot_index + 1)
	slot_panel.custom_minimum_size.y = 140
	slot_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.15, 0.18, 0.95)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.3, 0.3, 0.4)
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	slot_panel.add_theme_stylebox_override("panel", style)
	
	var hbox = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 15)
	slot_panel.add_child(hbox)
	
	var left_vbox = VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	var slot_title = Label.new()
	slot_title.name = "SlotTitle"
	slot_title.text = "💾 ЯЧЕЙКА %d" % (slot_index + 1)
	slot_title.add_theme_font_size_override("font_size", 18)
	slot_title.add_theme_color_override("font_color", Color(0.9, 0.8, 0.5))
	left_vbox.add_child(slot_title)
	
	var scene_label = Label.new()
	scene_label.name = "SceneName"
	scene_label.add_theme_font_size_override("font_size", 16)
	scene_label.add_theme_color_override("font_color", Color.WHITE)
	scene_label.visible = false
	left_vbox.add_child(scene_label)
	
	var date_label = Label.new()
	date_label.name = "DateTime"
	date_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	date_label.visible = false
	left_vbox.add_child(date_label)
	
	var stats_label = Label.new()
	stats_label.name = "Stats"
	stats_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	stats_label.visible = false
	left_vbox.add_child(stats_label)
	
	var empty_label = Label.new()
	empty_label.name = "EmptyLabel"
	empty_label.text = "📭 ПУСТАЯ ЯЧЕЙКА"
	empty_label.add_theme_font_size_override("font_size", 16)
	empty_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	empty_label.visible = true
	left_vbox.add_child(empty_label)
	
	var hint_label = Label.new()
	hint_label.name = "HintLabel"
	hint_label.text = "Нажмите СОХРАНИТЬ, чтобы записать игру"
	hint_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	hint_label.visible = true
	left_vbox.add_child(hint_label)
	
	var right_vbox = VBoxContainer.new()
	right_vbox.custom_minimum_size.x = 110
	right_vbox.add_theme_constant_override("separation", 8)
	
	var play_btn = Button.new()
	play_btn.name = "PlayButton"
	play_btn.text = "🎮 ИГРАТЬ"
	play_btn.custom_minimum_size.y = 35
	
	var save_btn = Button.new()
	save_btn.name = "SaveButton"
	save_btn.text = "💾 СОХРАНИТЬ"
	save_btn.custom_minimum_size.y = 35
	
	var delete_btn = Button.new()
	delete_btn.name = "DeleteButton"
	delete_btn.text = "🗑 УДАЛИТЬ"
	delete_btn.custom_minimum_size.y = 35
	
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0.25, 0.3, 0.35)
	btn_style.border_width_left = 1
	btn_style.border_width_right = 1
	btn_style.border_width_top = 1
	btn_style.border_width_bottom = 1
	btn_style.border_color = Color(0.5, 0.6, 0.7)
	btn_style.corner_radius_top_left = 6
	btn_style.corner_radius_top_right = 6
	btn_style.corner_radius_bottom_left = 6
	btn_style.corner_radius_bottom_right = 6
	
	for btn in [play_btn, save_btn, delete_btn]:
		btn.add_theme_stylebox_override("normal", btn_style)
		btn.add_theme_font_size_override("font_size", 14)
	
	right_vbox.add_child(play_btn)
	right_vbox.add_child(save_btn)
	right_vbox.add_child(delete_btn)
	
	play_btn.pressed.connect(_on_play_slot.bind(slot_index))
	save_btn.pressed.connect(_on_save_slot.bind(slot_index))
	delete_btn.pressed.connect(_on_delete_slot.bind(slot_index))
	
	hbox.add_child(left_vbox)
	hbox.add_child(right_vbox)
	
	slots_container.add_child(slot_panel)
	slot_panels.append(slot_panel)
	
	if slot_index < 2:
		var separator = HSeparator.new()
		separator.custom_minimum_size.y = 10
		slots_container.add_child(separator)

# ============================================
# РАБОТА С ЯЧЕЙКАМИ
# ============================================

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
	
	var hbox = slot_panel.get_child(0)
	var left_vbox = hbox.get_child(0)
	var right_vbox = hbox.get_child(1)
	
	var scene_label = left_vbox.get_node("SceneName")
	var date_label = left_vbox.get_node("DateTime")
	var stats_label = left_vbox.get_node("Stats")
	var empty_label = left_vbox.get_node("EmptyLabel")
	var hint_label = left_vbox.get_node("HintLabel")
	
	var play_btn = right_vbox.get_node("PlayButton")
	var delete_btn = right_vbox.get_node("DeleteButton")
	
	if slot.exists:
		scene_label.text = slot.scene_name
		scene_label.visible = true
		date_label.text = "📅 %s" % slot.datetime
		date_label.visible = true
		var minutes = int(slot.playtime / 60)
		stats_label.text = "❤️ %d%%  |  ⏱️ %d мин  |  🏆 %d" % [slot.health, minutes, slot.score]
		stats_label.visible = true
		empty_label.visible = false
		hint_label.visible = false
		play_btn.disabled = false
		delete_btn.disabled = false
	else:
		scene_label.visible = false
		date_label.visible = false
		stats_label.visible = false
		empty_label.visible = true
		hint_label.visible = true
		play_btn.disabled = true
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

# ============================================
# ДЕЙСТВИЯ С ЯЧЕЙКАМИ
# ============================================

func _on_play_slot(slot_index: int):
	print("\n=== ЗАГРУЗКА ИЗ ЯЧЕЙКИ %d ===" % (slot_index + 1))
	
	var slot = save_slots[slot_index]
	
	if not slot.exists:
		show_message("Ячейка %d пуста!" % (slot_index + 1))
		return
	
	if not ResourceLoader.exists(slot.scene_path):
		show_error("Сцена не найдена: %s" % slot.scene_path)
		return
	
	if loading_indicator:
		loading_indicator.visible = true
	
	copy_to_main_save(slot_index)
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file(slot.scene_path)

func _on_save_slot(slot_index: int):
	if current_mode == "save" and is_from_pause:
		show_message("✅ Сохранено в ячейку %d!" % (slot_index + 1))
		await get_tree().create_timer(1.0).timeout
		_on_back_pressed()
	
	print("\n=== СОХРАНЕНИЕ В ЯЧЕЙКУ %d ===" % (slot_index + 1))
	
	var player = get_tree().get_first_node_in_group("player")
	
	if not player and not pending_player_data:
		show_message("Нет активной игры для сохранения!")
		return
	
	var pos = Vector2(100, 100)
	var hp = 100
	var time_played = 0.0
	var lvl = 1
	var scr = 0
	var ev_cnt = 0
	
	if player:
		pos = player.global_position
		hp = player.health if player.has_method("get_health") else 100
		time_played = player.playtime if player.has_method("get_playtime") else 0.0
		lvl = player.current_level if player.has_method("get_level") else 1
		scr = player.score if player.has_method("get_score") else 0
		ev_cnt = player.evidence_count if player.has_method("get_evidence_count") else 0
	elif pending_player_data != null:
		pos = pending_player_data.get("position", Vector2(100, 100))
		hp = pending_player_data.get("health", 100)
		time_played = pending_player_data.get("playtime", 0.0)
		lvl = pending_player_data.get("level", 1)
		scr = pending_player_data.get("score", 0)
		ev_cnt = pending_player_data.get("evidence_count", 0)
	
	var save_data = {
		"scene": get_tree().current_scene.scene_file_path,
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
	else:
		show_error("Ошибка сохранения!")

func _on_delete_slot(slot_index: int):
	print("\n=== УДАЛЕНИЕ ЯЧЕЙКИ %d ===" % (slot_index + 1))
	
	current_action_slot = slot_index
	var slot = save_slots[slot_index]
	
	if confirmation_dialog:
		confirmation_dialog.dialog_text = "🗑 УДАЛИТЬ СОХРАНЕНИЕ?\n\n%s\n%s\n❤️ Здоровье: %d%%" % [
			slot.scene_name,
			slot.datetime,
			slot.health
		]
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

# ============================================
# ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
# ============================================

func copy_to_main_save(slot_index: int):
	var source = SAVE_SLOTS_PATHS[slot_index]
	
	if not FileAccess.file_exists(source):
		return false
	
	var src = FileAccess.open(source, FileAccess.READ)
	var dst = FileAccess.open("user://save_game.dat", FileAccess.WRITE)
	
	if src and dst:
		var data = src.get_var()
		dst.store_var(data)
		src.close()
		dst.close()
		return true
	
	return false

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

func set_source(is_pause: bool):
	is_from_pause = is_pause

# ============================================
# НАВИГАЦИЯ
# ============================================

func _on_back_pressed():
	print("Возврат...")
	
	if is_from_pause:
		queue_free()
	else:
		var menu_path = "res://menu.tscn"
		if not ResourceLoader.exists(menu_path):
			menu_path = "res://scenes/menu.tscn"
		
		if ResourceLoader.exists(menu_path):
			get_tree().change_scene_to_file(menu_path)
		else:
			queue_free()

func _on_new_game_pressed():
	print("\n=== НОВАЯ ИГРА ===")
	
	if confirmation_dialog:
		confirmation_dialog.dialog_text = "✨ НАЧАТЬ НОВУЮ ИГРУ?\n\nВсе несохранённые данные будут потеряны."
		confirmation_dialog.popup_centered()
		
		var result = await confirmation_dialog.confirmed
		if result:
			start_new_game()

# ============================================
# ГЛАВНОЕ ИСПРАВЛЕНИЕ ЗДЕСЬ!!!
# ============================================

func start_new_game():
	"""Запуск новой игры - ПЕРЕХОД В КАБИНЕТ"""
	print("=== ЗАПУСК НОВОЙ ИГРЫ ===")
	
	# Сброс глобальных данных
	if has_node("/root/Global"):
		Global.reset_game()
		print("✅ Данные сброшены")
	
	# Удаляем временное сохранение
	var save_system = get_node_or_null("/root/SaveSystem")
	if save_system:
		save_system.delete_save()
		print("✅ Временное сохранение удалено")
	
	# ПРЯМОЙ ПЕРЕХОД В КАБИНЕТ (street.tscn не нужен)
	var start_scene = "res://scenes/street.tscn"
	
	if ResourceLoader.exists(start_scene):
		print("✅ Загрузка сцены:", start_scene)
		get_tree().change_scene_to_file(start_scene)
	else:
		print("❌ Сцена не найдена:", start_scene)
		find_any_scene()

func find_any_scene():
	"""Поиск любой игровой сцены"""
	var possible_scenes = [
		"res://scenes/street.tscn",
		"res://scenes/crime_scene.tscn",
		"res://scenes/interrogation.tscn"
	]
	
	for scene_path in possible_scenes:
		if ResourceLoader.exists(scene_path):
			print("🎯 Найдена сцена:", scene_path)
			get_tree().change_scene_to_file(scene_path)
			return
	
	# Поиск в папке scenes
	var dir = DirAccess.open("res://scenes")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tscn"):
				var scene_path = "res://scenes/" + file_name
				print("🎯 Найдена сцена:", scene_path)
				get_tree().change_scene_to_file(scene_path)
				return
			file_name = dir.get_next()
	
	show_error("Не найдено игровых сцен!")

# ============================================
# СООБЩЕНИЯ
# ============================================

func show_message(text: String):
	if info_dialog:
		info_dialog.dialog_text = text
		info_dialog.popup_centered()
	print("💬 %s" % text)

func show_error(text: String):
	if info_dialog:
		info_dialog.dialog_text = "❌ ОШИБКА\n\n%s" % text
		info_dialog.popup_centered()
	print("⚠ %s" % text)

func _on_info_dialog_closed():
	pass

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
