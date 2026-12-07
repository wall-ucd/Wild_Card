class_name OneShotEffect
extends AnimatedSprite2D

signal reached_frame(frame_index: int)

## Remove the effect once its animation has finished.
@export var free_when_done := true


func _ready() -> void:
	frame_changed.connect(func(): reached_frame.emit(frame))
	animation_finished.connect(_on_finished)
	play(animation)


func _on_finished() -> void:
	if free_when_done:
		queue_free()
	else:
		visible = false


func wait_for_frame(frame_index: int) -> void:
	while is_instance_valid(self) and is_playing() and frame < frame_index:
		await reached_frame
