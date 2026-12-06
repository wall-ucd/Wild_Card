extends Control

signal goToLevelSelect

func startGame() -> void:
	GlobalVariables.level = 0
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

func openLevelEditor() -> void:
	GlobalVariables.custom_level_path = ""
	GlobalVariables.custom_level_play_only = false
	get_tree().change_scene_to_file("res://scenes/editor/level_editor.tscn")

func signalLevelSelect():
	goToLevelSelect.emit()

func _ready() -> void:
	$Play.pressed.connect(startGame)
	$LevelSelect.pressed.connect(signalLevelSelect)
	if has_node("LevelEditor"):
		$LevelEditor.pressed.connect(openLevelEditor)

func _process(_delta: float) -> void:
	pass
