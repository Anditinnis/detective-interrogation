extends Node

# ============================================
# ГЛОБАЛЬНЫЕ ДАННЫЕ ИГРЫ
# ============================================

# Улики
var evidence = {
	"camera": {"name": "Запись с камер", "found": false},
	"backpack": {"name": "Рюкзак", "found": false},
	"phone": {"name": "Телефон", "found": false},
	"vendor": {"name": "Свидетель", "found": false}
}

# Состояние допроса
var interrogation_state = {
	"trust": 50,
	"fear": 30,
	"info_learned": []
}

# Настройки звука
var music_volume = -10
var sfx_volume = -5

# Текущая сцена и данные игрока
var current_scene = ""
var player_data = {}

func find_evidence(evidence_id: String) -> bool:
	if evidence.has(evidence_id) and not evidence[evidence_id].found:
		evidence[evidence_id].found = true
		print("🔍 Улика найдена: ", evidence[evidence_id].name)
		return true
	return false

func get_found_evidence() -> Array:
	var found = []
	for id in evidence:
		if evidence[id].found:
			found.append(id)
	return found

func get_info_percentage() -> int:
	var total = 4
	var learned = interrogation_state.info_learned.size()
	return int(float(learned) / total * 100)

func add_info(info_id: String):
	if info_id not in interrogation_state.info_learned:
		interrogation_state.info_learned.append(info_id)
		print("📝 Получена информация: ", info_id)

func reset_game():
	for id in evidence:
		evidence[id].found = false
	interrogation_state = {
		"trust": 50,
		"fear": 30,
		"info_learned": []
	}
	print("🔄 Данные игры сброшены")
