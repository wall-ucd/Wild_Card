class_name ArrowProjectile
extends Area2D

var direction := Vector2.DOWN
var speed := 450.0
var max_distance := 3000.0
var _travelled := 0.0
var _done := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$OnScreen.screen_exited.connect(_remove)


func _physics_process(delta: float) -> void:
	if _done:
		return
	var step := direction * speed * delta
	global_position += step
	_travelled += step.length()
	if _travelled >= max_distance:
		_remove()


func _on_body_entered(body: Node2D) -> void:
	if _done:
		return
	TrapArea.hurt(body)
	_remove()


func _remove() -> void:
	if _done:
		return
	_done = true
	queue_free()
