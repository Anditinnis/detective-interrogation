extends Node2D

@onready var player = $Cat

func _ready():
	print("=== НАБЛЮДЕНИЕ ===")
	
	# Восстанавливаем позицию игрока
	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.has_meta("last_position"):
		var saved_position = game_state.get_meta("last_position")
		player.global_position = saved_position
		print("✅ Восстановлена позиция игрока: ", saved_position)
		game_state.remove_meta("last_position")
	else:
		print("⚠ Нет сохранённой позиции, игрок на месте по умолчанию")
