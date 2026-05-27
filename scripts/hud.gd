extends MarginContainer
@onready var life_counter = $HBoxContainer/LifeCounter.get_children()

func update_life(value):
	for heart in life_counter.size():
		life_counter[heart].visible = value > heart

func update_score(value):
	$HBoxContainer/Score.text = str(value)

func _ready() -> void:
	$HBoxContainer/Score.text = str(GameState.current_score)
	update_life(GameState.current_lives)
