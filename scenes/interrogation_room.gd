extends Node2D

# UI элементы
@onready var stress_bar = $StressBar
@onready var stress_value = $StressValue
@onready var trust_bar = $TrustBar
@onready var trust_value = $TrustValue
@onready var emotion_label = $EmotionLabel
@onready var suspect = $Suspect

@onready var dialogue_panel = $DialoguePanel
@onready var dialogue_text = $DialoguePanel/DialogueText
@onready var options_panel = $OptionsPanel
@onready var options_container = $OptionsPanel/OptionsContainer
@onready var next_button = $NextButton

# Состояние
var current_stress: int = 30
var current_trust: int = 50
var current_node_id: String = ""
var dialogue_data: Dictionary = {}

# Портреты
var emotion_files = {
	"neutral": "res://art/portraits/maxim_neutral.png",
	"worry": "res://art/portraits/maxim_worry.png",
	"panic": "res://art/portraits/maxim_panic.png",
	"broken": "res://art/portraits/maxim_broken.png",
	"shutdown": "res://art/portraits/maxim_shutdown.png"
}

func _ready():
	print("=== СЦЕНА ДОПРОСА ===")
	
	# Скрываем игрока
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.visible = false
	
	# Обновляем UI
	_update_ui()
	
	# Загружаем портрет по умолчанию
	_set_emotion("neutral")
	
	# Загружаем диалог
	_load_dialogue()
	
	# Подключаем кнопку
	if next_button:
		next_button.pressed.connect(_next_dialogue)
	
	# Настраиваем досье
	_setup_case_file()
	
	# Начинаем диалог
	_start_dialogue()

func _load_dialogue():
	var json_path = "res://dialogic/timelines/dialogues.json"
	
	if not FileAccess.file_exists(json_path):
		print("❌ Файл dialogues.json не найден по пути: ", json_path)
		emotion_label.text = "Файл диалога не найден!"
		return
	
	var file = FileAccess.open(json_path, FileAccess.READ)
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	
	if parse_result != OK:
		print("❌ Ошибка парсинга JSON: ", json.get_error_message())
		return
	
	var data = json.data
	if data.has("interrogation_main"):
		dialogue_data = data["interrogation_main"]
		print("✅ Диалог загружен: ", dialogue_data["title"])
	else:
		print("❌ В JSON нет раздела 'interrogation_main'")

func _start_dialogue():
	if dialogue_data.is_empty():
		emotion_label.text = "Диалог не загружен"
		return
	
	current_node_id = dialogue_data["start_node"]
	print("🚀 Начинаем с узла: ", current_node_id)
	_show_node()

func _show_node():
	var node = dialogue_data["nodes"][current_node_id]
	
	# Показываем текст
	var display_text = node["speaker"] + ": " + node["text"]
	dialogue_text.text = display_text
	dialogue_panel.visible = true
	print("📖 ", display_text)
	
	# Меняем эмоцию
	if node.has("emotion"):
		_set_emotion(node["emotion"])
	
	# Проверяем, это концовка?
	if node.has("ending") and node["ending"] == true:
		options_panel.visible = false
		next_button.visible = false
		await get_tree().create_timer(3.0).timeout
		_exit_interrogation()
		return
	
	# Если это выбор игрока
	if node.has("player_choice") and node["player_choice"] == true:
		_show_options()
		next_button.visible = false
	else:
		options_panel.visible = false
		next_button.visible = true

func _show_options():
	options_panel.visible = true
	
	for child in options_container.get_children():
		child.queue_free()
	
	var options_key = _get_options_key_for_node(current_node_id)
	
	if not dialogue_data.has(options_key):
		print("❌ Нет набора опций: ", options_key)
		return
	
	var options = dialogue_data[options_key]
	
	for opt in options:
		var btn = Button.new()
		btn.text = opt["text"]
		btn.custom_minimum_size.y = 30
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(_on_option_selected.bind(opt))
		options_container.add_child(btn)
		print("➕ Кнопка: ", opt["text"])

func _get_options_key_for_node(node_id: String) -> String:
	match node_id:
		"first_choice":
			return "options"
		"second_choice":
			return "options_second"
		"evidence_choice":
			return "options_evidence"
		"final_choice":
			return "options_final"
		_:
			return "options"

func _on_option_selected(option: Dictionary):
	print("🎯 ВЫБРАНО: ", option["text"])
	
	# Меняем параметры
	if option.has("trust_change"):
		current_trust += option["trust_change"]
	if option.has("stress_change"):
		current_stress += option["stress_change"]
	current_trust = clamp(current_trust, 0, 100)
	current_stress = clamp(current_stress, 0, 100)
	_update_ui()
	
	# Переход по ветке
	if option.has("branch"):
		current_node_id = option["branch"]
		_show_node()
		options_panel.visible = false

func _next_dialogue():
	var node = dialogue_data["nodes"][current_node_id]
	
	if node.has("next") and node["next"] != null:
		current_node_id = node["next"]
		print("➡️ Переход к узлу: ", current_node_id)
		_show_node()

