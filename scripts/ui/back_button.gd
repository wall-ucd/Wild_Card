extends TextureButton

func _process(delta : float):
	if is_pressed() && is_hovered():
		$Label.position.y = 8
	else:
		$Label.position.y = 0
