extends Control


func startGame() -> void:
	# start at level 1 (tutorial is before it in the list now)
	GlobalVariables.level = load("res://scripts/level/world.gd").levels.find("res://scenes/levels/level1.tscn")
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlayButton.pressed.connect(startGame)
	MusicManager.play_title_music()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
