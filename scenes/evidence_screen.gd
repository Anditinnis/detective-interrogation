extends CanvasLayer

@onready var evidence_list = $Panel/EvidenceList
@onready var close_button = $Panel/CloseButton

func _ready():
	close_button.pressed.connect(_close)
	_update_evidence_list()

func _update_evidence_list():
	for child in evidence_list.get_children():
		child.queue_free()
	
	if has_node("/root/Global"):
		var found_any = false
		for id in Global.evidence:
			var ev = Global.evidence[id]
			var status = "✅" if ev.found else "❌"
			var label = Label.new()
			label.text = status + " " + ev.name
			label.add_theme_font_size_override("font_size", 14)
			evidence_list.add_child(label)
			if ev.found:
				found_any = true
		
		if not found_any:
			var label = Label.new()
			label.text = "📭 ПОКА НЕТ УЛИК"
			label.add_theme_font_size_override("font_size", 14)
			evidence_list.add_child(label)
	else:
		var label = Label.new()
		label.text = "❌ ОШИБКА: Global не найден"
		evidence_list.add_child(label)

func _close():
	queue_free()
