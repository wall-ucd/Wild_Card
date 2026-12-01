class_name TransformationSmoke
extends AnimatedSprite2D

signal covered
signal finished

@export var deleteWhenDone := false # true = delete the smoke when it's done instead of hiding it


func _ready() -> void:
	visibility_changed.connect(onVisibilityChanged)
	frame_changed.connect(onFrameChanged)
	animation_finished.connect(onAnimationFinished)
	if visible:
		playSmoke()


func onVisibilityChanged() -> void:
	if visible:
		playSmoke()


func playSmoke() -> void:
	play("burst")
	for outline in get_children():
		outline.play("burst")
	covered.emit()


# keep the outlines on the same frame as the smoke
func onFrameChanged() -> void:
	for outline in get_children():
		outline.frame = frame


func onAnimationFinished() -> void:
	if deleteWhenDone:
		queue_free()
	else:
		hide()
	finished.emit()
