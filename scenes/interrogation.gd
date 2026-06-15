extends Node2D

@onready var player = $Cat

func _ready():
	print("=== СЦЕНА ПОДГОТОВКИ К ДОПРОСУ ===")
	
	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.has_meta("last_position"):
		var saved_position = game_state.get_meta("last_position")
		player.global_position = saved_position
		print("✅ Восстановлена позиция игрока: ", saved_position)
		game_state.remove_meta("last_position")
	else:
		print("⚠ Нет сохранённой позиции, игрок на месте по умолчанию")
	
	if player:
		player.set_physics_process(true)
		player.visible = true
		if player.has_method("set_can_move"):
			player.set_can_move(true)
		print("✅ Игрок активен")

func save_player_position():
	var game_state = get_node_or_null("/root/GameState")
	if not game_state:
		game_state = Node.new()
		game_state.name = "GameState"
		get_tree().root.add_child(game_state)
	
	game_state.set_meta("last_position", player.global_position)
	print("💾 Сохранена позиция игрока: ", player.global_position)

func prepare_for_interrogation():
	save_player_position()
