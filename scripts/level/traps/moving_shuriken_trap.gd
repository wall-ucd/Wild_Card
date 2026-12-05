@tool
class_name MovingShurikenTrap
extends Node2D

## Pixels per second.
@export var speed := 120.0
## Seconds it waits at each end before moving back.
@export var pause_time := 0.25
## Start at PointB instead of PointA.
@export var start_at_b := false
## Colour of the track drawn between PointA and PointB.
@export var track_colour := Color(0.47, 0.3, 0.15)
## Width of the track in pixels.
@export var track_width := 4.0

enum State { MOVING, PAUSE }

const TRACK_OUTLINE := Color(0.16, 0.09, 0.05)
const OUTLINE_WIDTH := 2.0
const END_RADIUS := 4.0

@onready var saw: Area2D = $Saw
@onready var point_a: Marker2D = $PointA
@onready var point_b: Marker2D = $PointB

var state := State.MOVING
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _going_to_b := true
var _pause_left := 0.0


func _enter_tree() -> void:
	if Engine.is_editor_hint() and owner != null and scene_file_path != "":
		owner.set_editable_instance(self, true)


func _ready() -> void:
	queue_redraw()
	if Engine.is_editor_hint():
		return
	_a = point_a.global_position
	_b = point_b.global_position
	_going_to_b = not start_at_b
	saw.global_position = _b if start_at_b else _a


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var start := point_b.position if start_at_b else point_a.position
		if saw.position != start:
			saw.position = start
		queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match state:
		State.MOVING:
			var target := _b if _going_to_b else _a
			saw.global_position = saw.global_position.move_toward(target, speed * delta)
			if saw.global_position.is_equal_approx(target):
				state = State.PAUSE
				_pause_left = pause_time
		State.PAUSE:
			_pause_left -= delta
			if _pause_left <= 0.0:
				_going_to_b = not _going_to_b
				state = State.MOVING


func _draw() -> void:
	if not is_node_ready():
		return
	var a := point_a.position
	var b := point_b.position
	draw_line(a, b, TRACK_OUTLINE, track_width + OUTLINE_WIDTH * 2.0)
	draw_circle(a, END_RADIUS + OUTLINE_WIDTH, TRACK_OUTLINE)
	draw_circle(b, END_RADIUS + OUTLINE_WIDTH, TRACK_OUTLINE)
	draw_line(a, b, track_colour, track_width)
	draw_circle(a, END_RADIUS, track_colour)
	draw_circle(b, END_RADIUS, track_colour)
