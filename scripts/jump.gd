extends CanvasLayer
signal say_jump
var joystick_active = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if $jump.is_pressed():
			emit_signal("say_jump", true)
			joystick_active = true
	if event is InputEventScreenTouch:
		if event.pressed == false:
			joystick_active = false


func _on_jump_released() -> void:
	joystick_active = false
	emit_signal("say_jump", false)
