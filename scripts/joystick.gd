extends CanvasLayer
signal use_move_vector
var move_vector = Vector2(0,0)
var joystick_active = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if $wasd.is_pressed():
			move_vector = calculate_move_vector(event.position)
			joystick_active = true
	if event is InputEventScreenTouch:
		if event.pressed == false:
			joystick_active = false

func _physics_process(delta: float) -> void:
	if joystick_active:
		print(move_vector)
		emit_signal("use_move_vector", move_vector)

func calculate_move_vector(event_position):
	var texture_center = $wasd.position + Vector2(64,64)
	return(event_position - texture_center).normalized()

func _on_wasd_released() -> void:
	joystick_active = false
	move_vector = Vector2(0, 0)
	emit_signal("use_move_vector", move_vector)
