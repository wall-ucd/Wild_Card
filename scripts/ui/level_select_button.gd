class_name LevelSelectButton
extends Button

var level : int
signal selected(level : int)

func signalSelected() -> void:
	selected.emit(level)

func init(pos : Vector2, number : int, scale_factor : float = 1.0) -> void:
	pivot_offset = size / 2
	scale = Vector2.ONE * scale_factor
	position = pos - size/2
	level = number
	text = str(number + 1)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressed.connect(signalSelected)
