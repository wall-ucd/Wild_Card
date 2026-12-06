extends SceneTree

# Run: godot --headless --path . --script res://tests/ui/dialogue_test.gd --quit-after 12000

const SPEAKER := preload("res://assets/characters/wizard/wizard_speaker.tres")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var box := DialogueBox.create(root)
	await process_frame

	# long lines get split into pages
	var long := "This line is long enough that it has to be split over more than one page of the dialogue box, so the paging has something to do here."
	var pages := box.paginate(long)
	assert(pages.size() == 2)
	for page in pages:
		assert(page.split("\n").size() <= box.max_lines)
	assert(" ".join(pages).replace("\n", " ") == long)
	assert(box.paginate("Short.").size() == 1 and box.paginate("Short.")[0] == "Short.")

	# voice plays once per word
	var starts := 0
	var text := "Ah, you're here: 12 cards!"
	for i in text.length():
		if DialogueBox._starts_word(text, i):
			starts += 1
	assert(starts == 5)

	var done := [false]
	box.finished.connect(func(): done[0] = true)
	box.play(["Hello there.", long], SPEAKER)

	# first page types out then shows the dots
	while not box.is_typing():
		await process_frame
	assert(box.current_page() == "Hello there.")
	assert(box.get_node("Root/Panel/Box/Portrait/Sprite").is_playing())
	assert(box.get_node("Voice").stream == SPEAKER.voice and SPEAKER.voice != null)
	while not box.is_waiting():
		await process_frame
	assert(box.get_node("Root/Panel/Dots").visible)

	# enter goes to the next page, or shows the whole page if still typing
	_enter()
	await process_frame
	assert(box.is_typing() and box.current_page() == pages[0])
	assert(not box.get_node("Root/Panel/Dots").visible)
	_enter()
	await process_frame
	assert(box.is_waiting() and box.get_node("Root/Panel/Text").visible_characters == -1)
	_enter()
	await process_frame
	assert(box.current_page() == pages[1])
	while not box.is_waiting():
		await process_frame
	_enter()
	for i in 30:
		await process_frame
	assert(done[0])
	assert(not is_instance_valid(box))
	print("PASS: dialogue box pages long lines, types them out, shows the dots, plays the voice once per word, and Enter skips, advances and closes")
	quit()

func _enter() -> void:
	var ev := InputEventAction.new()
	ev.action = "dialogue_next"
	ev.pressed = true
	Input.parse_input_event(ev)
