extends Camera2D

@export var target: Node2D
@export var smooth_speed: float = 10.0

func _ready():
	position_smoothing_enabled = false
	
	# НАСТРАИВАЕМ ГРАНИЦЫ ПОД ВАШУ СЦЕНУ
	# Кот может ходить от x=0 до x=1400
	# Экран 480px, половина = 240px
	
	limit_left = 0        # Левая граница (0, чтобы видеть левый край)
	limit_top = 0         # Верхняя граница
	limit_right = 1400    # Правая граница (ширина офиса)
	limit_bottom = 600    # Нижняя граница (высота офиса)
	
	await get_tree().process_frame
	
	if not target:
		target = get_node("/root/Office/Cat")
		if not target:
			target = get_tree().get_first_node_in_group("player")
	
	if target:
		print("✅ Камера с границами следует за: ", target.name)
		print("📷 Границы камеры: Left=%d, Right=%d, Top=%d, Bottom=%d" % [limit_left, limit_right, limit_top, limit_bottom])
		global_position = target.global_position
	else:
		print("⚠ Камера не нашла кота!")

func _process(delta):
	if target:
		global_position = global_position.lerp(target.global_position, smooth_speed * delta)
