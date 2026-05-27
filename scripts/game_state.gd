extends Node

var num_levels = 3
var current_level = 0
var current_score = 0
var current_lives = 5
var game_scene = "res://scenes/main.tscn"
var title_screen = "res://scenes/title_screen.tscn"

func restart():
	current_level = 0
	current_score = 0
	current_lives = 5
	get_tree().call_deferred("change_scene_to_file", title_screen)

func next_level():
	current_level += 1
	if current_level <= num_levels:
		get_tree().call_deferred("change_scene_to_file", game_scene)
