extends Node

func _ready():
	# Создаём папку
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("art"):
		dir.make_dir("art")
	if not dir.dir_exists("art/portraits"):
		dir.make_dir("art/portraits")
	
	# Параметры портретов (размер 100x100 для маленького экрана)
	var emotions = {
		"neutral": {  # Спокоен
			"bg": Color(0.3, 0.5, 0.7),
			"face": Color(0.9, 0.8, 0.7),
			"eyes": Color(0.2, 0.2, 0.2),
			"mouth": Color(0.6, 0.3, 0.2),
			"mouth_shape": "normal"
		},
		"worry": {  # Нервничает
			"bg": Color(0.4, 0.4, 0.5),
			"face": Color(0.9, 0.8, 0.7),
			"eyes": Color(0.2, 0.2, 0.2),
			"mouth": Color(0.6, 0.3, 0.2),
			"mouth_shape": "sad",
			"eyebrows": "worried"
		},
		"panic": {  # Паника
			"bg": Color(0.6, 0.3, 0.3),
			"face": Color(0.9, 0.8, 0.7),
			"eyes": Color(0.2, 0.2, 0.2),
			"mouth": Color(0.6, 0.3, 0.2),
			"mouth_shape": "open",
			"eyebrows": "high"
		},
		"broken": {  # Сломлен (со слезами)
			"bg": Color(0.4, 0.3, 0.3),
			"face": Color(0.8, 0.7, 0.6),
			"eyes": Color(0.2, 0.2, 0.2),
			"mouth": Color(0.5, 0.3, 0.2),
			"mouth_shape": "sad",
			"tears": true
		},
		"shutdown": {  # Замкнут (опущенный взгляд)
			"bg": Color(0.2, 0.2, 0.3),
			"face": Color(0.7, 0.7, 0.8),
			"eyes": Color(0.2, 0.2, 0.2),
			"mouth": Color(0.4, 0.3, 0.2),
			"mouth_shape": "line",
			"eyes_down": true
		}
	}
	
	for emotion in emotions:
		var img = Image.create(100, 100, false, Image.FORMAT_RGBA8)
		var data = emotions[emotion]
		
		# Фон (круглый)
		_draw_circle(img, Vector2(50, 50), 45, data["bg"])
		
		# Голова
		_draw_circle(img, Vector2(50, 50), 35, data["face"])
		
		# Глаза
		var eye_y = 40
		if data.has("eyes_down"):
			eye_y = 50
		_draw_circle(img, Vector2(35, eye_y), 5, data["eyes"])
		_draw_circle(img, Vector2(65, eye_y), 5, data["eyes"])
		
		# Брови (если есть)
		if data.has("eyebrows"):
			match data["eyebrows"]:
				"worried":
					_draw_line(img, Vector2(28, 32), Vector2(38, 35), Color(0.2, 0.2, 0.2))
					_draw_line(img, Vector2(72, 32), Vector2(62, 35), Color(0.2, 0.2, 0.2))
				"high":
					_draw_line(img, Vector2(28, 28), Vector2(38, 28), Color(0.2, 0.2, 0.2))
					_draw_line(img, Vector2(72, 28), Vector2(62, 28), Color(0.2, 0.2, 0.2))
		else:
			_draw_line(img, Vector2(28, 35), Vector2(38, 35), Color(0.2, 0.2, 0.2))
			_draw_line(img, Vector2(72, 35), Vector2(62, 35), Color(0.2, 0.2, 0.2))
		
		# Рот
		match data["mouth_shape"]:
			"normal":
				_draw_line(img, Vector2(45, 60), Vector2(55, 60), data["mouth"])
			"sad":
				_draw_arc(img, Vector2(50, 62), 8, 180, 360, data["mouth"])
			"open":
				_draw_circle(img, Vector2(50, 62), 5, data["mouth"])
			"line":
				_draw_line(img, Vector2(45, 58), Vector2(55, 58), data["mouth"])
		
		# Слёзы
		if data.has("tears"):
			_draw_circle(img, Vector2(28, 45), 3, Color(0.5, 0.6, 0.9, 0.7))
			_draw_circle(img, Vector2(72, 45), 3, Color(0.5, 0.6, 0.9, 0.7))
		
		var texture = ImageTexture.create_from_image(img)
		var path = "res://art/portraits/maxim_" + emotion + ".png"
		ResourceSaver.save(texture, path)
		print("✅ Создан: ", path)
	
	print("✅ Все портреты созданы! Теперь удалите этот скрипт.")
	get_tree().quit()

func _draw_circle(img: Image, center: Vector2, radius: int, color: Color):
	for x in range(center.x - radius, center.x + radius):
		for y in range(center.y - radius, center.y + radius):
			if (x - center.x) * (x - center.x) + (y - center.y) * (y - center.y) <= radius * radius:
				if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
					img.set_pixel(x, y, color)

func _draw_line(img: Image, from: Vector2, to: Vector2, color: Color):
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	var sx = 1 if from.x < to.x else -1
	var sy = 1 if from.y < to.y else -1
	var err = dx - dy
	
	var x = from.x
	var y = from.y
	
	while true:
		if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
			img.set_pixel(x, y, color)
		if x == to.x and y == to.y:
			break
		var e2 = 2 * err
		if e2 > -dy:
			err -= dy
			x += sx
		if e2 < dx:
			err += dx
			y += sy

func _draw_arc(img: Image, center: Vector2, radius: int, start_angle: int, end_angle: int, color: Color):
	for angle in range(start_angle, end_angle):
		var rad = deg_to_rad(angle)
		var x = center.x + radius * cos(rad)
		var y = center.y + radius * sin(rad)
		if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
			img.set_pixel(x, y, color)
