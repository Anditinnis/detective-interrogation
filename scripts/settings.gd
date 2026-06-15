extends Control

# ============================================
# ПРОСТЫЕ НАСТРОЙКИ - РАБОТАЕТ С ЛЮБОЙ СЦЕНОЙ
# ============================================

# Ищем узлы БЕЗОПАСНО (через find_child)
@onready var panel = $Panel if has_node("Panel") else null

# Вкладка ЗВУК
@onready var music_slider = find_child("MusicSlider", true, false)
@onready var music_value = find_child("MusicValue", true, false)
@onready var sfx_slider = find_child("SFXSlider", true, false)
@onready var sfx_value = find_child("SFXValue", true, false)
@onready var test_sound_btn = find_child("TestSoundBtn", true, false)

# Вкладка ВИДЕО
@onready var resolution_option = find_child("ResolutionOptionButton", true, false)
@onready var fullscreen_check = find_child("FullscreenCheckBox", true, false)
@onready var vsync_check = find_child("VSyncCheckBox", true, false)

# Вкладка ИГРА
@onready var language_option = find_child("LanguageOptionButton", true, false)
@onready var subtitles_check = find_child("SubtitlesCheckBox", true, false)

# Кнопки
@onready var save_btn = find_child("SaveButton", true, false)
@onready var default_btn = find_child("DefaultButton", true, false)
@onready var close_btn = find_child("CloseButton", true, false)

# Доступные разрешения
var resolutions = [
	Vector2i(1280, 720),
	Vector2i(1366, 768),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440)
]

# Текущие настройки
var current_settings = {
	"music_volume": -10,
	"sfx_volume": -5,
	"resolution_index": 3,
	"fullscreen": false,
	"vsync": true,
	"language": 0,
	"subtitles": true
}

# ============================================
# ИНИЦИАЛИЗАЦИЯ
# ============================================

func _ready():
	print("=== НАСТРОЙКИ ===")
	# Принудительно показываем окно
	visible = true
	position = Vector2(0, 0)
	
	# Проверка видимости
	await get_tree().process_frame
	print("📐 Видимость окна:", visible)
	print("📐 Позиция:", position)
	print("📐 Размер окна:", get_viewport().size)
	
	# Загружаем сохранённые настройки
	load_settings()
	
	# Заполняем списки (если узлы существуют)
	if resolution_option:
		setup_resolution_options()
	
	if language_option:
		setup_language_options()
	
	# Подключаем сигналы
	connect_signals()
	
	# Обновляем UI
	update_ui()

func setup_resolution_options():
	"""Заполнение списка разрешений"""
	resolution_option.clear()
	for res in resolutions:
		resolution_option.add_item("%d x %d" % [res.x, res.y])

func setup_language_options():
	"""Заполнение списка языков"""
	language_option.clear()
	language_option.add_item("🇷🇺 Русский")
	language_option.add_item("🇬🇧 English")

func connect_signals():
	"""Подключение сигналов (безопасно)"""
	if music_slider:
		music_slider.value_changed.connect(_on_music_changed)
	if sfx_slider:
		sfx_slider.value_changed.connect(_on_sfx_changed)
	if test_sound_btn:
		test_sound_btn.pressed.connect(_on_test_sound)
	
	if resolution_option:
		resolution_option.item_selected.connect(_on_resolution_changed)
	if fullscreen_check:
		fullscreen_check.toggled.connect(_on_fullscreen_changed)
	if vsync_check:
		vsync_check.toggled.connect(_on_vsync_changed)
	
	if language_option:
		language_option.item_selected.connect(_on_language_changed)
	if subtitles_check:
		subtitles_check.toggled.connect(_on_subtitles_changed)
	
	if save_btn:
		save_btn.pressed.connect(_on_save_pressed)
	if default_btn:
		default_btn.pressed.connect(_on_default_pressed)
	if close_btn:
		close_btn.pressed.connect(_on_close_pressed)

# ============================================
# ОБНОВЛЕНИЕ UI
# ============================================

func update_ui():
	"""Обновление всех элементов UI"""
	if music_slider:
		music_slider.value = (current_settings["music_volume"] + 80) / 80 * 100
		update_music_value()
	
	if sfx_slider:
		sfx_slider.value = (current_settings["sfx_volume"] + 80) / 80 * 100
		update_sfx_value()
	
	if resolution_option:
		resolution_option.selected = current_settings["resolution_index"]
	
	if fullscreen_check:
		fullscreen_check.button_pressed = current_settings["fullscreen"]
	
	if vsync_check:
		vsync_check.button_pressed = current_settings["vsync"]
	
	if language_option:
		language_option.selected = current_settings["language"]
	
	if subtitles_check:
		subtitles_check.button_pressed = current_settings["subtitles"]

func update_music_value():
	"""Обновление текста громкости музыки"""
	if music_value:
		var percent = int((current_settings["music_volume"] + 80) / 80 * 100)
		music_value.text = str(percent) + "%"

