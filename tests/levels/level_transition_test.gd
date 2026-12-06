extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/level_transition_test.gd --quit-after 600
func _initialize() -> void:
	call_deferred("_test_transitions")

func _test_transitions() -> void:
	root.get_node("GlobalVariables").level = load("res://scripts/level/world.gd").levels.find("res://scenes/levels/tutorial_level.tscn")
	var world = load("res://world.tscn").instantiate()
	root.add_child(world)
	await _frames(3)
	var player = world.get_node("Player")
	assert(world.current_level.name == "TutorialLevel")
	assert(world.get_node("LevelContainer").get_child_count() == 1)
	# spawn sequence: player is hidden in a cutscene, then appears at the spawn point with control back
	assert(player.in_cutscene and not player.visible)
	assert(await _until(func(): return not player.in_cutscene, 400))
	assert(player.visible and player.scale.is_equal_approx(Vector2.ONE))
	assert(player.global_position.distance_to(world.current_level.get_node("SpawnPoint").global_position) < 4)
	var coin = world.current_level.get_node("ExitPortal")
	assert(coin.find_children("*", "CollisionShape2D", true, false).size() == 1)
	player.global_position = coin.get_node("PlayerAnchor").global_position
	player.velocity = Vector2.ZERO
	# exit sequence: pulled to the centre, vanishes, portal closes, next level loads
	assert(await _until(func(): return player.in_cutscene, 20))
	assert(await _until(func(): return not player.visible, 120))
	assert(await _until(func(): return world.current_level.name == "Level1", 300))
	assert(world.get_node("LevelContainer").get_child_count() == 1)
	assert(player._last_teleported_position == world.current_level.get_node("SpawnPoint").global_position)
	assert(world.get_node("Camera2D").global_position == world.current_level.get_node("SpawnPoint/CameraPosition").global_position)
	# Force an absent destination so the fallback remains testable after Level2 exists.
	assert(await _until(func(): return not player.in_cutscene, 400))
	coin = world.current_level.get_node("ExitPortal")
	coin.next_level = "res://tests/levels/missing_destination.tscn"
	assert(not ResourceLoader.exists(coin.next_level))
	player.global_position = coin.get_node("PlayerAnchor").global_position
	player.velocity = Vector2.ZERO
	assert(await _until(func(): return world.current_level.name == "TestLevel", 400))
	assert(world.get_node("LevelContainer").get_child_count() == 1)
	assert(world.current_level.find_children("*", "CanvasLayer", true, false).size() == 1)
	assert(await _until(func(): return not player.in_cutscene, 400))
	await _frames(40)
	assert(player.is_on_floor())
	var checkpoint: Vector2 = player._last_teleported_position
	player.take_damage()
	# death animation plays first, then back to the checkpoint
	assert(await _until(func(): return player.dying, 5))
	assert(await _until(func(): return player.sprite.frame >= 88, 10))
	assert(await _until(func(): return not player.dying, 120))
	await _frames(2)
	assert(player.global_position.distance_to(checkpoint) < 5)
	if world.has_node("BackgroundMusic"):
		world.get_node("BackgroundMusic").stop()
	player.get_node("TakeDamageSound").stop()
	await _frames(3)
	world.queue_free()
	await _frames(6)
	print("PASS: portal spawn + exit sequences, transitions, missing-level fallback, one active level/background, camera and checkpoint, respawn")
	quit()

# Wait up to max_frames physics frames for cond() to become true.
func _until(cond: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		if cond.call():
			return true
		await physics_frame
	return cond.call()

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame
