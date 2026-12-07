class_name DialogueBox
extends CanvasLayer
# dialogue box: shows a portrait, types out the text and waits for enter
# use it like: await DialogueBox.create(self).play(lines, speaker)
# the font only has capital letters so everything shows in caps

signal finished
# sent when a page is done typing
signal page_shown
# sent when enter is pressed on a finished page
signal _advance

const SCENE_PATH := "res://scenes/ui/dialogue_box.tscn"

# the box art is drawn 3x bigger
const BOX_SCALE := 3.0
# extra rows added to the middle of the box so 3 lines fit
const EXTRA_ROWS := 6
# size of the box art (before it gets scaled)
const BOX_SIZE := Vector2(304, 64 + EXTRA_ROWS)
# the dark square where the portrait goes
const PORTRAIT_RECT := Rect2(16, 15, 32, 32 + EXTRA_ROWS)
# where the text goes in the speech bubble
const TEXT_RECT := Rect2(65, 22, 222, 33 + EXTRA_ROWS)
# the font is 15px tall so 30 makes it 2x
const FONT_SIZE := 30
# space between lines
const LINE_SPACING := 4
# gap between the box and the bottom of the screen
const BOTTOM_MARGIN := 8.0
# the 3 dots at the end of a page (size, spacing, gap after the text, nudge to line up)
const DOT_SCALE := 3.0
const DOT_STRIDE := 21.0
const DOT_GAP := 6.0
const DOT_DROP := -11.0
# empty pixels before the dot in its frame
const DOT_FRAME_LEFT := 5.0

# make spaces and punctuation thinner (letters are 9 wide)
const NARROW_ADVANCE := {" ": 6, ".": 3, ",": 4, ":": 5, ";": 5, "'": 3, "!": 6, "(": 4, ")": 4}

# letters typed per second
@export var characters_per_second := 55.0
# max lines on a page
@export var max_lines := 3
# how long the box takes to slide in and out
@export var open_time := 0.18

@onready var _panel: Control = $Root/Panel
@onready var _box: NinePatchRect = $Root/Panel/Box
@onready var _portrait_clip: Control = $Root/Panel/Box/Portrait
@onready var _portrait: AnimatedSprite2D = $Root/Panel/Box/Portrait/Sprite
@onready var _label: Label = $Root/Panel/Text
@onready var _dots: Node2D = $Root/Panel/Dots
@onready var _voice: AudioStreamPlayer = $Voice

var _pages: Array[String] = []
var _page_index := 0
var _shown := 0.0
var _typing := false
var _waiting := false
var _open := false
var _speaker: DialogueSpeaker


# how far the camera has to move down so this point is above the box
static func camera_pan_to_clear(camera: Camera2D, world_point: Vector2, margin := 16.0) -> float:
	if camera == null:
		return 0.0
	var view := camera.get_viewport_rect().size
	var screen_y := (world_point.y - camera.get_screen_center_position().y) * camera.zoom.y + view.y / 2.0
	var box_top := view.y - BOTTOM_MARGIN - BOX_SIZE.y * BOX_SCALE
	return maxf(0.0, (screen_y - (box_top - margin)) / camera.zoom.y)


# make a new dialogue box
static func create(parent: Node) -> DialogueBox:
	var box := (load(SCENE_PATH) as PackedScene).instantiate() as DialogueBox
	parent.add_child(box)
	return box


func _ready() -> void:
	_tighten_punctuation(_label.get_theme_font("font") as FontFile)
	_layout()
	_label.text = ""
	_dots.visible = false
	_panel.modulate.a = 0.0


# show each line, wait for enter, then close the box
func play(lines: PackedStringArray, speaker: DialogueSpeaker = null) -> void:
	_set_speaker(speaker)
	await _slide(true)
	for line in lines:
		_pages = paginate(line)
		for i in _pages.size():
			_page_index = i
			_start_page(_pages[i])
			await page_shown
			await _next_pressed()
	await _slide(false)
	finished.emit()
	queue_free()


# true when the page is done and waiting for enter
func is_waiting() -> bool:
	return _waiting


# true while letters are still typing
func is_typing() -> bool:
	return _typing


# the text on the page right now
func current_page() -> String:
	return _label.text


