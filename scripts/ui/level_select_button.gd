class_name LevelSelectButton
extends TextureButton

var level : int
signal selected(level : int)

func signalSelected() -> void:
	selected.emit(level)

func init(pos : Vector2, number : int) -> void:
	position = pos - size/2
	level = number
	$Label.text = str(number + 1)
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(signalSelected)

func _process(delta : float):
	if is_pressed() && is_hovered():
		$Label.position.y = 8
	else:
		$Label.position.y = 2
		
