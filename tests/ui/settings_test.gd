extends SceneTree

# Run: godot --headless --path . --script res://tests/ui/settings_test.gd --quit-after 20000

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var g = root.get_node("GlobalVariables")
	var overlay = root.get_node("SettingsOverlay")
	# defaults
	assert(not g.cheats and g.hotkeyMode and not g.muted)
	var levels: Array = load("res://scripts/level/world.gd").levels

	# in a level the menu pauses the game and the timer
	g.level = levels.find("res://scenes/levels/tutorial_level.tscn")
	change_scene_to_file("res://world.tscn")
	for i in 60:
		await process_frame
	var world = current_scene
	var ui = world.get_node("Camera2D/UI")
	assert(overlay.gear.visible and not overlay.is_open())
	overlay.gear.pressed.emit()
	await process_frame
	assert(overlay.is_open() and paused and not overlay.gear.visible)
	var time_before: float = ui.elapsed
	for i in 30:
		await process_frame
	assert(is_equal_approx(ui.elapsed, time_before))

	# toggles
	overlay.cheats_toggle.button_pressed = true
	assert(g.cheats)
	overlay.hotkeys_toggle.button_pressed = true
	assert(g.hotkeyMode)
	overlay.mute_toggle.button_pressed = true
	assert(g.muted and AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")))
	overlay.cheats_toggle.button_pressed = false
	overlay.hotkeys_toggle.button_pressed = false
	overlay.mute_toggle.button_pressed = false
	assert(not g.cheats and not g.hotkeyMode and not g.muted)
	overlay.hotkeys_toggle.button_pressed = true  # put it back to the default
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")))

	# controls panel
	overlay.controls_button.pressed.emit()
	assert(overlay.controls_panel.visible)
	assert(overlay.controls_list.get_child_count() == 1 + 2 * overlay.CONTROLS.size())
	overlay.controls_button.pressed.emit()
	assert(not overlay.controls_panel.visible)

	overlay.get_node("Menu/Panels/SettingsPanel/Close").pressed.emit()
	await process_frame
	assert(not overlay.is_open() and not paused and overlay.gear.visible)
	for i in 5:
		await process_frame
	assert(ui.elapsed > time_before)

	# escape shouldn't skip while the menu is open
	world.load_level(levels[levels.find("res://scenes/levels/intro_level.tscn")])
	var start := Time.get_ticks_msec()
	while not world.current_level.get_children().any(func(n): return n is DialogueBox):
		await process_frame
		assert(Time.get_ticks_msec() - start < 30000)
	var intro = world.current_level
	overlay.open()
	await process_frame
	_escape()
	for i in 10:
		await process_frame
	assert(world.current_level == intro)
	overlay.close()
	await process_frame
	assert(intro._skip_label.visible)
	_escape()
	for i in 10:
		await process_frame
	assert(world.current_level.scene_file_path == "res://scenes/levels/tutorial_level.tscn")

	# title screen has the gear too
	change_scene_to_file("res://menu.tscn")
	for i in 10:
		await process_frame
	assert(overlay.gear.visible)
	overlay.open()
	await process_frame
	assert(overlay.is_open() and not paused)
	overlay.close()
	print("PASS: settings gear on every screen; menu pauses levels (timer stops), cheats/hotkeys/mute toggles work, controls panel opens/closes; Escape still skips the intro once the menu is closed")
	quit()

func _escape() -> void:
	var ev := InputEventAction.new()
	ev.action = "skip_tutorial"
	ev.pressed = true
	Input.parse_input_event(ev)
