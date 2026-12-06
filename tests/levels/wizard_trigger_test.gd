extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/wizard_trigger_test.gd --quit-after 20000

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var levels: Array = load("res://scripts/level/world.gd").levels
	root.get_node("GlobalVariables").level = levels.find("res://scenes/levels/intro_level.tscn")
	change_scene_to_file("res://world.tscn")
	for i in 5:
		await process_frame
	var level = current_scene.current_level
	var player = current_scene.get_node("Player")
	var wizard = level.get_node("Wizard")

	# get through the intro first
	var start := Time.get_ticks_msec()
	while not level.is_done():
		await process_frame
		assert(Time.get_ticks_msec() - start < 60000)
		_enter_if_waiting(level)
	for i in 10:
		await physics_frame
	assert(not player.in_cutscene and wizard.visible)

	# put a trigger on the player
	var trigger = load("res://scenes/wizard_trigger.tscn").instantiate()
	var Trigger = load("res://scripts/level/wizard_trigger.gd")
	trigger.dialogue_lines = ["Test line for the trigger."]
	level.add_child(trigger)
	trigger.global_position = player.global_position
	var spot: Vector2 = trigger.get_node("WizardSpot").global_position

	var saw_locked := false
	var saw_wizard_at_spot := false
	var saw_dialogue := false
	start = Time.get_ticks_msec()
	while not saw_dialogue or Trigger._running:
		await process_frame
		assert(Time.get_ticks_msec() - start < 30000)
		if Trigger._running:
			saw_locked = saw_locked or player.in_cutscene
			if wizard.visible and wizard.global_position.distance_to(spot) < 1.0:
				saw_wizard_at_spot = true
		if _enter_if_waiting(trigger):
			saw_dialogue = true
			assert(player.in_cutscene and wizard.facing == "left")
	assert(saw_locked and saw_wizard_at_spot and saw_dialogue)
	assert(not wizard.visible)
	assert(not player.in_cutscene)

	# standing in it again does nothing
	for i in 120:
		await physics_frame
	assert(not player.in_cutscene and not Trigger._running)
	print("PASS: wizard trigger locks the player, teleports the level's wizard to WizardSpot, plays the dialogue, teleports him away, frees the player, and only goes off once")
	Trigger = null
	trigger = null
	quit()

func _enter_if_waiting(parent: Node) -> bool:
	for c in parent.get_children():
		if c is DialogueBox and c.is_waiting():
			var ev := InputEventAction.new()
			ev.action = "dialogue_next"
			ev.pressed = true
			Input.parse_input_event(ev)
			return true
	return false
