extends Node2D

# Безопасное объявление переменных
@onready var evidence_container = null
@onready var exit_door = null
@onready var hint_label = null
@onready var back_button = null

# Список улик
var evidence_items = {
	"camera": {"node": null, "name": "Запись с камер", "desc": "Камера зафиксировала Максима у склада", "pos": Vector2(200, 300), "found": false},
	"backpack": {"node": null, "name": "Рюкзак", "desc": "В рюкзаке найдена заколка и конфеты", "pos": Vector2(400, 250), "found": false},
	"phone": {"node": null, "name": "Телефон", "desc": "Последний звонок был брату", "pos": Vector2(600, 350), "found": false},
	"vendor": {"node": null, "name": "Свидетель", "desc": "Продавец видел Максима с парнем", "pos": Vector2(300, 450), "found": false}
}

func _ready():
	print("=== МЕСТО ПРЕСТУПЛЕНИЯ ===")
	
	# Создаём все необходимые узлы
	_setup_scene()
	
	# Находим или создаём улики
	_find_or_create_evidence()
	
	# Настройка выхода
	if exit_door:
		_setup_exit_door()
	
	# Кнопка назад
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	
	# Загружаем сохранённые улики
	_load_evidence_state()

func _load_evidence_state():
	"""Загружает состояние улик из сохранения"""
	# Пробуем загрузить из файла
	var save_file = "user://evidence_state.save"
	if FileAccess.file_exists(save_file):
		var file = FileAccess.open(save_file, FileAccess.READ)
		var saved_data = file.get_var()
		file.close()
		
		if saved_data:
			for id in evidence_items:
				if saved_data.has(id):
					evidence_items[id].found = saved_data[id]
					if evidence_items[id].found and evidence_items[id].node:
						evidence_items[id].node.visible = false
			print("✅ Загружено состояние улик")

func _save_evidence_state():
	"""Сохраняет состояние улик"""
	var save_data = {}
	for id in evidence_items:
		save_data[id] = evidence_items[id].found
	
	var file = FileAccess.open("user://evidence_state.save", FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("💾 Сохранено состояние улик")

func _setup_scene():
	"""Создаёт все необходимые контейнеры и UI"""
	
	# Создаём контейнер для улик, если его нет
	evidence_container = get_node_or_null("Evidence")
	if not evidence_container:
		evidence_container = Node2D.new()
		evidence_container.name = "Evidence"
		add_child(evidence_container)
		print("✅ Создан контейнер Evidence")
	
	# Создаём UI контейнер
	var ui_container = get_node_or_null("UI")
	if not ui_container:
		ui_container = Node2D.new()
		ui_container.name = "UI"
		add_child(ui_container)
		print("✅ Создан контейнер UI")
	
	# Создаём метку подсказок
	hint_label = ui_container.get_node_or_null("hint_label")
	if not hint_label:
		hint_label = Label.new()
		hint_label.name = "hint_label"
		hint_label.position = Vector2(10, 10)
		hint_label.add_theme_font_size_override("font_size", 16)
		hint_label.add_theme_color_override("font_color", Color.YELLOW)
		hint_label.add_theme_color_override("font_outline_color", Color.BLACK)
		hint_label.add_theme_constant_override("outline_size", 2)
		hint_label.visible = false
		ui_container.add_child(hint_label)
		print("✅ Создана метка подсказок")
	
	# Создаём кнопку назад
	back_button = ui_container.get_node_or_null("back_button")
	if not back_button:
		back_button = Button.new()
		back_button.name = "back_button"
		back_button.text = "◄ НАЗАД"
		back_button.position = Vector2(10, 50)
		back_button.size = Vector2(100, 40)
		ui_container.add_child(back_button)
		print("✅ Создана кнопка назад")
	
	# Создаём дверь выхода
	exit_door = get_node_or_null("ExitDoor")
	if not exit_door:
		exit_door = Area2D.new()
		exit_door.name = "ExitDoor"
		exit_door.position = Vector2(850, 300)
		
		# Добавляем коллизию
		var collision = CollisionShape2D.new()
		var rect = RectangleShape2D.new()
		rect.size = Vector2(80, 120)
		collision.shape = rect
		exit_door.add_child(collision)
		
		# Добавляем спрайт
		var sprite = Sprite2D.new()
		sprite.texture = _create_door_texture()
		sprite.modulate = Color(0.6, 0.3, 0.1)
		exit_door.add_child(sprite)
		
		# Добавляем метку
		var label = Label.new()
		label.text = "🚪 ВЫХОД"
		label.position = Vector2(-30, -50)
		label.add_theme_font_size_override("font_size", 14)
		exit_door.add_child(label)
		
		add_child(exit_door)
		print("✅ Создана дверь выхода")

func _create_door_texture() -> Texture2D:
	"""Создаёт текстуру для двери"""
	var size = 80
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.5, 0.25, 0.1))
	
	# Добавляем дверную ручку
	for y in range(30, 40):
		image.set_pixel(65, y, Color.YELLOW)
	
	return ImageTexture.create_from_image(image)

func _create_evidence_texture(color: Color) -> Texture2D:
	"""Создаёт текстуру для улики"""
	var size = 40
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(color)
	
	# Добавляем рамку
	for x in range(size):
		image.set_pixel(x, 0, Color.WHITE)
		image.set_pixel(x, size-1, Color.WHITE)
		image.set_pixel(0, x, Color.WHITE)
		image.set_pixel(size-1, x, Color.WHITE)
	
	return ImageTexture.create_from_image(image)

