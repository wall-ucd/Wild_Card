class_name SlowClock
extends Node2D


const POP_TIME := 0.15

@onready var face: Sprite2D = $Face

var _tween: Tween
var _closing := false


func setProgress(progress: float) -> void:
	if not visible or _closing:
		_pop_in()
	face.frame = clampi(int(progress * face.hframes), 0, face.hframes - 1)


func finish() -> void:
	if not visible or _closing:
		return
	_closing = true
	face.frame = 0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2(0.2, 0.2), POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_closed)


func hideNow() -> void:
	if _tween:
		_tween.kill()
	_closed()


func _closed() -> void:
	_closing = false
	hide()


func _pop_in() -> void:
	_closing = false
	show()
	scale = Vector2(0.2, 0.2)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE, POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
