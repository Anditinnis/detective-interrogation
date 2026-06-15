# interrogation_ui.gd
extends Control

signal interrogation_finished(result: Dictionary)

# UI элементы
@onready var suspect_sprite = $SuspectSprite
@onready var suspect_animation = $SuspectSprite/AnimationPlayer
@onready var stress_bar = $HUD/StressBar
@onready var trust_bar = $HUD/TrustBar
@onready var emotion_icon = $HUD/EmotionIcon
@onready var dialogue_text = $DialogueBox/RichTextLabel
@onready var options_container = $OptionsContainer
@onready var case_file_button = $HUD/CaseFileButton
@onready var close_case_button = $CaseFilePanel/CloseButton
@onready var case_file_panel = $CaseFilePanel

# Данные допроса
var current_stress = 30
var current_trust = 50
var current_emotion = "neutral"
var interrogation_active = true
var current_question_index = 0

# Данные вопросов и ответов
var interrogation_data = {
	"questions": [
		{
			"text": "Как тебя зовут?",
			"options": [
				{"text": "📋 Спокойно: Представься", "tactic": "calm", "effect": {"trust": 5, "stress": -5}},
				{"text": "⚠️ Строго: Назови имя!", "tactic": "pressure", "effect": {"trust": -5, "stress": 10}},
				{"text": "🔴 Агрессивно: Быстро имя!", "tactic": "aggressive", "effect": {"trust": -10, "stress": 20}}
			],
			"responses": {
				"calm": "Меня... меня зовут Максим...",
				"pressure": "Максим... Я Максим...",
				"aggressive": "Максим! Не кричите на меня!"
			}
		},
		{
			"text": "Что ты делал на месте преступления?",
			"options": [
				{"text": "📋 Спокойно: Расскажи что видел", "tactic": "calm", "effect": {"trust": 5, "stress": -5}},
				{"text": "⚠️ Строго: Говори правду!", "tactic": "pressure", "effect": {"trust": -5, "stress": 10}},
				{"text": "📁 Предъявить улику (камеры)", "tactic": "evidence", "effect": {"trust": 10, "stress": 15}, "evidence_needed": "camera"}
			],
			"responses": {
				"calm": "Я... я просто проходил мимо... Ничего не видел...",
				"pressure": "Я ничего не делал! Честно!",
				"evidence": "Откуда у вас это видео? Ладно... я там был..."
			}
		},
		{
			"text": "Где твой брат?",
			"options": [
				{"text": "📋 Спокойно: Расскажи о брате", "tactic": "calm", "effect": {"trust": 5, "stress": 5}},
				{"text": "⚠️ Строго: Где он?", "tactic": "pressure", "effect": {"trust": -5, "stress": 15}},
				{"text": "📁 Предъявить улику (телефон)", "tactic": "evidence", "effect": {"trust": 15, "stress": 10}, "evidence_needed": "phone"}
			],
			"responses": {
				"calm": "Он... он уехал... Я не знаю куда...",
				"pressure": "Я не скажу! Он ни в чём не виноват!",
				"evidence": "Вы нашли телефон? Хорошо... он в подвале старого дома..."
			}
		}
	]
}

# Глобальный объект с уликами
var Global = null

func _ready():
	# Находим Global
	if has_node("/root/Global"):
		Global = get_node("/root/Global")
	
	setup_ui()
	start_interrogation()

func setup_ui():
	# Настройка шкал
	stress_bar.max_value = 100
	stress_bar.value = current_stress
	trust_bar.max_value = 100
	trust_bar.value = current_trust
	
	# Скрываем панель дела
	case_file_panel.visible = false
	
	# Кнопка дела
	if case_file_button:
		case_file_button.pressed.connect(_on_case_file_pressed)
	
	if close_case_button:
		close_case_button.pressed.connect(_on_close_case_pressed)

func start_interrogation():
	dialogue_text.text = "[center]Вы садитесь за стол напротив подозреваемого.\nОн выглядит напуганным и опускает глаза.[/center]"
	
	await get_tree().create_timer(2.0).timeout
	show_next_question()

func show_next_question():
	if current_question_index >= interrogation_data["questions"].size():
		end_interrogation("success", "Допрос завершён. Вы получили показания.")
		return
	
	var question = interrogation_data["questions"][current_question_index]
	
	# Проверяем доступные опции (нужны ли улики)
	var available_options = []
	for opt in question["options"]:
		if opt.has("evidence_needed"):
			# Проверяем, найдена ли улика
			var evidence_found = false
			if Global and Global.evidence.has(opt["evidence_needed"]):
				evidence_found = Global.evidence[opt["evidence_needed"]].get("found", false)
			
			if not evidence_found:
				continue  # Пропускаем опцию, если улика не найдена
		
		available_options.append(opt)
	
	show_question(question["text"], available_options)

