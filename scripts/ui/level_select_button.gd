class_name LevelSelectButton
extends Button

var level : int

func init(pos : Vector2, number : int) -> void:
	position = pos - size/2
	level = number
	text = str(number + 1)
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
