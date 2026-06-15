extends Node2D

@onready var player = $Cat
@onready var canvas_layer = null
@onready var hint_label = null

func _ready():
	print("=== ЗАГРУЗКА СЦЕНЫ ===")
	
	# ПРИНУДИТЕЛЬНО ИСПРАВЛЯЕМ ПУТИ ДВЕРЕЙ
	_fix_all_doors()
	
	# Ставим кота
	player.position = Vector2(0, 70)
	
	# Настраиваем камеру
	var camera = get_node_or_null("Camera2D")
	if camera:
		camera.global_position = player.global_position
		print("📷 Камера центрирована на коте")
	
	_setup_ui()
	_setup_interactables()
	
	await get_tree().process_frame
	_debug_info()

func _fix_all_doors():
	"""Принудительно исправляет пути всех дверей"""
	print("🔧 Исправляем пути дверей...")
	
	# Список дверей и правильные пути
	var door_paths = {
		"StreetDoor": "res://scenes/street.tscn",
		"ObservationDoor": "res://scenes/observation.tscn",
		"InterrogationDoor": "res://scenes/interrogation.tscn"
	}
	
	for door_name in door_paths:
		var door = get_node_or_null(door_name)
		if door:
			# Принудительно устанавливаем правильный путь
			door.next_scene_path = door_paths[door_name]
			print("✅ ", door_name, " -> ", door_paths[door_name])
		else:
			print("⚠ Дверь не найдена: ", door_name)

func _setup_ui():
	"""Создаёт простой интерфейс"""
	canvas_layer = get_node_or_null("CanvasLayer")
	if not canvas_layer:
		canvas_layer = CanvasLayer.new()
		canvas_layer.name = "CanvasLayer"
		canvas_layer.layer = 10
		add_child(canvas_layer)
		print("✅ Создан CanvasLayer")
	
	hint_label = canvas_layer.get_node_or_null("HintLabel")
	if not hint_label:
		hint_label = Label.new()
		hint_label.name = "HintLabel"
		hint_label.position = Vector2(10, 10)
		hint_label.add_theme_font_size_override("font_size", 16)
		hint_label.add_theme_color_override("font_color", Color.YELLOW)
		hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
		hint_label.add_theme_constant_override("outline_size", 2)
		hint_label.visible = false
		canvas_layer.add_child(hint_label)
		print("✅ Создан HintLabel")

func _debug_info():
	"""Выводит отладочную информацию"""
	var viewport = get_viewport()
	var viewport_size = viewport.get_visible_rect().size
	print("📐 Размер окна: ", viewport_size)
	print("🐱 Позиция кота: ", player.global_position)
	
	var camera = get_viewport().get_camera_2d()
	if camera:
		print("📷 Камера: ", camera.name, " позиция: ", camera.global_position)
	
	if player.global_position.x < 0 or player.global_position.x > viewport_size.x or \
	   player.global_position.y < 0 or player.global_position.y > viewport_size.y:
		print("⚠ Кот НЕ виден на экране!")
	else:
		print("✅ Кот виден на экране")

func _setup_interactables():
	"""Настраивает интерактивные объекты"""
	var case_file = get_node_or_null("CaseFile") or get_node_or_null("Interactables/CaseFile")
	var dossier_board = get_node_or_null("DossierBoard") or get_node_or_null("Interactables/DossierBoard")
	
	if case_file:
		_setup_interactable(case_file, "📁 ОТКРЫТЬ ДЕЛО", _on_case_file_clicked)
		print("✅ Найден CaseFile")
	
	if dossier_board:
		_setup_interactable(dossier_board, "📋 ПРОСМОТРЕТЬ ДОСЬЕ", _on_dossier_clicked)
		print("✅ Найден DossierBoard")

func _setup_interactable(obj: Area2D, hint: String, callback: Callable):
	if obj.input_event.is_connected(_on_object_clicked):
		obj.input_event.disconnect(_on_object_clicked)
	if obj.mouse_entered.is_connected(_on_object_hover):
		obj.mouse_entered.disconnect(_on_object_hover)
	if obj.mouse_exited.is_connected(_on_object_hover):
		obj.mouse_exited.disconnect(_on_object_hover)
	
	obj.input_event.connect(_on_object_clicked.bind(callback, hint))
	obj.mouse_entered.connect(_on_object_hover.bind(obj, hint, true))
	obj.mouse_exited.connect(_on_object_hover.bind(obj, hint, false))

func _on_object_clicked(_viewport, event, _shape_idx, callback: Callable, _hint: String):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("🖱 Клик")
		callback.call()

func _on_object_hover(_obj: Area2D, hint: String, entered: bool):
	if entered and hint_label:
		hint_label.text = hint
		hint_label.visible = true
	else:
		if hint_label:
			hint_label.visible = false

func _on_case_file_clicked():
	print("📁 Открыто дело")
	var scenes = ["res://scenes/crime_scene.tscn", "res://scenes/street.tscn"]
	for path in scenes:
		if ResourceLoader.exists(path):
			get_tree().change_scene_to_file(path)
			return

func _on_dossier_clicked():
	print("📋 Досье")
	if hint_label:
		hint_label.text = "📋 Улики будут здесь"
		hint_label.visible = true
		await get_tree().create_timer(2.0).timeout
		hint_label.visible = false
