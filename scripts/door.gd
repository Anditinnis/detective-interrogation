extends Area2D

@export_file("*.tscn") var next_scene_path: String = ""
@export var interaction_key: String = "interact"
@export var door_id: String = ""

var player_in_range := false
var player: Node = null
var is_transitioning := false

@onready var label = $Label

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	
	if label:
		label.visible = false
	
	# Временно отключаем проверку UID
	if next_scene_path.is_empty():
		push_error("❌ Дверь: не указан путь к сцене!")
	# elif next_scene_path.contains("uid://"):
	# 	push_error("❌ Дверь", name, " использует UID! Нужен обычный путь!")
	# 	print("⚠️ Исправьте в инспекторе на: res://scenes/название.tscn")
	elif not ResourceLoader.exists(next_scene_path):
		push_error("❌ Дверь: сцена не найдена - " + next_scene_path)
	else:
		print("✅ Дверь готова -> ", next_scene_path.get_file())

func _process(_delta: float) -> void:
	if not player_in_range or is_transitioning:
		return
	if Input.is_action_just_pressed(interaction_key):
		_enter_door()

func _on_body_entered(body: Node2D) -> void:
	if _is_player(body):
		player_in_range = true
		player = body
		print("✅ Кот вошёл в дверь: ", name)
		if label:
			label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player_in_range = false
		player = null
		print("👋 Кот вышел из двери")
		if label:
			label.visible = false

func _is_player(body: Node) -> bool:
	if body.name == "Cat":
		return true
	if body.is_in_group("player"):
		return true
	return false
func _enter_door() -> void:
	if is_transitioning:
		return
	
	if next_scene_path.is_empty():
		push_error("❌ Путь к сцене пуст!")
		is_transitioning = false
		return
	
	# === НОВАЯ УНИВЕРСАЛЬНАЯ ПРОВЕРКА ===
	# Преобразуем UID в путь, если нужно
	var actual_path = next_scene_path
	if next_scene_path.begins_with("uid://"):
		actual_path = ResourceLoader.load(next_scene_path).resource_path
		print("🔄 Преобразован UID -> путь: ", actual_path)
	
	is_transitioning = true
	print("🚪 ПЕРЕХОД: ", actual_path.get_file())
	
	if not ResourceLoader.exists(actual_path):
		push_error("❌ Сцена не существует: " + actual_path)
		is_transitioning = false
		return
	
	# Сохраняем позицию
	var game_state = get_node_or_null("/root/GameState")
	if not game_state:
		game_state = Node.new()
		game_state.name = "GameState"
		get_tree().root.add_child(game_state)
	
	game_state.set_meta("door_position", global_position)
	game_state.set_meta("door_id", door_id)
	print("💾 Сохранена позиция ДВЕРИ: ", global_position)
	
	await get_tree().create_timer(0.15).timeout
	
	var error = get_tree().change_scene_to_file(actual_path)
	if error != OK:
		push_error("Ошибка перехода: " + str(error))
		is_transitioning = false
