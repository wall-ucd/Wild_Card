extends SceneTree

# Run: godot --headless --path . --script res://tests/intro/intro_skip_test.gd --quit-after 12000

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var levels: Array = load("res://scripts/level/world.gd").levels
	root.get_node("GlobalVariables").level = levels.find("res://scenes/levels/intro_level.tscn")
	change_scene_to_file("res://world.tscn")
	for i in 5:
		await process_frame
	var world = current_scene
	var intro = world.current_level
	# wait for the dialogue then press escape
	var start := Time.get_ticks_msec()
	while not intro.get_children().any(func(n): return n is DialogueBox):
		await process_frame
		assert(Time.get_ticks_msec() - start < 30000)
	assert(intro._skip_label.visible)
	assert(intro._skip_label.text == "Press Escape to Skip Tutorial")
	assert(not world.get_node("Camera2D/UI").visible)
	var ev := InputEventAction.new()
	ev.action = "skip_tutorial"
	ev.pressed = true
	Input.parse_input_event(ev)
	for i in 10:
		await process_frame
	assert(world.current_level.scene_file_path == "res://scenes/levels/tutorial_level.tscn")
	assert(world.get_node("Camera2D/UI").visible)
	# tutorial gives control back like normal
	var player = world.get_node("Player")
	start = Time.get_ticks_msec()
	while player.in_cutscene:
		await process_frame
		assert(Time.get_ticks_msec() - start < 10000)
	assert(player.visible and player.scale == Vector2.ONE)
	print("PASS: Escape during the intro's cutscene/dialogue skips to the tutorial; the skip text shows; UI comes back")
	quit()
