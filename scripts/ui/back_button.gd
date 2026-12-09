extends TextureButton

const PRESSED_LABEL_OFFSET_Y := 8.0


func _ready() -> void:
	button_down.connect(_update_label_offset)
	button_up.connect(_update_label_offset)
	mouse_entered.connect(_update_label_offset)
	mouse_exited.connect(_update_label_offset)
	_update_label_offset()


func _update_label_offset() -> void:
	if is_pressed() and is_hovered():
		$Label.position.y = PRESSED_LABEL_OFFSET_Y
	else:
		$Label.position.y = 0.0