func show_question(text: String, options: Array):
	dialogue_text.text = text
	clear_options()
	
	for i in range(options.size()):
		var opt = options[i]
		var button = Button.new()
		button.text = opt["text"]
		button.size = Vector2(400, 40)
		
		# Стилизация кнопок
		if opt.has("tactic"):
			match opt["tactic"]:
				"calm":
					button.add_theme_color_override("font_color", Color(0.3, 0.8, 0.3))
				"pressure":
					button.add_theme_color_override("font_color", Color(0.9, 0.6, 0.2))
				"aggressive":
					button.add_theme_color_override("font_color", Color(0.9, 0.2, 0.2))
				"evidence":
					button.add_theme_color_override("font_color", Color(0.3, 0.5, 0.9))
		
		button.pressed.connect(_on_option_selected.bind(i, opt))
		options_container.add_child(button)

func clear_options():
	for child in options_container.get_children():
		child.queue_free()

func _on_option_selected(index: int, option: Dictionary):
	# Блокируем кнопки
	for child in options_container.get_children():
		child.disabled = true
	
	# Применяем эффекты
	if option.has("effect"):
		current_trust += option.effect.get("trust", 0)
		current_stress += option.effect.get("stress", 0)
		
		current_trust = clamp(current_trust, 0, 100)
		current_stress = clamp(current_stress, 0, 100)
		
		update_bars()
	
	# Обновляем эмоцию
	update_emotion_by_state()
	
	# Показываем ответ подозреваемого
	var question = interrogation_data["questions"][current_question_index]
	var response = question["responses"].get(option.get("tactic", "calm"), "Я не знаю...")
	
	await show_suspect_response(response)
	
	# Переходим к следующему вопросу
	current_question_index += 1
	show_next_question()

func show_suspect_response(response: String):
	# Анимация речи
	if suspect_animation and suspect_animation.has_animation("talk"):
		suspect_animation.play("talk")
	
	dialogue_text.text = "[color=yellow]Максим:[/color] " + response
	
	await get_tree().create_timer(2.0).timeout
	
	if suspect_animation:
		suspect_animation.play("idle")

func update_bars():
	# Плавная анимация шкал
	var tween_trust = create_tween()
	tween_trust.tween_property(trust_bar, "value", current_trust, 0.3)
	
	var tween_stress = create_tween()
	tween_stress.tween_property(stress_bar, "value", current_stress, 0.3)
	
	# Цвет шкалы стресса
	if current_stress > 70:
		stress_bar.modulate = Color.RED
	elif current_stress > 40:
		stress_bar.modulate = Color.YELLOW
	else:
		stress_bar.modulate = Color.GREEN

func update_emotion_by_state():
	var emotion = "neutral"
	
	if current_stress > 80:
		emotion = "panic"
	elif current_stress > 60:
		emotion = "fear"
	elif current_stress > 30:
		if current_trust < 30:
			emotion = "angry"
		else:
			emotion = "worry"
	else:
		if current_trust > 70:
			emotion = "relief"
	
	update_emotion(emotion)

func update_emotion(emotion: String):
	current_emotion = emotion
	
	# Меняем спрайт персонажа
	if suspect_animation:
		match emotion:
			"worry":
				suspect_animation.play("look_down")
			"fear":
				suspect_animation.play("shiver")
			"panic":
				suspect_animation.play("cover_face")
			"angry":
				suspect_animation.play("clench_fist")
			"relief":
				suspect_animation.play("sigh")
			_:
				suspect_animation.play("idle")
	
	# Анимация иконки эмоции
	if emotion_icon:
		var tween = create_tween()
		emotion_icon.scale = Vector2(0, 0)
		tween.tween_property(emotion_icon, "scale", Vector2(1, 1), 0.2)

func _on_case_file_pressed():
	# Показываем панель с уликами
	case_file_panel.visible = true
	
	# Заполняем улики
	var evidence_list = $CaseFilePanel/EvidenceList
	evidence_list.clear()
	
	if Global:
		for evidence_id in Global.evidence:
			var ev = Global.evidence[evidence_id]
			var status = "✅" if ev.get("found", false) else "❌"
			evidence_list.add_item(status + " " + ev.get("name", evidence_id))

func _on_close_case_pressed():
	case_file_panel.visible = false

func end_interrogation(result: String, message: String):
	interrogation_active = false
	dialogue_text.text = "[center]" + message + "[/center]"
	clear_options()
	
	# Сохраняем результаты в Global
	if Global:
		Global.interrogation_state.trust = current_trust
		Global.interrogation_state.fear = current_stress
	
	# Кнопка выхода
	var exit_button = Button.new()
	exit_button.text = "Выйти из камеры"
	exit_button.size = Vector2(200, 40)
	exit_button.pressed.connect(_exit_interrogation)
	options_container.add_child(exit_button)

func _exit_interrogation():
	interrogation_finished.emit({
		"result": "completed",
		"trust": current_trust,
		"stress": current_stress
	})
	queue_free()