func _find_or_create_evidence():
	"""Находит или создаёт улики"""
	
	for id in evidence_items:
		var ev_data = evidence_items[id]
		var node = evidence_container.get_node_or_null(id)
		
		if not node:
			# Создаём улику
			node = Area2D.new()
			node.name = id
			node.position = ev_data.pos
			
			# Добавляем коллизию
			var collision = CollisionShape2D.new()
			var circle = CircleShape2D.new()
			circle.radius = 20
			collision.shape = circle
			node.add_child(collision)
			
			# Добавляем спрайт
			var sprite = Sprite2D.new()
			var color = _get_evidence_color(id)
			sprite.texture = _create_evidence_texture(color)
			sprite.modulate = color
			node.add_child(sprite)
			
			# Добавляем метку
			var label = Label.new()
			label.text = ev_data.name
			label.position = Vector2(-30, -30)
			label.add_theme_font_size_override("font_size", 12)
			node.add_child(label)
			
			evidence_container.add_child(node)
			print("✅ Создана улика: ", ev_data.name)
		
		ev_data.node = node
		_setup_evidence(node, id)

func _get_evidence_color(id: String) -> Color:
	"""Возвращает цвет для улики"""
	var colors = {
		"camera": Color(0.2, 0.2, 0.3),
		"backpack": Color(0.4, 0.3, 0.2),
		"phone": Color(0.1, 0.1, 0.2),
		"vendor": Color(0.3, 0.5, 0.3)
	}
	return colors.get(id, Color.GRAY)

func _setup_evidence(node: Area2D, evidence_id: String):
	"""Настраивает улику"""
	
	# Отключаем старые сигналы
	if node.input_event.is_connected(_on_evidence_clicked):
		node.input_event.disconnect(_on_evidence_clicked)
	if node.mouse_entered.is_connected(_on_evidence_hover):
		node.mouse_entered.disconnect(_on_evidence_hover)
	if node.mouse_exited.is_connected(_on_evidence_hover):
		node.mouse_exited.disconnect(_on_evidence_hover)
	
	# Подключаем новые
	node.input_event.connect(_on_evidence_clicked.bind(evidence_id))
	node.mouse_entered.connect(_on_evidence_hover.bind(evidence_id, true))
	node.mouse_exited.connect(_on_evidence_hover.bind(evidence_id, false))
	
	# Проверяем, не найдена ли уже улика
	if evidence_items[evidence_id].found:
		node.visible = false

func _setup_exit_door():
	"""Настраивает дверь выхода"""
	
	# Отключаем старые сигналы
	if exit_door.input_event.is_connected(_on_exit_clicked):
		exit_door.input_event.disconnect(_on_exit_clicked)
	if exit_door.mouse_entered.is_connected(_on_exit_hover):
		exit_door.mouse_entered.disconnect(_on_exit_hover)
	if exit_door.mouse_exited.is_connected(_on_exit_hover):
		exit_door.mouse_exited.disconnect(_on_exit_hover)
	
	# Подключаем новые
	exit_door.input_event.connect(_on_exit_clicked)
	exit_door.mouse_entered.connect(_on_exit_hover.bind(true))
	exit_door.mouse_exited.connect(_on_exit_hover.bind(false))

func _on_evidence_clicked(_viewport, event, _shape_idx, evidence_id: String):
	"""Обработка клика по улике"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		
		var ev_data = evidence_items[evidence_id]
		
		# Если уже найдена - не реагируем
		if ev_data.found:
			hint_label.text = "⚠ Уже найдено"
			hint_label.visible = true
			await get_tree().create_timer(1.0).timeout
			hint_label.visible = false
			return
		
		# Находим улику
		ev_data.found = true
		ev_data.node.visible = false
		
		# Показываем сообщение
		hint_label.text = "🔍 НАЙДЕНО!\n" + ev_data.name + "\n" + ev_data.desc
		hint_label.visible = true
		
		await get_tree().create_timer(2.0).timeout
		hint_label.visible = false
		
		# Сохраняем состояние
		_save_evidence_state()
		
		# Проверяем, все ли улики найдены
		var all_found = true
		for id in evidence_items:
			if not evidence_items[id].found:
				all_found = false
				break
		
		if all_found:
			hint_label.text = "✅ Все улики собраны! Возвращайтесь в кабинет."
			hint_label.visible = true
			await get_tree().create_timer(2.0).timeout
			hint_label.visible = false

func _on_evidence_hover(evidence_id: String, entered: bool):
	"""Подсказка при наведении на улику"""
	if entered and hint_label:
		var ev_data = evidence_items[evidence_id]
		
		if not ev_data.found:
			hint_label.text = "🔍 " + ev_data.name + "\n" + ev_data.desc
			hint_label.visible = true
	else:
		if hint_label and hint_label.text != "🔍 НАЙДЕНО!":
			hint_label.visible = false

func _on_exit_clicked(_viewport, event, _shape_idx):
	"""Обработка клика на дверь выхода"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_back_pressed()

func _on_exit_hover(entered: bool):
	"""Подсказка при наведении на дверь"""
	if entered and hint_label:
		hint_label.text = "🚪 Вернуться в кабинет"
		hint_label.visible = true
	else:
		if hint_label:
			hint_label.visible = false

func _on_back_pressed():
	"""Возврат в кабинет"""
	print("🏢 Возврат в кабинет")
	
	var office_paths = [
		"res://scenes/office.tscn",
		"res://office.tscn"
	]
	
	for path in office_paths:
		if ResourceLoader.exists(path):
			get_tree().change_scene_to_file(path)
			return
	
	print("❌ Сцена кабинета не найдена!")
