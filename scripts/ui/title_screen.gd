extends Control

signal goToLevelSelect

func startGame() -> void:
	GlobalVariables.level = 0
	get_tree().change_scene_to_file("res://world.tscn")

func signalLevelSelect():
	goToLevelSelect.emit()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Play.pressed.connect(startGame)
	$LevelSelect.pressed.connect(signalLevelSelect)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
