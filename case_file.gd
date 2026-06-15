extends Area2D

@onready var label = $Label
@onready var interaction_label = $InteractionLabel
@onready var sprite = $Sprite2D

var player_in_range = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Создаём текстуру папки если нет картинки
	if not sprite.texture:
		_create_folder_texture()

func _create_folder_texture():
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.8, 0.6, 0.3))
	# Рисуем обложку папки
	image.fill_rect(Rect2(10, 20, 44, 30), Color(0.7, 0.5, 0.2))
	image.fill_rect(Rect2(15, 15, 34, 10), Color(0.6, 0.4, 0.15))
	sprite.texture = ImageTexture.create_from_image(image)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true
		interaction_label.visible = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false
		interaction_label.visible = false

func _input(event):
	if player_in_range and event.is_action_pressed("interact"):
		open_case_file()

func open_case_file():
	print("📁 Открываем дело...")
	
	# Создаём окно с уликами
	var evidence_screen = load("res://scenes/evidence_screen.tscn").instantiate()
	get_tree().root.add_child(evidence_screen)
