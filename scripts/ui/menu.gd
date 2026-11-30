extends Control

var inLevelSelect = false

func hideLevelSelect():
	$LevelSelect.hide()
	$TitleScreen.show()
	
func showLevelSelect():
	$LevelSelect.show()
	$TitleScreen.hide()

func _ready() -> void:
	$TitleScreen.goToLevelSelect.connect(showLevelSelect)
	$LevelSelect.goToTitleScreen.connect(hideLevelSelect)
	hideLevelSelect()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
