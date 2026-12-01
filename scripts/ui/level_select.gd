class_name LevelSelect
extends Control

@export var numLevels : int = 15
@export var numColumns : int = 5
@export var spacing : float = 120
@export var buttonScale : float = 1.0
@export var unlockAll : bool = false

var buttonPreload := preload("res://scenes/ui/level_select_button.tscn")
var levelIcons : Array[LevelSelectButton]

signal goToTitleScreen

func signalTitleScreen():
	goToTitleScreen.emit()

func updateLevelsEnabled() -> void:
	for i in numLevels:
		levelIcons[i].disabled = (i > GlobalVariables.levelsBeaten) && !unlockAll

func goToLevel(level : int) -> void:
	GlobalVariables.level = level
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

func _ready() -> void:
	var numRows = ceil(numLevels / numColumns)
	var iconsRegionWidth = (numColumns - 1) * spacing
	var iconsRegionHeight = (numRows - 1) * spacing
	for i in numLevels:
		var col = i % numColumns
		var row = floor(i / numColumns)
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
