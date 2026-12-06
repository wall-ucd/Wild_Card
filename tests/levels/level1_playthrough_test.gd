extends SceneTree

# Run: godot --headless --path . --fixed-fps 60 --script res://tests/levels/level1_playthrough_test.gd --quit-after 1200
const FIRST_LEVEL := "res://scenes/levels/level1.tscn"
const NEXT_LEVEL := "res://scenes/levels/level2.tscn"

var world: Node2D
var player
var hand

func _initialize() -> void:
	call_deferred("_test_level")

func _test_level() -> void:
	root.size = Vector2i(1152, 648)
	root.get_node("GlobalVariables").level = load("res://scripts/level/world.gd").levels.find(FIRST_LEVEL)
	world = load("res://world.tscn").instantiate()
	root.add_child(world)
	player = world.get_node("Player")
	hand = world.get_node("%UI/CardDisplay")
	assert(world.current_level.scene_file_path == FIRST_LEVEL)
	for frame in range(180):
		if not player.in_cutscene and player.is_on_floor():
			break
		await physics_frame
	assert(not player.in_cutscene)
	assert(player.is_on_floor())

	# Play from the real spawn using the same movement and card controls as the game.
	await _reach_valley(770.0)
	assert(hand.cards.size() == 1 and hand.cards[0].animal == Globals.animal_type.HEDGEHOG)
	Input.action_press("move_right")
	await _jump()
	await _frames(24)
	_use_card(Globals.animal_type.HEDGEHOG)
	assert(hand.cards.is_empty())
	for frame in range(350):
		await physics_frame
		if world.current_level.scene_file_path != FIRST_LEVEL:
			break
	Input.action_release("move_right")
	assert(world.current_level.scene_file_path == NEXT_LEVEL)

	await _frames(6)
	world.queue_free()
	await _frames(6)
	print("PASS: first campaign stage from spawn through the Hedgehog dash to the Frog/Bunny stage")
	quit()

func _reach_valley(stop_x: float) -> void:
	Input.action_press("move_right")
	await _move_until_x(215.0)
	assert(player.is_on_floor())
	await _jump()
	await _move_until_x(stop_x)
	Input.action_release("move_right")
	await _frames(2)
	assert(player.is_on_floor() and player.global_position.y > 560.0)

func _jump() -> void:
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")

func _move_until_x(target_x: float) -> void:
	for frame in range(150):
		if player.global_position.x >= target_x:
			return
		await physics_frame
	assert(false, "Could not reach x = %s from %s" % [target_x, player.global_position])

func _use_card(animal: Globals.animal_type) -> void:
	for card in hand.cards:
		if card.animal == animal:
			_click(card.get_node("Button"))
			return
	assert(false, "Expected to pick up %s" % Globals.animal_type.keys()[animal])

func _click(button: Button) -> void:
	var center := button.get_global_transform_with_canvas() * (button.size * 0.5)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = center
		root.push_input(event, true)

func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame
