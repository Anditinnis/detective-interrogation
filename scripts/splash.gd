extends Control

# ============================================
# КАТ-СЦЕНА ПЕРЕД ЗАПУСКОМ
# Чёрный экран → Логотип → Предупреждение → Меню
# ============================================

# UI элементы
@onready var black_screen = $BlackScreen
@onready var studio_logo = $LogoContainer/studio_logo
@onready var warning_panel = $LogoContainer/warning_panel
@onready var warning_title = $LogoContainer/warning_panel/warning_title
@onready var warning_text = $LogoContainer/warning_panel/warning_text
@onready var continue_hint = $LogoContainer/warning_panel/continue_hint
@onready var engine_logo = $LogoContainer/engine_logo
@onready var fade_overlay = $FadeOverlay
@onready var timer = $Timer

# Состояния
enum SplashState {
	BLACK,
	STUDIO_LOGO,
	WARNING,
	ENGINE_LOGO,
	TRANSITION
}

var current_state = SplashState.BLACK
var can_skip = false
var skip_requested = false

# Время показа (в секундах)
var timings = {
	"black": 0.5,
	"studio_logo": 2.0,
	"warning": 3.0,
	"engine_logo": 2.0,
	"fade": 0.3
}

# ============================================
# ИНИЦИАЛИЗАЦИЯ
# ============================================

func _ready():
	print("=== ЗАСТАВКА ===")
	
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Настройка стилей текста (позиционирование уже в сцене)
	setup_styles()
	
	# Скрываем всё, кроме чёрного экрана
	setup_initial_state()
	
	# Запускаем последовательность
	start_splash_sequence()

func setup_styles():
	"""Настройка стилей текста (позиционирование задаётся в сцене)"""
	
	# Стиль панели предупреждения
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.016, 0.016, 0.032, 0.95)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.612, 0.133, 0.136, 1.0)
	panel_style.corner_radius_top_left = 10
	panel_style.corner_radius_top_right = 10
	panel_style.corner_radius_bottom_left = 10
	panel_style.corner_radius_bottom_right = 10
	warning_panel.add_theme_stylebox_override("panel", panel_style)
	
	# Стили текста
	warning_title.add_theme_font_size_override("font_size", 16)
	warning_title.add_theme_color_override("font_color", Color(0.832, 0.0, 0.133, 1.0))
	
	warning_text.add_theme_font_size_override("font_size", 11)
	warning_text.add_theme_color_override("font_color", Color(0.737, 0.737, 0.737, 1.0))
	
	continue_hint.add_theme_font_size_override("font_size", 9)
	continue_hint.add_theme_color_override("font_color", Color(0.634, 0.634, 0.634, 1.0))

func setup_initial_state():
	"""Настройка начального состояния"""
	black_screen.color = Color.BLACK
	black_screen.visible = true
	
	studio_logo.visible = false
	warning_panel.visible = false
	engine_logo.visible = false
	
	fade_overlay.color = Color.BLACK
	fade_overlay.visible = true
	
	timer.one_shot = true
	timer.wait_time = timings["black"]
	timer.start()

func start_splash_sequence():
	"""Запуск последовательности заставки"""
	await timer.timeout
	show_studio_logo()

# ============================================
# ЭТАП 1: ЛОГОТИП СТУДИИ
# ============================================

func show_studio_logo():
	current_state = SplashState.STUDIO_LOGO
	can_skip = true
	skip_requested = false
	
	print("📺 Показ логотипа студии")
	
	var tween = create_tween()
	tween.tween_property(fade_overlay, "color:a", 0.0, timings["fade"])
	await tween.finished
	
	studio_logo.visible = true
	studio_logo.modulate = Color(1, 1, 1, 0)
	
	tween = create_tween()
	tween.tween_property(studio_logo, "modulate:a", 1.0, 0.5)
	
	timer.wait_time = timings["studio_logo"]
	timer.start()
	
	while timer.time_left > 0 and not skip_requested:
		await get_tree().process_frame
	
	if skip_requested:
		print("⏩ Пропуск логотипа студии")
		timer.stop()
		skip_requested = false
	
	tween = create_tween()
	tween.tween_property(studio_logo, "modulate:a", 0.0, 0.3)
	await tween.finished
	
	studio_logo.visible = false
	show_warning()

# ============================================
# ЭТАП 2: ПРЕДУПРЕЖДЕНИЕ
# ============================================

func show_warning():
	current_state = SplashState.WARNING
	can_skip = true
	skip_requested = false
	
	print("⚠️ Показ предупреждения")
	
	warning_panel.visible = true
	warning_panel.modulate = Color(1, 1, 1, 0)
	
	var tween = create_tween()
	tween.tween_property(warning_panel, "modulate:a", 1.0, 0.5)
	await tween.finished
	
	await get_tree().create_timer(0.5).timeout
	
	continue_hint.visible = true
	continue_hint.modulate = Color(1, 1, 1, 0)
	
	tween = create_tween()
	tween.tween_property(continue_hint, "modulate:a", 1.0, 0.5)
	await tween.finished
	
	timer.wait_time = timings["warning"]
	timer.start()
	
	while timer.time_left > 0 and not skip_requested:
		await get_tree().process_frame
	
	if skip_requested:
		print("⏩ Предупреждение пропущено")
		timer.stop()
		skip_requested = false
	
	tween = create_tween()
	tween.tween_property(warning_panel, "modulate:a", 0.0, 0.3)
	await tween.finished
	
	warning_panel.visible = false
	continue_hint.visible = false
	
	show_engine_logo()

# ============================================
# ЭТАП 3: ЛОГОТИП ДВИЖКА
# ============================================

func show_engine_logo():
	current_state = SplashState.ENGINE_LOGO
	can_skip = true
	skip_requested = false
	
	print("🎮 Показ логотипа движка")
	
	engine_logo.visible = true
	engine_logo.modulate = Color(1, 1, 1, 0)
	
	var tween = create_tween()
	tween.tween_property(engine_logo, "modulate:a", 1.0, 0.5)
	await tween.finished
	
	timer.wait_time = timings["engine_logo"]
	timer.start()
	
	while timer.time_left > 0 and not skip_requested:
		await get_tree().process_frame
	
	if skip_requested:
		print("⏩ Пропуск логотипа движка")
		timer.stop()
		skip_requested = false
	
	tween = create_tween()
	tween.tween_property(engine_logo, "modulate:a", 0.0, 0.3)
	await tween.finished
	
	engine_logo.visible = false
	go_to_menu()

# ============================================
# ПЕРЕХОД В ГЛАВНОЕ МЕНЮ
# ============================================

func go_to_menu():
	current_state = SplashState.TRANSITION
	can_skip = false
	
	print("🚪 Переход в главное меню")
	
	var tween = create_tween()
	tween.tween_property(fade_overlay, "color:a", 1.0, timings["fade"])
	await tween.finished
	
	var menu_path = "res://menu.tscn"
	if not ResourceLoader.exists(menu_path):
		menu_path = "res://scenes/menu.tscn"
	
	if ResourceLoader.exists(menu_path):
		get_tree().change_scene_to_file(menu_path)
	else:
		print("❌ Не найден файл меню!")
		get_tree().quit()

# ============================================
# ОБРАБОТКА ВВОДА
# ============================================

func _input(event):
	if not can_skip:
		return
	
	var is_press = false
	
	if event is InputEventKey and event.pressed and not event.echo:
		is_press = true
	if event is InputEventMouseButton and event.pressed:
		is_press = true
	if event is InputEventJoypadButton and event.pressed:
		is_press = true
	
	if is_press:
		skip_requested = true
		print("⏩ Пропуск")
