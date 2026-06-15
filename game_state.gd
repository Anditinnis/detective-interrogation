extends Node

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("✅ GameState готов")

func get_spawn_point() -> String:
	if has_meta("spawn_point"):
		var point = get_meta("spawn_point")
		remove_meta("spawn_point")
		return point
	return ""

func clear_spawn_point():
	if has_meta("spawn_point"):
		remove_meta("spawn_point")
