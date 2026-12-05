extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/traps_test.gd --quit-after 12000
var world
var player
var level
var spawn: Vector2

var SPIKE: PackedScene
var SPEAR: PackedScene
var SHOOTER: PackedScene
var SHURIKEN: PackedScene
var RUNNER: PackedScene
var MOVER: PackedScene

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	SPIKE = load("res://scenes/traps/spike_trap.tscn")
	SPEAR = load("res://scenes/traps/spear_trap.tscn")
	SHOOTER = load("res://scenes/traps/arrow_shooter_trap.tscn")
	SHURIKEN = load("res://scenes/traps/shuriken_trap.tscn")
	RUNNER = load("res://scenes/traps/spike_runner_trap.tscn")
	MOVER = load("res://scenes/traps/moving_shuriken_trap.tscn")
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	player = world.get_node("Player")
	world.load_level("res://scenes/levels/test_level.tscn")
	level = world.current_level
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene, 600))
	await _settle()
	spawn = player.global_position
	var feet: Vector2 = player.global_position + Vector2(0, 34)
	var away := feet + Vector2(0, -2000)

	var spike = _add(SPIKE, feet, {"down_time": 0.5, "up_time": 0.5})
	await _frames(10)
	assert(not player.dying and spike.get_node("HitboxUp").disabled)
	assert(await _until(func(): return spike.is_up(), 60))
	assert(await _until(func(): return player.dying, 10))
	spike.queue_free()
	await _respawn()

	spike = _add(SPIKE, away, {"down_time": 0.3, "up_time": 0.2})
	var ups := 0
	var was_up := false
	for i in 120:
		await physics_frame
		if spike.is_up() and not was_up:
			ups += 1
		was_up = spike.is_up()
	assert(ups >= 2)
	spike.queue_free()

	var spear = _add(SPEAR, away, {"down_time": 0.3, "up_time": 0.3})
	await _frames(3)
	assert(not spear.get_node("HitboxDown").disabled and spear.get_node("HitboxUp").disabled)
	assert(await _until(func(): return spear.is_up(), 60))
	await _frames(2)
	assert(spear.get_node("HitboxDown").disabled and not spear.get_node("HitboxUp").disabled)
	assert(await _until(func(): return not spear.is_up(), 120))
	assert(await _until(func(): return spear.is_up(), 60))
	spear.queue_free()
	spear = _add(SPEAR, feet, {"down_time": 5.0})
	assert(await _until(func(): return player.dying, 10))
	spear.queue_free()
	await _respawn()
	player.global_position = away + Vector2(0, -110)
	player.gravity = 0
	player.velocity = Vector2.ZERO
	spear = _add(SPEAR, away, {"down_time": 0.2})
	await _frames(5)
	assert(not player.dying)
	assert(await _until(func(): return player.dying, 60))
	player.gravity = player.DEFAULT_GRAVITY
	spear.queue_free()
	await _respawn()

	var shuriken = _add(SHURIKEN, player.global_position)
	assert(await _until(func(): return player.dying, 10))
	shuriken.queue_free()
	await _respawn()

	var shooter = _add(SHOOTER, player.global_position + Vector2(0, -260), {"fire_interval": 0.4})
	assert(await _until(func(): return _arrows().size() > 0, 60))
	var arrow = _arrows()[0]
	var y_start: float = arrow.global_position.y
	await _frames(3)
	assert(arrow.global_position.y > y_start)
	assert(await _until(func(): return player.dying, 60))
	await _frames(2)
	assert(not is_instance_valid(arrow))
	shooter.queue_free()
	await _respawn()

	shooter = _add(SHOOTER, feet + Vector2(150, -200), {"fire_interval": 0.3})
	assert(await _until(func(): return _arrows().size() > 0, 60))
	arrow = _arrows()[0]
	var gone: WeakRef = weakref(arrow)
	assert(await _until(func(): return gone.get_ref() == null, 90))
	assert(not player.dying)
	shooter.queue_free()
	for a in _arrows():
		a.queue_free()
	await _frames(2)

	shooter = _add(SHOOTER, away, {"fire_interval": 0.3, "max_distance": 200.0, "rotation": -PI / 2})
	assert(await _until(func(): return _arrows().size() > 0, 60))
	arrow = _arrows()[0]
	var x_start: float = arrow.global_position.x
	await _frames(3)
	assert(arrow.global_position.x > x_start + 5)
	gone = weakref(arrow)
	assert(await _until(func(): return gone.get_ref() == null, 60))
	shooter.queue_free()
	for a in _arrows():
		a.queue_free()
	await _frames(2)

	var runner = _runner(away, Vector2(-80, 0), Vector2(80, 0), {"speed": 400.0, "pause_time": 0.1})
	var cart = runner.get_node("Cart")
	assert(cart.global_position.distance_to(away + Vector2(-80, 0)) < 1)
	assert(await _until(func(): return cart.global_position.x >= away.x + 79, 90))
	assert(not cart.get_node("Sprite").flip_h)
	assert(await _until(func(): return runner.state == runner.State.MOVING and cart.global_position.x < away.x + 60, 120))
	assert(cart.get_node("Sprite").flip_h)
	assert(cart.get_node("Hitbox").position.x < 0)
	assert(await _until(func(): return cart.global_position.x <= away.x - 79, 90))
	assert(await _until(func(): return runner.state == runner.State.MOVING and cart.global_position.x > away.x - 60, 120))
	assert(not cart.get_node("Sprite").flip_h)
	assert(runner.global_position == away)
	runner.queue_free()
	runner = _runner(feet + Vector2(-150, 0), Vector2(0, 0), Vector2(300, 0), {"speed": 300.0})
	assert(await _until(func(): return player.dying, 90))
	runner.queue_free()
	await _respawn()

	var mover = _mover(away, Vector2(0, 0), Vector2(0, -150), {"speed": 400.0, "pause_time": 0.1})
	var saw = mover.get_node("Saw")
	var spin = saw.get_node("Sprite")
	assert(saw.global_position.distance_to(away) < 1)
	assert(await _until(func(): return saw.global_position.y <= away.y - 149, 90))
	assert(await _until(func(): return mover.state == mover.State.MOVING and saw.global_position.y > away.y - 140, 60))
	assert(not spin.flip_h and not spin.flip_v and spin.scale.x > 0)
	assert(await _until(func(): return saw.global_position.y >= away.y - 1, 90))
	assert(not spin.flip_h and spin.scale.x > 0)
	assert(mover.global_position == away)
	assert(abs(saw.global_position.x - away.x) < 0.01)
	mover.get_node("PointB").position = Vector2(80, -40)
	mover.queue_redraw()
	await _frames(2)
	mover.queue_free()
	mover = _mover(feet + Vector2(-200, -30), Vector2(0, 0), Vector2(400, 0), {"speed": 300.0})
	assert(await _until(func(): return player.dying, 90))
	mover.queue_free()
	await _respawn()

	world.queue_free()
	await _frames(6)
	print("PASS: spike (no hitbox while down, loops), spear (small hitbox down, tall hitbox up, loops), shuriken, arrow shooter (arrow flies, kills, stops at floors, rotates, max distance), spike runner (back and forth between its two markers, flips, moving hitbox), moving shuriken (between its markers, never flips, kills)")
	quit()


func _add(scene: PackedScene, pos: Vector2, props := {}) -> Node2D:
	var n := scene.instantiate() as Node2D
	for k in props:
		n.set(k, props[k])
	level.add_child(n)
	n.global_position = pos
	return n

func _runner(pos: Vector2, a: Vector2, b: Vector2, props := {}) -> Node2D:
	var n := RUNNER.instantiate() as Node2D
	for k in props:
		n.set(k, props[k])
	n.get_node("PointA").position = a
	n.get_node("PointB").position = b
	n.position = level.to_local(pos)
	level.add_child(n)
	return n

func _mover(pos: Vector2, a: Vector2, b: Vector2, props := {}) -> Node2D:
	var n := MOVER.instantiate() as Node2D
	for k in props:
		n.set(k, props[k])
	n.get_node("PointA").position = a
	n.get_node("PointB").position = b
	n.position = level.to_local(pos)
	level.add_child(n)
	return n

func _arrows() -> Array:
	return level.find_children("*", "Area2D", true, false).filter(func(n): return n.get_script() == load("res://scripts/level/traps/arrow_projectile.gd") and not n._done)

func _respawn() -> void:
	assert(await _until(func(): return not player.dying, 200))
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
