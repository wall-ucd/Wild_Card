class_name LevelSelect
extends Control

const WORLD_SCRIPT = preload("res://scripts/level/world.gd")

## Buttons past the last level in world.gd's list are shown greyed out.
@export var numLevels : int = 30
@export var numColumns : int = 6
@export var spacing : float = 96
@export var buttonScale : float = 0.8
@export var unlockAll : bool = false

var buttonPreload := preload("res://scenes/ui/level_select_button.tscn")
var levelIcons : Array[LevelSelectButton]

signal goToTitleScreen

func signalTitleScreen():
	goToTitleScreen.emit()

func updateLevelsEnabled() -> void:
	for i in levelIcons.size():
		var has_level := i < WORLD_SCRIPT.levels.size() and ResourceLoader.exists(WORLD_SCRIPT.levels[i])
		levelIcons[i].disabled = (not has_level) or ((i > GlobalVariables.levelsBeaten) && !unlockAll)

func goToLevel(level : int) -> void:
	GlobalVariables.level = level
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

func _ready() -> void:
	var numRows := ceili(float(numLevels) / float(numColumns))
	var iconsRegionWidth = (numColumns - 1) * spacing
	var iconsRegionHeight = (numRows - 1) * spacing
	for i in numLevels:
		var col = i % numColumns
		var row = i / numColumns
		var posX = (size.x / 2) + (spacing * col) - iconsRegionWidth/2
		var posY = (size.y / 2) + (spacing * row) - iconsRegionHeight/2
		var newButton := buttonPreload.instantiate()
		newButton.init(Vector2(posX, posY), i)
		newButton.selected.connect(goToLevel)
		levelIcons.push_back(newButton)
		add_child(newButton)

	$Back.pressed.connect(signalTitleScreen)
	updateLevelsEnabled()

func _process(_delta: float) -> void:
	pass
