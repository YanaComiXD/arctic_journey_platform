extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Message.text = "Score: " + str(GameState.current_score)


func _on_timer_timeout() -> void:
	GameState.restart()
