@tool
class_name SpikeRunnerTrap
extends Node2D

## Pixels per second.
@export var speed := 110.0
## Seconds it waits at each end before rolling back.
@export var pause_time := 0.25
## Start at PointB instead of PointA.
@export var start_at_b := false

enum State { MOVING, PAUSE }

const RUMBLE_STEP := 0.08

@onready var cart: Area2D = $Cart
@onready var sprite: AnimatedSprite2D = $Cart/Sprite
@onready var hitbox: CollisionShape2D = $Cart/Hitbox
@onready var point_a: Marker2D = $PointA
@onready var point_b: Marker2D = $PointB

var state := State.MOVING
var _a := Vector2.ZERO
var _b := Vector2.ZERO
var _going_to_b := true
var _pause_left := 0.0
var _hitbox_x := 0.0
var _rumble_time := 0.0


func _enter_tree() -> void:
	if Engine.is_editor_hint() and owner != null and scene_file_path != "":
		owner.set_editable_instance(self, true)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_a = point_a.global_position
	_b = point_b.global_position
	_going_to_b = not start_at_b
	cart.global_position = _b if start_at_b else _a
	_hitbox_x = hitbox.position.x
	sprite.play("run")
	_face_target()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		var start := point_b.position if start_at_b else point_a.position
		if cart.position != start:
			cart.position = start
		queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match state:
		State.MOVING:
			var target := _target()
			cart.global_position = cart.global_position.move_toward(target, speed * delta)
			_rumble_time += delta
			sprite.position.y = -2.0 if fmod(_rumble_time, RUMBLE_STEP * 2.0) < RUMBLE_STEP else 0.0
			if cart.global_position.is_equal_approx(target):
				sprite.position.y = 0.0
				state = State.PAUSE
				_pause_left = pause_time
		State.PAUSE:
			_pause_left -= delta
			if _pause_left <= 0.0:
				_going_to_b = not _going_to_b
				_face_target()
				state = State.MOVING


func _target() -> Vector2:
	return _b if _going_to_b else _a


func _face_target() -> void:
	var dx := _target().x - cart.global_position.x
	if absf(dx) > 0.01:
		var left := dx < 0.0
		sprite.flip_h = left
		hitbox.position.x = -_hitbox_x if left else _hitbox_x


func _draw() -> void:
	if not Engine.is_editor_hint() or not is_node_ready():
		return
	var colour := Color(1.0, 0.35, 0.3, 0.9)
	draw_line(point_a.position, point_b.position, colour, 2.0)
	draw_circle(point_a.position, 5.0, colour)
	draw_circle(point_b.position, 5.0, colour)
