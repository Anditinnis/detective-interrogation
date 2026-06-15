extends Node
# Автозагружаемая система сохранения

const SAVE_PATH = "user://save_game.dat"

# 1. Сохранить игру (с параметром сцены)
func save_game(scene_path: String = "") -> bool:
	print("💾 Сохранение игры...")
	
	# Получаем путь к сцене
	var current_scene_path = scene_path
	if current_scene_path == "":
		current_scene_path = get_tree().current_scene.scene_file_path
	
	# Ищем игрока (только если мы в игровой сцене)
	var player = get_tree().get_first_node_in_group("player")
	var position = Vector2(100, 100)  # Позиция по умолчанию
	
	if player:
		position = player.global_position
		print("✅ Игрок найден, позиция:", position)
	else:
		print("⚠ Игрок не найден (возможно мы в меню), используем позицию по умолчанию")
	
	# Сохраняем данные
	var save_data = {
		"scene": current_scene_path,
		"position": {
			"x": position.x,
			"y": position.y
		}
	}
	
	# Сохраняем в файл
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("✅ Игра сохранена в сцену:", current_scene_path)
		return true
	else:
		print("❌ Ошибка сохранения")
		return false

# 2. Загрузить игру
func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		print("📭 Файл сохранения не найден")
		return null
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var save_data = file.get_var()
		file.close()
		print("📂 Загружено сохранение")
		return save_data
	else:
		print("❌ Ошибка чтения файла")
		return null

# 3. Проверить есть ли сохранение
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

# 4. Удалить сохранение
func delete_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		print("🗑️ Сохранение удалено")

# 5. НОВЫЙ МЕТОД: Сохранить для новой игры
func save_for_new_game(scene_path: String):
	print("💾 Создаем сохранение для новой игры...")
	
	var save_data = {
		"scene": scene_path,
		"position": {
			"x": 100,  # Стартовая позиция
			"y": 100
		}
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(save_data)
		file.close()
		print("✅ Новое сохранение создано для:", scene_path)
		return true
	else:
		print("❌ Ошибка создания сохранения")
		return false