# split a line into pages that fit in the box (with room for the dots)
func paginate(text: String) -> Array[String]:
	var font := _label.get_theme_font("font")
	var room := TEXT_RECT.size.x * BOX_SCALE - _dots_width()
	var rows: Array[String] = []
	var row := ""
	for word in text.strip_edges().split(" ", false):
		var attempt := word if row.is_empty() else row + " " + word
		if row.is_empty() or font.get_string_size(attempt, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x <= room:
			row = attempt
		else:
			rows.append(row)
			row = word
	if not row.is_empty():
		rows.append(row)
	var pages: Array[String] = []
	for i in range(0, rows.size(), max_lines):
		pages.append("\n".join(rows.slice(i, i + max_lines)))
	if pages.is_empty():
		pages.append("")
	return pages


func _process(delta: float) -> void:
	if not _typing:
		return
	var before := int(_shown)
	_shown += characters_per_second * delta
	_label.visible_characters = int(_shown)
	for i in range(before, mini(int(_shown), _label.text.length())):
		if _starts_word(_label.text, i):
			_play_voice()
			break
	if _shown >= _label.text.length():
		_finish_page()


func _input(event: InputEvent) -> void:
	if not _open or not event.is_action_pressed("dialogue_next") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _typing:
		_finish_page()
	elif _waiting:
		_waiting = false
		_dots.visible = false
		_advance.emit()


func _next_pressed() -> void:
	await _advance


func _start_page(text: String) -> void:
	_waiting = false
	_dots.visible = false
	_label.text = text
	_label.visible_characters = 0
	_shown = 0.0
	_typing = true


func _finish_page() -> void:
	_typing = false
	_label.visible_characters = -1
	_place_dots()
	_dots.visible = true
	# start each dot a bit later so they bounce in a wave
	for i in _dots.get_child_count():
		var dot := _dots.get_child(i) as AnimatedSprite2D
		dot.play(&"bounce")
		dot.set_frame_and_progress((_dots.get_child_count() - 1 - i) * 2, 0.0)
	_waiting = true
	page_shown.emit()


# put the dots after the last word
func _place_dots() -> void:
	var font := _label.get_theme_font("font")
	var rows := _label.text.split("\n")
	var last := rows[rows.size() - 1]
	var width := font.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var row_height := font.get_height(FONT_SIZE) + LINE_SPACING
	var x := _label.position.x + width + DOT_GAP - DOT_FRAME_LEFT * DOT_SCALE
	var y := _label.position.y + (rows.size() - 1) * row_height + DOT_DROP
	for i in _dots.get_child_count():
		(_dots.get_child(i) as Node2D).position = Vector2(x + i * DOT_STRIDE, y)


static func _tighten_punctuation(font: FontFile) -> void:
	if font == null or font.has_meta(&"punctuation_tightened"):
		return
	for character in NARROW_ADVANCE:
		font.set_glyph_advance(0, font.fixed_size, character.unicode_at(0), Vector2(NARROW_ADVANCE[character], 0))
	font.set_meta(&"punctuation_tightened", true)


func _dots_width() -> float:
	return DOT_GAP + DOT_STRIDE * 3


# true if this letter starts a word (so the voice plays once per word)
static func _starts_word(text: String, i: int) -> bool:
	if not _is_letter_or_digit(text[i]):
		return false
	return i == 0 or not (_is_letter_or_digit(text[i - 1]) or text[i - 1] == "'")


static func _is_letter_or_digit(c: String) -> bool:
	return (c >= "0" and c <= "9") or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z")


# play the talking sound, a little higher or lower each time
func _play_voice() -> void:
	if _speaker == null or _speaker.voice == null:
		return
	var spread := _speaker.voice_pitch_variation
	_voice.pitch_scale = _speaker.voice_pitch * randf_range(1.0 - spread, 1.0 + spread)
	_voice.play()


func _set_speaker(speaker: DialogueSpeaker) -> void:
	_speaker = speaker
	if speaker and speaker.voice:
		_voice.stream = speaker.voice
		_voice.volume_db = speaker.voice_volume_db
	if speaker == null or speaker.portrait_frames == null:
		_portrait.visible = false
		return
	_portrait.visible = true
	_portrait.sprite_frames = speaker.portrait_frames
	_portrait.scale = Vector2.ONE * speaker.portrait_scale
	_portrait.position = speaker.portrait_offset
	_portrait.play(speaker.portrait_animation)


# size and place everything
func _layout() -> void:
	var size := BOX_SIZE * BOX_SCALE
	_panel.offset_left = -size.x / 2.0
	_panel.offset_right = size.x / 2.0
	_panel.offset_top = -size.y - BOTTOM_MARGIN
	_panel.offset_bottom = -BOTTOM_MARGIN
	_box.size = BOX_SIZE
	_box.scale = Vector2.ONE * BOX_SCALE
	_portrait_clip.position = PORTRAIT_RECT.position
	_portrait_clip.size = PORTRAIT_RECT.size
	_label.position = TEXT_RECT.position * BOX_SCALE
	_label.size = TEXT_RECT.size * BOX_SCALE
	_label.add_theme_constant_override("line_spacing", LINE_SPACING)
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	for dot in _dots.get_children():
		(dot as Node2D).scale = Vector2.ONE * DOT_SCALE


func _slide(opening: bool) -> void:
	_open = false
	var drop := 24.0
	var top := -BOX_SIZE.y * BOX_SCALE - BOTTOM_MARGIN
	var bottom := -BOTTOM_MARGIN
	if opening:
		_panel.offset_top = top + drop
		_panel.offset_bottom = bottom + drop
	var shift := 0.0 if opening else drop
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_panel, "modulate:a", 1.0 if opening else 0.0, open_time)
	tween.tween_property(_panel, "offset_top", top + shift, open_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	tween.tween_property(_panel, "offset_bottom", bottom + shift, open_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	await tween.finished
	_open = opening
