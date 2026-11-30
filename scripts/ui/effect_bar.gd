class_name EffectBar
extends Control

var updateCallable : Callable

const NUM_VERTICES = 40
const INNER_RADIUS = 60
const OUTER_RADIUS = 80

var animal : Globals.animal_type
var color := Color(0xFF0000FF)

func _draw() -> void:
	var points : PackedVector2Array = []
	
	# Add outer vertices
	const startAngle := 0.0
	var endAngle : float = 2 * PI * updateCallable.call()
	const angleOffset = -PI/2
	print("HI")
	var deltaAngle = (endAngle - startAngle) / (NUM_VERTICES - 1)
	
	# Add outer vertices
	for i in NUM_VERTICES:
		var curAngle = (deltaAngle * i) + startAngle
		var x = OUTER_RADIUS * cos(curAngle + angleOffset)
		var y = OUTER_RADIUS * sin(curAngle + angleOffset)
		points.append(Vector2(x, y))
	
	# Add inner vertices
	for i in NUM_VERTICES:
		var curAngle = endAngle - (deltaAngle * i)
		var x = INNER_RADIUS * cos(curAngle + angleOffset)
		var y = INNER_RADIUS * sin(curAngle + angleOffset)
		points.append(Vector2(x, y))
		print("global:" , global_position)
		print("local: ", position)
	
	draw_colored_polygon(points, color)
	
func init(pos : Vector2, animal : Globals.animal_type, color : Color, updateCallable : Callable) -> void:
	self.animal = animal
	position = pos
	self.color = color
	self.updateCallable = updateCallable

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
