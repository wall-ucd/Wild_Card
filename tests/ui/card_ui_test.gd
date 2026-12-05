extends SceneTree

# Run: godot --headless --path . --script res://tests/ui/card_ui_test.gd --quit-after 8000
var world
var player
var ui
var display
var effects

func _initialize() -> void:
	call_deferred("_test")

func _card(animal) -> Node:
	for c in display.cards:
		if c.animal == animal:
			return c
	return null

func _test() -> void:
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	if world.has_node("BackgroundMusic"):
		world.get_node("BackgroundMusic").stop()
	player = world.get_node("Player")
	ui = world.get_node("Camera2D/UI")
	display = ui.get_node("CardDisplay")
	effects = ui.get_node("EffectDisplay")
	world.load_level("res://scenes/levels/test_level.tscn")
	await physics_frame
	assert(await _until(func(): return not player.in_cutscene and player.is_on_floor(), 600))
	var attempts: int = ui.attempts

	for a in [Globals.animal_type.FROG, Globals.animal_type.BAT, Globals.animal_type.CAT, Globals.animal_type.CAT]:
		ui.addCard(a)
	await _frames(3)
	var frog = _card(Globals.animal_type.FROG)
	var bat = _card(Globals.animal_type.BAT)
	var cat = _card(Globals.animal_type.CAT)
	assert(cat.quantity == 2)

	# on the ground: frog usable, bat tinted (gliding needs the air)
	assert(frog.canUse and not bat.canUse)
	assert(bat.modulate != Color(1, 1, 1, 1))
	# pressing a tinted card doesn't use it up
	bat.signalCardPressed()
	assert(bat.quantity == 1 and player.transformation.state == 0)

	# cat: card used, its ring appears, the other cat card is tinted until the buff ends
	cat.signalCardPressed()
	assert(cat.quantity == 1)
	assert(await _until(func(): return player.speedBoost, 60))
	await _frames(3)
	assert(effects.effects.size() == 1 and effects.effects[0].animal == Globals.animal_type.CAT)
	assert(not cat.canUse)
	assert(await _until(func(): return not player.speedBoost, 60 * 4))
	await _frames(3)
	assert(effects.effects.size() == 0)
	# the cat card stays tinted until you stop being the cat (2.5s), then it's usable again
	assert(await _until(func(): return player.transformation.state == 0, 60 * 3))
	await _frames(3)
	assert(cat.canUse)

	# frog in the air is tinted
	Input.action_press("jump"); await physics_frame; Input.action_release("jump")
	await _frames(6)
	assert(not frog.canUse and bat.canUse)
	await _until(func(): return player.is_on_floor(), 200)

	# level change: hand and rings cleared, but it's not an attempt
	world.load_level("res://scenes/levels/test_level.tscn")
	await _frames(3)
	assert(display.cards.size() == 0 and effects.effects.size() == 0)
	assert(ui.attempts == attempts)

	# dying is an attempt
	assert(await _until(func(): return not player.in_cutscene, 600))
	player.take_damage()
	assert(await _until(func(): return ui.attempts == attempts + 1, 120))

	player.get_node("TakeDamageSound").stop()
	world.queue_free()
	await _frames(6)
	print("PASS: card tints follow the player's card check, tinted cards aren't used up, buff rings, level change isn't an attempt, death is")
	quit()

func _until(cond: Callable, max_frames: int) -> bool:
	for i in range(max_frames):
		if cond.call():
			return true
		await physics_frame
	return cond.call()

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame
