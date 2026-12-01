extends Control

signal goToLevelSelect

func startGame() -> void:
	GlobalVariables.level = 0
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

func signalLevelSelect():
	goToLevelSelect.emit()

func _ready() -> void:
	$Play.pressed.connect(startGame)
	$LevelSelect.pressed.connect(signalLevelSelect)

func _process(_delta: float) -> void:
	pass