func _set_emotion(emotion: String):
	if not emotion_files.has(emotion):
		return
	
	var portrait_path = emotion_files[emotion]
	
	if ResourceLoader.exists(portrait_path):
		var texture = load(portrait_path)
		if texture:
			suspect.texture = texture
			print("✅ Портрет загружен: ", portrait_path)
	else:
		# Запасной вариант - цвет
		match emotion:
			"neutral": suspect.modulate = Color(0.5, 0.5, 0.8)
			"worry": suspect.modulate = Color(0.9, 0.7, 0.3)
			"panic": suspect.modulate = Color(0.9, 0.4, 0.2)
			"broken": suspect.modulate = Color(0.7, 0.3, 0.3)
			"shutdown": suspect.modulate = Color(0.3, 0.3, 0.4)
	
	var emotion_text = ""
	match emotion:
		"neutral": emotion_text = "Спокоен"
		"worry": emotion_text = "Нервничает"
		"panic": emotion_text = "Паника"
		"broken": emotion_text = "Сломлен"
		"shutdown": emotion_text = "Замкнут"
	emotion_label.text = "🎭 " + emotion_text

func _update_ui():
	if trust_bar:
		trust_bar.value = current_trust
	if trust_value:
		trust_value.text = str(current_trust) + "%"
	if stress_bar:
		stress_bar.value = current_stress
	if stress_value:
		stress_value.text = str(current_stress) + "%"
	
	# Цвета шкал
	if stress_bar:
		if current_stress > 70:
			stress_bar.modulate = Color(0.9, 0.2, 0.2)
		elif current_stress > 40:
			stress_bar.modulate = Color(0.9, 0.6, 0.2)
		else:
			stress_bar.modulate = Color(0.3, 0.8, 0.3)
	
	if trust_bar:
		if current_trust < 30:
			trust_bar.modulate = Color(0.9, 0.2, 0.2)
		elif current_trust < 60:
			trust_bar.modulate = Color(0.9, 0.6, 0.2)
		else:
			trust_bar.modulate = Color(0.3, 0.8, 0.3)

func _exit_interrogation():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.visible = true
	
	var office_path = "res://scenes/office.tscn"
	if ResourceLoader.exists(office_path):
		get_tree().change_scene_to_file(office_path)
	else:
		print("❌ Сцена кабинета не найдена")

# ============================================
# ПАПКА С ДЕЛОМ (ДОСЬЕ) - ЕДИНАЯ ВЕРСИЯ
# ============================================

func _setup_case_file():
	var case_file = $CaseFile
	if case_file:
		# Настраиваем коллизию
		var collision = case_file.get_node("CaseFileCollision")
		if collision:
			var rect_shape = RectangleShape2D.new()
			rect_shape.size = Vector2(60, 60)
			collision.shape = rect_shape
		
		# Подключаем сигналы
		case_file.body_entered.connect(_on_case_file_entered)
		case_file.body_exited.connect(_on_case_file_exited)
		print("✅ Досье добавлено")

func _on_case_file_entered(body):
	if body.is_in_group("player"):
		var label = $CaseFile/CaseFileInteraction
		if label:
			label.visible = true

func _on_case_file_exited(body):
	if body.is_in_group("player"):
		var label = $CaseFile/CaseFileInteraction
		if label:
			label.visible = false

func _input(event):
	if event.is_action_pressed("interact"):
		var case_file = $CaseFile
		if case_file:
			var overlapping_bodies = case_file.get_overlapping_bodies()
			for body in overlapping_bodies:
				if body.is_in_group("player"):
					_open_dossier()
					return

func _open_dossier():
	print("📁 Открываем досье...")
	
	# Создаём окно с уликами
	var evidence_screen = load("res://scenes/evidence_screen.tscn")
	if evidence_screen:
		var screen = evidence_screen.instantiate()
		get_tree().root.add_child(screen)
	else:
		print("❌ evidence_screen.tscn не найден")
		_show_simple_dossier()

func _show_simple_dossier():
	var panel = Panel.new()
	panel.size = Vector2(300, 200)
	panel.position = Vector2(90, 35)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.15, 0.95)
	panel.add_theme_stylebox_override("panel", style)
	
	var label = Label.new()
	label.text = "📁 ДЕЛО №173\n\n"
	
	if has_node("/root/Global"):
		var has_evidence = false
		for id in Global.evidence:
			var ev = Global.evidence[id]
			label.text += "\n" + ("✅" if ev.found else "❌") + " " + ev.name
			if ev.found:
				has_evidence = true
		if not has_evidence:
			label.text += "\n📭 ПОКА НЕТ УЛИК"
	else:
		label.text += "\n❌ Ошибка: Global не найден"
	
	label.position = Vector2(10, 10)
	label.size = Vector2(280, 160)
	
	var close_btn = Button.new()
	close_btn.text = "ЗАКРЫТЬ"
	close_btn.position = Vector2(100, 160)
	close_btn.size = Vector2(100, 30)
	close_btn.pressed.connect(panel.queue_free)
	
	panel.add_child(label)
	panel.add_child(close_btn)
	add_child(panel)
