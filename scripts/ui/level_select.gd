class_name LevelSelect
extends Control

@export var numLevels : int = 15
@export var numColumns : int = 5
@export var spacing : float = 120
@export var buttonScale : float = 1.0
@export var unlockAll : bool = false

var buttonPreload := preload("res://scenes/ui/level_select_button.tscn")
var levelIcons : Array[LevelSelectButton]
var customButtons : Array[Button] = []
var showingCustom : bool = false

signal goToTitleScreen

func signalTitleScreen():
	goToTitleScreen.emit()

func updateLevelsEnabled() -> void:
	for i in numLevels:
		levelIcons[i].visible = !showingCustom
		levelIcons[i].disabled = (i > GlobalVariables.levelsBeaten) && !unlockAll

func goToLevel(level : int) -> void:
	GlobalVariables.custom_level_path = ""
	GlobalVariables.custom_level_play_only = false
	GlobalVariables.level = level
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://world.tscn")

func goToCustomLevel(path : String) -> void:
	GlobalVariables.custom_level_path = path
	GlobalVariables.custom_level_play_only = true
	MusicManager.play_gameplay_music()
	get_tree().change_scene_to_file("res://scenes/editor/level_editor.tscn")

func _rebuildCustomButtons() -> void:
	for btn in customButtons:
		if is_instance_valid(btn):
			btn.queue_free()
	customButtons.clear()
	var entries := CustomLevelStore.list_levels()
	var cols := numColumns
	var total := entries.size()
	if total == 0:
		return
	var rows := int(ceil(float(total) / float(cols)))
	var regionW: float = float(mini(total, cols) - 1) * spacing
	var regionH: float = float(rows - 1) * spacing
	for i in total:
		var entry := entries[i]
		var col := i % cols
		var row := int(floor(float(i) / float(cols)))
		var posX: float = (size.x / 2.0) + (spacing * float(col)) - regionW / 2.0
		var posY: float = (size.y / 2.0) + (spacing * float(row)) - regionH / 2.0
		var btn := Button.new()
		btn.text = "L%d" % int(entry["number"])
		btn.custom_minimum_size = Vector2(96, 96)
		btn.position = Vector2(posX - 48.0, posY - 48.0)
		btn.visible = showingCustom
		var level_path: String = str(entry["path"])
		btn.pressed.connect(func() -> void: goToCustomLevel(level_path))
		add_child(btn)
		customButtons.append(btn)

func toggleCustomView() -> void:
	showingCustom = !showingCustom
	if showingCustom:
		_rebuildCustomButtons()
	else:
		for btn in customButtons:
			if is_instance_valid(btn):
				btn.visible = false
	updateLevelsEnabled()
	if has_node("CustomToggle"):
		$CustomToggle.text = "Campaign" if showingCustom else "Custom"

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
	if has_node("CustomToggle"):
		$CustomToggle.pressed.connect(toggleCustomView)
	updateLevelsEnabled()

func _process(_delta: float) -> void:
	pass
