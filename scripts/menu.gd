extends Control


func startGame() -> void:
	GlobalVariables.level = 1
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlayButton.pressed.connect(startGame)
	MusicManager.play_title_music()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
