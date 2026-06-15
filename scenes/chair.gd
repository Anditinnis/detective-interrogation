extends Area2D

@export var target_scene: String = "res://scenes/interrogation_room.tscn"

@onready var interaction_icon = $InteractionIcon
@onready var hint_label = $HintLabel
@onready var sit_sound = $SitSound

var player_ref = null
var can_interact = true
var e_pressed = false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	print("=====================================")
	print("🔧 СТУЛ ЗАГРУЖЕН!")
	print("📁 target_scene = ", target_scene)
	print("=====================================")
	
	if interaction_icon:
		interaction_icon.visible = false
	if hint_label:
		hint_label.visible = false
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player") and can_interact:
		player_ref = body
		if interaction_icon:
			interaction_icon.visible = true
		if hint_label:
			hint_label.visible = true
		print("✅ Игрок ПОДОШЕЛ к стулу!")

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_ref = null
		if interaction_icon:
			interaction_icon.visible = false
		if hint_label:
			hint_label.visible = false
		print("👋 Игрок ОТОШЕЛ от стула")

func _process(_delta):
	if player_ref and can_interact:
		if Input.is_key_pressed(KEY_E):
			if not e_pressed:
				e_pressed = true
				print("🔥 E НАЖАТА! Переход!")
				do_transition()
		else:
			e_pressed = false

func do_transition():
	if not player_ref:
		print("❌ Нет игрока!")
		return
	
	print("🚪 НАЧИНАЕМ ПЕРЕХОД!")
	
	can_interact = false
	
	if interaction_icon:
		interaction_icon.visible = false
	if hint_label:
		hint_label.visible = false
	
	if sit_sound and sit_sound.stream:
		sit_sound.play()
	
	save_player_position()
	
	if not ResourceLoader.exists(target_scene):
		print("❌ СЦЕНА НЕ СУЩЕСТВУЕТ: ", target_scene)
		return
	
	print("✅ Переход на: ", target_scene)
	get_tree().change_scene_to_file(target_scene)

func save_player_position():
	if not player_ref:
		return
	
	var game_state = get_node_or_null("/root/GameState")
	if not game_state:
		game_state = Node.new()
		game_state.name = "GameState"
		get_tree().root.add_child(game_state)
	
	game_state.set_meta("last_position", player_ref.global_position)
	print("💾 Сохранена позиция: ", player_ref.global_position)