func update_sfx_value():
	"""Обновление текста громкости звуков"""
	if sfx_value:
		var percent = int((current_settings["sfx_volume"] + 80) / 80 * 100)
		sfx_value.text = str(percent) + "%"

# ============================================
# ЗВУК
# ============================================

func _on_music_changed(value: float):
	"""Изменение громкости музыки"""
	var percent = value / 100.0
	current_settings["music_volume"] = percent * 80 - 80
	update_music_value()
	
	if has_node("/root/Global"):
		Global.music_volume = current_settings["music_volume"]

func _on_sfx_changed(value: float):
	"""Изменение громкости звуков"""
	var percent = value / 100.0
	current_settings["sfx_volume"] = percent * 80 - 80
	update_sfx_value()
	
	if has_node("/root/Global"):
		Global.sfx_volume = current_settings["sfx_volume"]

func _on_test_sound():
	"""Тестовый звук"""
	print("🔊 Тестовый звук")
	
	var player = AudioStreamPlayer.new()
	add_child(player)
	
	var tone = AudioStreamGenerator.new()
	player.stream = tone
	player.volume_db = current_settings["sfx_volume"]
	player.play()
	
	await get_tree().create_timer(0.5).timeout
	player.queue_free()

# ============================================
# ВИДЕО
# ============================================

func _on_resolution_changed(index: int):
	"""Изменение разрешения"""
	current_settings["resolution_index"] = index
	print("📺 Разрешение:", resolutions[index])

func _on_fullscreen_changed(pressed: bool):
	"""Изменение полноэкранного режима"""
	current_settings["fullscreen"] = pressed
	print("🖥️ Полный экран:", pressed)

func _on_vsync_changed(pressed: bool):
	"""Изменение VSync"""
	current_settings["vsync"] = pressed
	print("🔄 VSync:", pressed)

# ============================================
# ИГРА
# ============================================

func _on_language_changed(index: int):
	"""Изменение языка"""
	current_settings["language"] = index
	var lang = "Русский" if index == 0 else "English"
	print("🌐 Язык:", lang)

func _on_subtitles_changed(pressed: bool):
	"""Изменение субтитров"""
	current_settings["subtitles"] = pressed
	print("📝 Субтитры:", pressed)

# ============================================
# СОХРАНЕНИЕ
# ============================================

func save_settings():
	"""Сохранение настроек"""
	var config = ConfigFile.new()
	
	config.set_value("audio", "music_volume", current_settings["music_volume"])
	config.set_value("audio", "sfx_volume", current_settings["sfx_volume"])
	config.set_value("video", "resolution_index", current_settings["resolution_index"])
	config.set_value("video", "fullscreen", current_settings["fullscreen"])
	config.set_value("video", "vsync", current_settings["vsync"])
	config.set_value("game", "language", current_settings["language"])
	config.set_value("game", "subtitles", current_settings["subtitles"])
	
	config.save("user://settings.cfg")
	print("💾 Настройки сохранены")

func load_settings():
	"""Загрузка настроек"""
	var config = ConfigFile.new()
	
	if config.load("user://settings.cfg") != OK:
		print("📭 Настройки по умолчанию")
		return
	
	current_settings["music_volume"] = config.get_value("audio", "music_volume", -10)
	current_settings["sfx_volume"] = config.get_value("audio", "sfx_volume", -5)
	current_settings["resolution_index"] = config.get_value("video", "resolution_index", 3)
	current_settings["fullscreen"] = config.get_value("video", "fullscreen", false)
	current_settings["vsync"] = config.get_value("video", "vsync", true)
	current_settings["language"] = config.get_value("game", "language", 0)
	current_settings["subtitles"] = config.get_value("game", "subtitles", true)
	
	print("📂 Настройки загружены")

func apply_video_settings():
	"""Применение видео настроек"""
	var res = resolutions[current_settings["resolution_index"]]
	DisplayServer.window_set_size(res)
	
	if current_settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	if current_settings["vsync"]:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

func reset_to_default():
	"""Сброс настроек"""
	current_settings = {
		"music_volume": -10,
		"sfx_volume": -5,
		"resolution_index": 3,
		"fullscreen": false,
		"vsync": true,
		"language": 0,
		"subtitles": true
	}
	update_ui()
	print("↺ Сброс к стандарту")

# ============================================
# КНОПКИ
# ============================================

func _on_save_pressed():
	save_settings()
	apply_video_settings()
	show_message("✅ Сохранено!")

func _on_default_pressed():
	reset_to_default()
	show_message("↺ Сброшено!")

func _on_close_pressed():
	save_settings()
	queue_free()

func show_message(text: String):
	var label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(0.3, 0.9, 0.3))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(get_viewport().size.x / 2 - 100, 50)
	add_child(label)
	await get_tree().create_timer(1.5).timeout
	label.queue_free()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		_on_close_pressed()
