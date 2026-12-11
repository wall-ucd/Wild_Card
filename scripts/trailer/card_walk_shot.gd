extends Node2D

@onready var background_container: SubViewportContainer = $GrasslandBackground
@onready var backdrop: ColorRect = $Backdrop

var _resize_queued := false


func _ready() -> void:
	get_viewport().size_changed.connect(_queue_background_resize)
	set_notify_transform(true)
	_queue_background_resize()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and is_node_ready():
		_queue_background_resize()


func _queue_background_resize() -> void:
	if _resize_queued:
		return
	_resize_queued = true
	_resize_background.call_deferred()


func _resize_background() -> void:
	_resize_queued = false
	if not is_inside_tree():
		return
	var screen := get_viewport().get_visible_rect()
	var inverse := get_global_transform().affine_inverse()
	var top_left := (inverse * screen.position).floor()
	var bottom_right := (inverse * screen.end).ceil()
	var required_size := bottom_right - top_left

	backdrop.position = top_left
	backdrop.size = required_size
	background_container.position = top_left
	background_container.size = required_size
