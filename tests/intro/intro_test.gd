extends SceneTree

# Run: godot --headless --path . --script res://tests/intro/intro_test.gd --quit-after 12000

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var levels: Array = load("res://scripts/level/world.gd").levels
	var index := levels.find("res://scenes/levels/intro_level.tscn")
	assert(index == 0)
	root.get_node("GlobalVariables").level = index
	change_scene_to_file("res://world.tscn")
	for i in 5:
		await process_frame
	var world = current_scene
	var intro = world.current_level
	assert(intro.name == "IntroLevel")
	var wizard = intro.get_node("Wizard")
	var player = world.get_node("Player")
	var effects = intro.get_node("Effects")
	assert(not wizard.visible and not player.visible and player.in_cutscene)
	var door = intro.get_node("RuneDoor")
	assert(door.next_level == "res://scenes/levels/tutorial_level.tscn")
	assert(levels[1] == "res://scenes/levels/tutorial_level.tscn")
	assert(not intro.find_children("*", "Area2D", true, false).any(func(n): return n.has_method("play_unlock_sequence")))
	# keys, cards and door start hidden
	assert(intro._keys.size() == 2 and intro._cards.size() == 8)
	assert(not door.visible)
	for node in intro._keys + intro._cards:
		assert(not node.visible and not node.monitoring)
	var homes := {}
	for node in intro._keys:
		homes[node] = node.home
	for node in intro._cards:
		homes[node] = intro._card_homes[node]
	var camera = world.get_node("Camera2D")
	var camera_start: Vector2 = camera.global_position
	var landing_x: float = intro.get_node("PlayerLanding").global_position.x
	assert(not intro.find_children("*", "Area2D", true, false).any(func(n): return n.has_method("play_spawn_sequence") and not n.is_exit))
	var wizard_ground_y: float = wizard.global_position.y
	var wizard_min_y := wizard_ground_y
	var wizard_start: float = wizard.global_position.x
	var portal_x: float = intro.get_node("PortalSpot").global_position.x
	var max_player_dx := 0.0

	var saw_glyphs := false
	var saw_circle := false
	var saw_portal := false
	var start := Time.get_ticks_msec()
	var saw_dialogue := false
	var dialogues := {}
	var saw_skip_text := false
	var saw_card_ring := false
	while not intro.is_done():
		await process_frame
		assert(Time.get_ticks_msec() - start < 60000)
		for c in intro.get_children():
			if c is DialogueBox:
				saw_dialogue = true
				dialogues[c] = true
				assert(player.in_cutscene and not world.get_node("Camera2D/UI").visible)
				if c.is_waiting():
					_press_enter()
		saw_skip_text = saw_skip_text or intro._skip_label.visible
		saw_card_ring = saw_card_ring or intro._cards_spinning
		if player.visible and dialogues.is_empty():
			max_player_dx = maxf(max_player_dx, absf(player.global_position.x - portal_x))
		if wizard.visible:
			wizard_min_y = minf(wizard_min_y, wizard.global_position.y)
		if intro._glyphs.size() == intro.glyph_count:
			saw_glyphs = true
		for c in effects.get_children():
			if c.scene_file_path.ends_with("verdant_rune_circle.tscn"):
				saw_circle = true
			if c.scene_file_path.ends_with("verdant_portal_effect.tscn"):
				saw_portal = true
				assert(not saw_circle or not effects.get_children().any(func(n): return n.scene_file_path.ends_with("verdant_rune_circle.tscn")))
	assert(saw_glyphs and saw_circle and saw_portal)
	assert(saw_dialogue and dialogues.size() == 3)
	assert(saw_skip_text and saw_card_ring)
	assert(not intro.get_children().any(func(n): return n is DialogueBox))

	assert(wizard.visible and is_equal_approx(wizard.modulate.a, 1.0))
	assert(wizard.facing == "left")
	assert(is_equal_approx(wizard_min_y, wizard_ground_y))
	assert(is_equal_approx(wizard.global_position.x, wizard_start + intro.wizard_step))
	assert(max_player_dx < 0.5)

	assert(player.visible and player.scale == Vector2.ONE and is_equal_approx(player.modulate.a, 1.0))
	assert(is_equal_approx(player.global_position.x, landing_x - intro.player_step))
	await process_frame
	assert(not player.in_cutscene and not intro._skip_label.visible)
	assert(world.get_node("Camera2D/UI").visible)
	assert(camera.global_position.distance_to(camera_start) < 0.5)
	# door is under the portal and everything is in its spot
	assert(door.visible and is_equal_approx(door.global_position.x, portal_x) and door.scale == Vector2.ONE)
	assert(door.process_mode == Node.PROCESS_MODE_INHERIT)
	for node in homes:
		assert(node.visible and node.global_position.distance_to(homes[node]) < 0.5)
	for node in homes:
		assert(node.scale.is_equal_approx(intro._home_scales[node]))
	for card in intro._cards:
		assert(card.scale.is_equal_approx(Vector2(0.47, 0.47)))
	assert(effects.get_child_count() == 0)
	for i in 30:
		await physics_frame
	assert(player.is_on_floor())
	for node in homes:
		assert(node.monitoring)

	# put both keys in the door, wizard says goodbye, then next level
	for i in intro._keys.size():
		intro._keys[i].deposit(door, door.circle.global_position, i * 0.15)
	var saw_farewell := false
	start = Time.get_ticks_msec()
	while world.current_level == intro:
		await process_frame
		assert(Time.get_ticks_msec() - start < 60000)
		if not is_instance_valid(intro):
			break
		for c in intro.get_children():
			if c is DialogueBox:
				saw_farewell = true
				assert(player.in_cutscene and player.visible)
				assert(absf(absf(wizard.global_position.x - door.global_position.x) - intro.farewell_wizard_gap) < 0.5)
				if c.is_waiting():
					_press_enter()
	assert(saw_farewell)
	for i in 5:
		await process_frame
	assert(world.current_level.scene_file_path == "res://scenes/levels/tutorial_level.tscn")

	print("PASS: dialogue after the landing; player steps left; rune door appears under the portal spot; keys and cards hidden until they fly out to their spots; second dialogue; control given back with the UI and camera restored")
	print("PASS: opening the portal with the rune keys plays the wizard's goodbye next to it, then the player goes on to the tutorial")
	print("PASS: intro level (level 1, loaded by world.tscn, no spawn portal, exits to the tutorial): wizard appears at ground height; wizard teleports in, glyph ring, rune circle replaced by the portal, wizard moves right, player appears and drops straight down, effects cleaned up, control given back")
	quit()


func _press_enter() -> void:
	var ev := InputEventAction.new()
	ev.action = "dialogue_next"
	ev.pressed = true
	Input.parse_input_event(ev)
