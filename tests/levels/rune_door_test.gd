extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/rune_door_test.gd --quit-after 12000
var world
var player
var level
var spawn: Vector2

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	player = world.get_node("Player")
	world.load_level("res://scenes/levels/test_level.tscn")
	level = world.current_level
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene, 600))
	await _settle()
	spawn = player.global_position
	var feet := spawn + Vector2(0, 34)

	var key_scene: PackedScene = load("res://scenes/rune_key.tscn")
	var keys := []
	for i in 3:
		var k = key_scene.instantiate()
		k.glyph = i
		level.add_child(k)
		k.global_position = spawn + Vector2(0, -400 - 120 * i)
		keys.append(k)
	var door = load("res://scenes/rune_door.tscn").instantiate()
	door.next_level = "res://scenes/levels/level1.tscn"
	level.add_child(door)
	door.level_requested.connect(world._on_level_requested)
	door.global_position = feet + Vector2(0, -900)
	await _frames(3)

	assert(door.required() == 3)
	assert(door.get_node("Slots").get_child_count() == 4)
	var heights := {}
	for i in 100:
		await process_frame
		heights[keys[0].get_node("Sprite").position.y] = true
		assert(keys[0].get_node("Sprite").frame / 8 == 0)
	assert(heights.size() > 3)

	await _touch(keys[0])
	assert(keys[0].state == keys[0].State.FOLLOWING)
	var trail = level.get_tree().get_first_node_in_group("rune_key_trail")
	assert(trail and trail.keys.size() == 1)
	await _touch(keys[1])
	assert(trail.keys.size() == 2)
	await _settle()
	Input.action_press("move_right")
	await _frames(50)
	Input.action_release("move_right")
	await _frames(40)
	var p: Vector2 = player.global_position
	var d0: float = keys[0].global_position.distance_to(p)
	var d1: float = keys[1].global_position.distance_to(p)
	assert(keys[0].global_position.x < p.x and keys[1].global_position.x < keys[0].global_position.x)
	assert(d0 >= trail.MIN_PLAYER_DIST - 2 and d0 < 120)
	assert(keys[0].global_position.distance_to(keys[1].global_position) >= trail.MIN_KEY_DIST - 2)
	Input.action_press("move_left")
	for i in 40:
		await physics_frame
		for k in [keys[0], keys[1]]:
			assert(k.global_position.distance_to(player.global_position) > 30)
	Input.action_release("move_left")

	player.take_damage()
	assert(await _until(func(): return not player.dying and player._dead == false and trail.keys.is_empty(), 200))
	await _respawn()
	await _frames(50)
	assert(keys[0].state == keys[0].State.HOME and keys[0].global_position.distance_to(keys[0].home) < 2)

	await _touch(keys[0])
	await _touch(keys[1])
	await _move_to(door.global_position + Vector2(0, -40))
	assert(await _until(func(): return door.deposited == 2, 90))
	assert(not keys[0].visible and keys[0].state == keys[0].State.DEPOSITED)
	var lit := [door.get_node("Slots").get_child(1).frame, door.get_node("Slots").get_child(2).frame]
	lit.sort()
	assert(lit == [0 * 8, 1 * 8])
	assert(not player.in_cutscene and not door._unlocking)
	player.take_damage()
	await _respawn()
	assert(door.deposited == 0)
	assert(door.get_node("Slots").get_child(1).modulate == door.SLOT_EMPTY)
	assert(await _until(func(): return keys[0].global_position.distance_to(keys[0].home) < 2 and keys[0].visible, 90))
	assert(keys[0].state == keys[0].State.HOME and keys[1].state == keys[1].State.HOME)
	await _frames(5)

	await _touch(keys[0])
	await _move_to(door.global_position + Vector2(0, -40))
	assert(await _until(func(): return keys[0].state == keys[0].State.DEPOSITING, 30))
	player.take_damage()
	await _respawn()
	await _frames(60)
	assert(door.deposited == 0 and keys[0].state == keys[0].State.HOME and keys[0].visible)

	await _touch(keys[0])
	await _touch(keys[1])
	await _touch(keys[2])
	await _move_to(door.global_position + Vector2(0, -40))
	assert(await _until(func(): return door._unlocking, 90))
	assert(await _until(func(): return player.in_cutscene, 30))
	var found := []
	assert(await _until(func():
		for n in level.get_children():
			if n.has_method("play_unlock_sequence") and n.global_position.distance_to(door.global_position) < 1:
				found.append(n)
		return not found.is_empty(), 120))
	var portal = found[0]
	assert(portal.sprite.animation == &"open" and not door.get_node("Circle").visible)
	assert(await _until(func(): return not player.visible, 300))
	assert(await _until(func(): return world.current_level.name == "Level1", 300))

	var door2 = load("res://scenes/rune_door.tscn").instantiate()
	door2.keys_required = 1
	world.current_level.add_child(door2)
	await _frames(2)
	assert(door2.required() == 1 and door2.get_node("Slots").get_child_count() == 2)

	world.queue_free()
	await _frames(6)
	print("PASS: rune keys glow + bob, follow in a line without overlapping, go home on death; door counts keys, takes them, gives them all back on death (even mid-flight), opens into the exit portal and changes level; keys_required override")
	quit()


func _touch(key) -> void:
	player.global_position = key.global_position
	player.velocity = Vector2.ZERO
	await _frames(3)
	player.teleport_to_spawn(spawn)
	await _frames(3)

func _move_to(pos: Vector2) -> void:
	player.global_position = pos
	player.velocity = Vector2.ZERO
	player.gravity = 0
	await _frames(12)
	player.gravity = player.DEFAULT_GRAVITY

func _respawn() -> void:
	assert(await _until(func(): return not player.dying and not player._dead, 200))
	player.teleport_to_spawn(spawn)
	await _settle()

func _settle() -> void:
	await _until(func(): return player.is_on_floor() and not player.dying, 400)
	await _frames(5)

func _until(cond: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		if cond.call():
			return true
		await physics_frame
	return cond.call()

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame
