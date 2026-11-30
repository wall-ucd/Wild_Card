extends SceneTree

# Run: godot --headless --path . --script res://tests/player/transformation_test.gd --quit-after 12000
var world
var player
var tr

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	world.get_node("BackgroundMusic").stop()
	player = world.get_node("Player")
	tr = player.transformation
	world.load_level("res://scenes/levels/test_level.tscn")
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene, 600))
	await _settle()

	# ---- frog: needs the ground, held in place, then a high jump, turns back at the top
	var normal_jump := await _jump_height()
	await _settle()
	var y0: float = player.global_position.y
	player.use_ability(Globals.animal_type.FROG)
	assert(tr.state == tr.State.HOLD_IN and player.form.name == "Frog" and not player.sprite.visible)
	await _frames(3)
	assert(abs(player.global_position.y - y0) < 0.5 and player.velocity == Vector2.ZERO) # held in place
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	await _frames(2)
	assert(player.velocity.y < 0)
	assert(not player.can_use_ability(Globals.animal_type.FROG)) # can't high jump in the air
	var peak := y0
	while tr.state == tr.State.ACTIVE:
		peak = min(peak, player.global_position.y)
		await physics_frame
	assert(player.form == null and player.sprite.visible) # back to the owl at the top of the jump
	assert(y0 - peak > normal_jump * 1.5)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 30))
	await _settle()

	# ---- buff animals are frozen while they cast, even in mid-air; the fall speed comes back afterwards
	player.global_position.y -= 300
	await _frames(20)
	var falling: float = player.velocity.y
	assert(falling > 100)
	player.use_ability(Globals.animal_type.MOUSE)
	assert(player.velocity.y == 0)
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	var stuck_at: Vector2 = player.global_position
	await _frames(10)
	assert(player.global_position == stuck_at and player.velocity == Vector2.ZERO) # stuck mid-air while casting
	assert(player.shrunk and player.get_node("WeakenAura").visible)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	assert(abs(player.velocity.y - falling) < 1.0) # falling again at the same speed
	assert(player.shrunk and player.get_node("WeakenAura").visible) # buff outlasts the transformation
	assert(await _until(func(): return not player.shrunk, 60 * 8))
	assert(await _until(func(): return not player.get_node("WeakenAura").visible, 60))
	await _settle()

	# ---- mouse cast on the ground: feet stay on the ground while it shrinks
	var feet_y: float = player.global_position.y + 34
	player.use_ability(Globals.animal_type.MOUSE)
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	await _frames(3)
	assert(abs(player.global_position.y + 34 * player.scale.y - feet_y) < 1.0)
	assert(await _until(func(): return not player.shrunk and tr.state == tr.State.IDLE, 60 * 8))
	await _settle()

	# ---- cat: can't walk while casting
	var x_before: float = player.global_position.x
	Input.action_press("move_right")
	player.use_ability(Globals.animal_type.CAT)
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	await _frames(10)
	assert(player.global_position.x == x_before)
	Input.action_release("move_right")
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	assert(await _until(func(): return not player.speedBoost, 60 * 3))
	await _settle()

	# ---- bat: needs to be in the air, glides, turns back when the glide ends
	assert(not player.can_use_ability(Globals.animal_type.BAT))
	await _press("jump")
	await _frames(10)
	player.use_ability(Globals.animal_type.BAT)
	assert(player.form.name == "Bat")
	assert(await _until(func(): return player.gliding, 30))
	assert(await _until(func(): return tr.state == tr.State.HOLD_OUT, 60 * 3))
	assert(not player.gliding)
	await _settle()

	# ---- bunny: extra jump, works on the ground and in the air
	player.use_ability(Globals.animal_type.BUNNY)
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	await _frames(2)
	assert(player.velocity.y < 0)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	await _settle()

	# ---- hedgehog: dash, turns back after the dash animation
	var x0: float = player.global_position.x
	player.use_ability(Globals.animal_type.HEDGEHOG)
	assert(await _until(func(): return player.dashing, 30))
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	assert(abs(player.global_position.x - x0) > 100)
	await _settle()

	# ---- cat: speed buff with the speed aura, which lasts longer than the transformation
	player.use_ability(Globals.animal_type.CAT)
	assert(await _until(func(): return player.speedBoost, 30))
	await _frames(2)
	assert(player.get_node("SpeedAura").visible)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 120))
	assert(player.speedBoost and player.get_node("SpeedAura").visible)
	assert(await _until(func(): return not player.speedBoost, 60 * 3))
	assert(await _until(func(): return not player.get_node("SpeedAura").visible, 60))

	# ---- using a card mid-transformation goes straight into the new animal
	player.use_ability(Globals.animal_type.CAT)
	assert(await _until(func(): return tr.state == tr.State.ACTIVE, 30))
	player.use_ability(Globals.animal_type.BUNNY)
	assert(player.form.name == "Bunny" and tr.state == tr.State.HOLD_IN)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 180))
	assert(await _until(func(): return not player.speedBoost, 60 * 3))
	await _settle()

	# ---- spider: clings to a wall and wall jumps off it
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(40, 600)
	wall.add_child(shape)
	wall.global_position = player.global_position + Vector2(80, -250)
	world.current_level.add_child(wall)
	player.global_position.y -= 150
	player.use_ability(Globals.animal_type.SPIDER)
	assert(await _until(func(): return tr.is_spider(), 30))
	Input.action_press("move_right")
	assert(await _until(func(): return player.is_on_wall_only(), 60))
	await _frames(15)
	assert(player.velocity.y <= player.SPIDER_WALL_SLIDE + 1) # sliding slowly down the wall
	Input.action_release("move_right")
	await _press("jump")
	assert(player.wallJumping and player.velocity.x < 0 and player.velocity.y < 0)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 60 * 4))
	wall.queue_free()
	await _settle()

	# ---- snail: slow time with the clock, which ends its loop when the slow ends
	player.use_ability(Globals.animal_type.SNAIL)
	assert(await _until(func(): return Engine.time_scale < 1.0, 30))
	await _frames(2)
	var clock = player.get_node("SlowClock")
	assert(clock.visible and clock.get_node("Face").frame <= 1)
	assert(await _until(func(): return tr.state == tr.State.IDLE, 240)) # everything runs at half speed
	assert(await _until(func(): return player.speedCount < 0.1 * player.SPEED_DURATION, 60 * 6)) # half speed
	assert(clock.visible and clock.get_node("Face").frame >= 10) # nearly round the clock
	assert(await _until(func(): return Engine.time_scale == 1.0, 30))
	assert(await _until(func(): return not clock.visible, 60))

	# ---- dying mid-transformation: smoke back into the owl, death animation, then respawn
	player.use_ability(Globals.animal_type.CAT)
	await _frames(15)
	assert(player.form != null)
	var deaths: int = root.get_node("GlobalVariables").playerDieCount
	player.take_damage()
	await _frames(3)
	assert(player.dying and player.form == null and player.sprite.visible and tr.state == tr.State.IDLE)
	assert(not player.get_node("SpeedAura").visible)
	assert(not player.can_use_ability(Globals.animal_type.BUNNY)) # no cards while dying
	assert(await _until(func(): return player.sprite.frame >= 88, 30)) # death animation after the smoke
	assert(root.get_node("GlobalVariables").playerDieCount == deaths) # not respawned yet
	assert(await _until(func(): return not player.dying, 120))
	assert(root.get_node("GlobalVariables").playerDieCount == deaths + 1)

	player.get_node("TakeDamageSound").stop()
	world.queue_free()
	await _frames(6)
	print("PASS: death animation (untransforms first); buff animals frozen while casting (mid-air too, velocity kept); quick transforms for frog, mouse, bat, bunny, hedgehog, cat, spider, snail; hold keeps velocity; card checks; chaining; auras + clock; reset on death")
	quit()

func _jump_height() -> float:
	var y0: float = player.global_position.y
	var peak := y0
	await _press("jump")
	while not player.is_on_floor():
		peak = min(peak, player.global_position.y)
		await physics_frame
	return y0 - peak

func _settle() -> void:
	await _until(func(): return player.is_on_floor() and tr.state == tr.State.IDLE, 400)
	await _frames(5)

func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await _frames(2)

func _until(cond: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		if cond.call():
			return true
		await physics_frame
	return cond.call()

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame
