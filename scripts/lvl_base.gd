extends Node2D
signal score_changed
var item_scene = load("res://scenes/item.tscn")
var door_scene = load("res://scenes/door.tscn")
var score =0: set = set_score

func spawn_items():
	var item_cell = $Items.get_used_cells()
	for cell in item_cell:
		var data = $Items.get_cell_tile_data(cell)
		var type = data.get_custom_data("type")
		if type == "door":
			var door = door_scene.instantiate()
			add_child(door)
			door.position = $Items.map_to_local(cell)
			door.body_entered.connect(_on_door_entered)
		else:
			var item = item_scene.instantiate()
			add_child(item)
			item.init(type, $Items.map_to_local(cell))
			item.picked_up.connect(self._on_item_picked_up)

func _on_item_picked_up():
	GameState.current_score += 1
	score_changed.emit(GameState.current_score)

func _on_door_entered(_body):
	if GameState.current_level < 3:
		GameState.next_level()
	else:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/win.tscn")

func set_score(value):
	score = value
	score_changed.emit(score)

func _ready() -> void:
	spawn_items()
	$Items.hide()
	$Player.reset($SpawnPoint.position)
	set_camera_limits()
	create_ladders()

func set_camera_limits():
	var map_size = $World.get_used_rect()
	var cell_size = $World.tile_set.tile_size
	$Player/Camera2D.limit_left = (map_size.position.x -5) * cell_size.x
	$Player/Camera2D.limit_right = (map_size.end.x + 5) * cell_size.x

func _on_player_died() -> void:
	GameState.restart()

func create_ladders():
	var cells = $Special.get_used_cells()
	for cell in cells:
		var data = $Special.get_cell_tile_data(cell)
		if data.get_custom_data("special") == "ladder":
			var c = CollisionShape2D.new()
			c.position = $Special.map_to_local(cell)
			var s = RectangleShape2D.new()
			s.size = Vector2(10, 32)
			c.shape = s
			$Ladders.add_child(c)
