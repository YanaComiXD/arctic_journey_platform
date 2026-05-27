extends Control

func _input(event):
	if event.is_action_pressed("jump") or (event is InputEventScreenTouch and $TouchScreenButton.is_pressed()):
		GameState.next_level()
		$TouchScreenButton.pressed = false
