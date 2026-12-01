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
	MusicManager.play_title_music()

func _process(_delta: float) -> void:
	pass
