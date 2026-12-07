extends Node

const LEVEL := "res://scenes/levels/intro_level.tscn"


func _ready() -> void:
	var levels: Array = load("res://scripts/level/world.gd").levels
	GlobalVariables.level = levels.find(LEVEL)
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file.call_deferred("res://world.tscn")
