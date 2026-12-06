extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/duration_boost_test.gd --quit-after 12000
var world
var player
var tr
var level
var spawn: Vector2
var boost_scene: PackedScene

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	boost_scene = load("res://scenes/duration_boost.tscn")
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	player = world.get_node("Player")
	tr = player.transformation
	world.load_level("res://scenes/levels/test_level.tscn")
	level = world.current_level
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene, 600))
	await _settle()
	spawn = player.global_position

	var boost = _add_boost(1.5, 5.0)
	await _grab(boost)
	assert(boost.used and player.has_duration_boost())
	var clock = player.get_node("BoostClock")
	var snail_clock = player.get_node("SlowClock")
	assert(clock.visible and clock.position == snail_clock.position)
	var f0: int = clock.get_node("Face").frame
	await _frames(90)
	assert(clock.get_node("Face").frame > f0)

	player.use_ability(Globals.animal_type.CAT)
	assert(not player.has_duration_boost())
	assert(is_equal_approx(player.speedCount, player.SPEED_DURATION * 1.5))
	assert(player.speedCount / player.speedTotal <= 1.0)
	var t0 := Time.get_ticks_msec()
	assert(await _until(func(): return not clock.visible, 30))
	assert(await _until(func(): return not player.speedBoost, 60 * 5))
	var secs := (Time.get_ticks_msec() - t0) / 1000.0
	assert(abs(secs - 3.0) < 0.3)
	await _settle()
	player.use_ability(Globals.animal_type.CAT)
	assert(is_equal_approx(player.speedCount, player.SPEED_DURATION))
	await _until(func(): return not player.speedBoost and tr.state == tr.State.IDLE, 300)
	await _settle()

	# Exercise a boosted Mouse form past the normal six-second cap.
	var mouse_multiplier: float = 8.0 / player.SHRINK_DURATION
	boost = _add_boost(mouse_multiplier, 5.0)
	await _grab(boost)
	player.use_ability(Globals.animal_type.FROG)
	assert(player.has_duration_boost())
	await _settle()
	player.use_ability(Globals.animal_type.MOUSE)
	assert(not player.has_duration_boost())
	assert(is_equal_approx(player.shrunkTotal, player.SHRINK_DURATION * mouse_multiplier))
	await _frames(int(6.5 * 60))
	assert(player.shrunk and player.form != null and player.form.name == "Mouse")
	assert(await _until(func(): return not player.shrunk and tr.state == tr.State.IDLE, 120))
	assert(player.shrunkTotal == player.SHRINK_DURATION)
	await _settle()

	boost = _add_boost(2.0, 5.0)
	await _grab(boost)
	player.use_ability(Globals.animal_type.SPIDER)
	await _frames(int(4.5 * 60))
	assert(tr.is_spider())
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	await _settle()

	boost = _add_boost(2.0, 5.0)
	await _grab(boost)
	player.use_ability(Globals.animal_type.SNAIL)
	assert(is_equal_approx(player.slowTotal, player.SLOW_DURATION * 2.0))
	assert(player.slowCount / player.slowTotal <= 1.0)
	assert(await _until(func(): return not player.slowTime, 60 * 12))
	await _until(func(): return tr.state == tr.State.IDLE, 300)
	await _settle()

	player.use_ability(Globals.animal_type.SNAIL)
	await _frames(3)
	boost = _add_boost(1.5, 5.0)
	await _grab(boost)
	assert(snail_clock.visible and clock.visible)
	assert(clock.position.y < snail_clock.position.y - 20 and clock.position.x == snail_clock.position.x)
	assert(await _until(func(): return not snail_clock.visible, 60 * 6))
	await _frames(2)
	assert(clock.visible and clock.position == snail_clock.position)
	await _until(func(): return tr.state == tr.State.IDLE, 300)
	await _settle()
	player.use_ability(Globals.animal_type.CAT)
	await _until(func(): return not player.speedBoost and tr.state == tr.State.IDLE, 400)
	await _settle()

	boost = _add_boost(1.5, 0.5)
	await _grab(boost)
	assert(player.has_duration_boost())
	assert(await _until(func(): return not player.has_duration_boost(), 45))
	assert(await _until(func(): return not clock.visible, 30))
	player.use_ability(Globals.animal_type.CAT)
	assert(is_equal_approx(player.speedCount, player.SPEED_DURATION))
	await _until(func(): return not player.speedBoost and tr.state == tr.State.IDLE, 300)
	await _settle()

	boost = _add_boost(1.5, 5.0)
	await _grab(boost)
	assert(player.has_duration_boost() and boost.used)
	player.take_damage()
	assert(await _until(func(): return not player.dying and not player._dead, 200))
	await _frames(5)
	assert(not player.has_duration_boost() and not clock.visible)
	assert(not boost.used and boost.monitoring)

	world.queue_free()
	await _frames(6)
	print("PASS: duration boost: pickup disappears, next cat / mouse / snail / spider lasts longer (past the 6s form limit), other animals don't use it, effect bars stay in range, blue clock ticks and moves above the snail clock, window runs out, death resets it and the pickup")
	quit()


func _add_boost(multiplier: float, window: float) -> Node2D:
	var b := boost_scene.instantiate()
	b.duration_multiplier = multiplier
	b.window = window
	level.add_child(b)
	b.global_position = spawn + Vector2(0, -900)
	return b

func _grab(boost) -> void:
	player.global_position = boost.global_position
	player.velocity = Vector2.ZERO
	await _frames(3)
	player.global_position = spawn
	player.velocity = Vector2.ZERO
	await _frames(3)

func _settle() -> void:
	await _until(func(): return player.is_on_floor() and not player.dying and tr.state == tr.State.IDLE, 400)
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
