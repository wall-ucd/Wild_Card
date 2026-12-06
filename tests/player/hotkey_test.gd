extends SceneTree

# Run: godot --headless --path . --script res://tests/player/hotkey_test.gd --quit-after 12000
var world
var player
var tr
var hand

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	# hotkeys are on by default so turn them off first
	root.get_node("GlobalVariables").hotkeyMode = false
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	player = world.get_node("Player")
	tr = player.transformation
	hand = world.get_node("%UI/CardDisplay")
	world.load_level("res://scenes/levels/test_level.tscn")
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene, 600))
	await _settle()

	hand.addCard(Globals.animal_type.HEDGEHOG)
	var hogs := _count(Globals.animal_type.HEDGEHOG)
	await _press(["hotkey_hedgehog"])
	assert(not player.dashing and _count(Globals.animal_type.HEDGEHOG) == hogs)
	await _press(["hotkey_mode"])
	assert(root.get_node("GlobalVariables").hotkeyMode)
	assert(world.get_node("%UI").find_child("Hotkey_Mode", true, false).visible)

	await _press(["hotkey_hedgehog"], 1)
	assert(player.dashing and player.form.name == "Hedgehog")
	assert(_count(Globals.animal_type.HEDGEHOG) == hogs - 1)
	await _settle()

	hand.clearHand()
	await _press(["hotkey_cat"])
	assert(not player.speedBoost and tr.state == tr.State.IDLE)

	hand.addCard(Globals.animal_type.CAT)
	await _press(["hotkey_cat"], 1)
	assert(player.speedBoost and player.form.name == "Cat")
	await _settle()
	await _until(func(): return not player.speedBoost, 200)
	hand.addCard(Globals.animal_type.SNAIL)
	await _press(["hotkey_snail"], 1)
	assert(player.slowTime and player.form.name == "Snail")
	await _until(func(): return not player.slowTime and tr.state == tr.State.IDLE, 400)
	await _settle()
	hand.addCard(Globals.animal_type.SPIDER)
	await _press(["hotkey_spider"], 1)
	assert(tr.is_spider())
	await _until(func(): return tr.state == tr.State.IDLE, 400)
	await _settle()

	hand.addCard(Globals.animal_type.MOUSE)
	var mice := _count(Globals.animal_type.MOUSE)
	await _press(["hotkey_mouse"], 1)
	assert(player.shrunk and player.form.name == "Mouse")
	assert(_count(Globals.animal_type.MOUSE) == mice - 1)
	await _until(func(): return not player.shrunk and tr.state == tr.State.IDLE, 500)
	await _settle()

	hand.addCard(Globals.animal_type.FROG)
	var frogs := _count(Globals.animal_type.FROG)
	var y0: float = player.global_position.y
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	assert(player.velocity.y < 0 and tr.state == tr.State.IDLE)
	Input.action_release("jump")
	assert(_count(Globals.animal_type.FROG) == frogs)
	var tap_peak := await _peak(y0)
	await _settle()
	Input.action_press("hotkey_frog")
	await physics_frame
	assert(tr.state == tr.State.IDLE)
	await _press(["jump"], 1)
	Input.action_release("hotkey_frog")
	assert(tr.state == tr.State.ACTIVE and player.form.name == "Frog")
	assert(_count(Globals.animal_type.FROG) == frogs - 1)
	var frog_peak := await _peak(y0)
	assert(y0 - frog_peak > (y0 - tap_peak) * 1.5)
	await _settle()
	hand.clearHand()
	Input.action_press("hotkey_frog")
	await _press(["jump"], 1)
	Input.action_release("hotkey_frog")
	assert(player.velocity.y < 0 and tr.state == tr.State.IDLE)
	await _settle()

	hand.addCard(Globals.animal_type.BUNNY)
	var bunnies := _count(Globals.animal_type.BUNNY)
	await _press(["jump"])
	await _frames(12)
	assert(not player.is_on_floor())
	await _press(["jump"], 1)
	assert(player.form.name == "Bunny" and player.velocity.y < 0)
	assert(_count(Globals.animal_type.BUNNY) == bunnies - 1)
	await _settle()

	hand.addCard(Globals.animal_type.BAT)
	var bats := _count(Globals.animal_type.BAT)
	Input.action_press("jump")
	Input.action_press("hotkey_glide")
	await _frames(30)
	Input.action_release("jump")
	Input.action_release("hotkey_glide")
	assert(not player.gliding and _count(Globals.animal_type.BAT) == bats)
	await _settle()

	await _press(["jump"])
	await _frames(10)
	Input.action_press("jump")
	Input.action_press("hotkey_glide")
	await _frames(int(player.BAT_HOLD_TIME * 60) + 3)
	assert(player.gliding and player.form.name == "Bat")
	assert(_count(Globals.animal_type.BAT) == bats - 1)
	Input.action_release("jump")
	Input.action_release("hotkey_glide")
	await _settle()

	hand.addCard(Globals.animal_type.BAT)
	hand.addCard(Globals.animal_type.BUNNY)
	bats = _count(Globals.animal_type.BAT)
	bunnies = _count(Globals.animal_type.BUNNY)
	await _press(["jump"])
	await _frames(10)
	await _press(["jump", "hotkey_glide"], 3)
	await _frames(1)
	assert(player.form.name == "Bunny" and not player.gliding)
	assert(_count(Globals.animal_type.BAT) == bats and _count(Globals.animal_type.BUNNY) == bunnies - 1)
	await _settle()

	await _press(["hotkey_mode"])
	assert(not root.get_node("GlobalVariables").hotkeyMode)
	await _press(["jump"])
	await _frames(10)
	await _press(["jump", "hotkey_glide"], 30)
	assert(not player.gliding and _count(Globals.animal_type.BAT) == bats)

	world.queue_free()
	await _frames(6)
	print("PASS: hotkey mode toggles with H; hedgehog Shift, cat 1, snail 2, spider 3, mouse 4; frog Down + jump (plain jump instant); bunny air jump; bat held Space in the air; Space tap = bunny; hotkeys use cards; nothing without a card")
	quit()


func _count(animal) -> int:
	for c in hand.cards:
		if c.animal == animal:
			return c.quantity
	return 0

func _peak(y0: float) -> float:
	var peak := y0
	await physics_frame
	while not player.is_on_floor():
		peak = min(peak, player.global_position.y)
		await physics_frame
	return peak

func _settle() -> void:
	await _until(func(): return player.is_on_floor() and tr.state == tr.State.IDLE and not player.dashing, 400)
	await _frames(5)

func _press(actions: Array, hold_frames := 1) -> void:
	for a in actions:
		Input.action_press(a)
	await _frames(hold_frames)
	for a in actions:
		Input.action_release(a)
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
