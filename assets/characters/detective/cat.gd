extends CharacterBody2D

@export var walk_speed = 100.0    # Скорость ходьбы
@export var run_speed = 200.0     # Скорость бега
@onready var animated_sprite = $AnimatedSprite2D

var current_speed = walk_speed    # Текущая скорость
var is_running = false            # Бежит ли персонаж
var health: int = 100             # Здоровье для сохранения

func _ready():
	# ВАЖНО: Добавляем игрока в группу "player"
	add_to_group("player")
	
	# Загружаем сохраненную позицию при старте
	_load_saved_position()
	
	# ПРОВЕРЯЕМ ТЕЛЕПОРТАЦИЮ
	call_deferred("check_teleport")

func _physics_process(_delta):
	# Проверяем Shift для бега
	is_running = Input.is_key_pressed(KEY_SHIFT)
	
	# Выбираем скорость
	current_speed = run_speed if is_running else walk_speed
	
	# Собираем ввод с клавиш
	var input_vector = Vector2.ZERO
	
	# W или ↑
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		input_vector.y -= 1
	
	# S или ↓  
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		input_vector.y += 1
		
	# A или ←
	if Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		input_vector.x -= 1
		
	# D или →
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		input_vector.x += 1
	
	# Нормализуем если двигаемся по диагонали
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
	
	# Двигаемся с выбранной скоростью
	velocity = input_vector * current_speed
	
	# Выбираем анимацию
	update_animation(input_vector)
	
	move_and_slide()

func update_animation(input_vector):
	if animated_sprite == null:
		return
	
	# Если нет движения - idle
	if input_vector.length() == 0:
		animated_sprite.play("Idle")
		return
	
	# Определяем какая анимация нужна
	var animation_name = ""
	
	# Выбираем основное направление
	if abs(input_vector.x) > abs(input_vector.y):
		# Горизонтальное движение
		if input_vector.x > 0:
			animation_name = "run"  # Вправо
			animated_sprite.flip_h = false
		else:
			animation_name = "run"  # Влево (зеркалим)
			animated_sprite.flip_h = true
	else:
		# Вертикальное движение
		if input_vector.y > 0:
			animation_name = "texture_forward"  # Вниз
		else:
			animation_name = "texture_backward" # Вверх
	
	# Если бежим И есть анимация run - используем её
	if is_running and animated_sprite.sprite_frames.has_animation("run"):
		# Бег использует ту же логику направления
		animated_sprite.play("run_2")
		
		# Направление для бега (зеркалим если нужно)
		if input_vector.x < 0:
			animated_sprite.flip_h = true
		else:
			animated_sprite.flip_h = false
	else:
		# Ходьба или если нет анимации бега
		if animated_sprite.sprite_frames.has_animation(animation_name):
			animated_sprite.play(animation_name)
		else:
			# Если анимации нет - используем idle
			animated_sprite.play("Idle")

# ==================== ПРОСТАЯ СИСТЕМА ТЕЛЕПОРТАЦИИ ====================

func check_teleport():
	"""Проверяем, нужно ли телепортироваться"""
	
	# Проверяем метку на игроке
	if has_meta("teleport_to"):
		var target_marker = get_meta("teleport_to")
		remove_meta("teleport_to")
		
		print("🎯 Телепортируем к маркеру: ", target_marker)
		
		# Ищем маркер на сцене
		var marker = get_tree().current_scene.get_node_or_null(target_marker)
		
		if marker and marker is Marker2D:
			global_position = marker.global_position
			print("✅ Телепортирован в позицию: ", global_position)
		else:
			print("⚠ Маркер не найден: ", target_marker)

# ==================== СИСТЕМА СОХРАНЕНИЯ ====================

func _load_saved_position():
	# Проверяем есть ли система сохранения
	var save_system = get_node_or_null("/root/SaveSystem")
	if not save_system:
		print("SaveSystem не найден!")
		return
	
	# Проверяем есть ли сохранение
	if not save_system.has_save():
		print("Сохранение не найдено, начинаем с начала")
		return
	
	# Загружаем данные
	var save_data = save_system.load_game()
	if not save_data:
		print("Ошибка загрузки сохранения")
		return
	
	# Проверяем ту ли сцену мы загрузили
	var current_scene = get_tree().current_scene.scene_file_path
	if save_data["scene"] == current_scene:
		# Загружаем позицию
		var pos = save_data["position"]
		global_position = Vector2(pos["x"], pos["y"])
		print("✓ Позиция загружена:", global_position)
		
		# Загружаем здоровье
		if save_data.has("health"):
			health = save_data["health"]
			print("Здоровье загружено:", health)
	else:
		print("Сохранение для другой сцены")

# Метод для получения данных сохранения
func get_save_data() -> Dictionary:
	return {
		"scene": get_tree().current_scene.scene_file_path,
		"position": {
			"x": global_position.x,
			"y": global_position.y
		},
		"health": health,
		"is_running": is_running,
		"current_speed": current_speed
	}

# Метод для загрузки данных
func load_from_save(data: Dictionary):
	if data.has("position"):
		global_position = Vector2(data["position"]["x"], data["position"]["y"])
	
	if data.has("health"):
		health = data["health"]
