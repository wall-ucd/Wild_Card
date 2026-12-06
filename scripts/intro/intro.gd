class_name IntroScene
extends Node2D

signal finished

const GLYPH_SCENE := preload("res://scenes/fx/verdant_glyph.tscn")
const CIRCLE_SCENE := preload("res://scenes/fx/verdant_rune_circle.tscn")
const PORTAL_SCENE := preload("res://scenes/fx/verdant_portal_effect.tscn")
const WIZARD_BODY := Vector2(0, -40)
const PLAYER_HIDDEN_SCALE := Vector2(0.1, 0.1)
# notes for the glyph sounds so they go up like a scale
const GLYPH_NOTES := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26]
# distance from the player's middle to their feet
const PLAYER_FEET := Vector2(0, 34)
# cards are drawn this far below their position
const CARD_BOTTOM := 70.0
const SKIP_FONT := preload("res://assets/ui/sprout_lands/fonts/pixel_letters_font.png")

## Seconds before the wizard teleports in.
@export var start_delay := 0.8
## How high above the ground the wizard teleports in, before floating down.
@export var wizard_appear_height := 0.0
## Seconds the wizard takes to float down after teleporting in.
@export var wizard_float_time := 0.7
## Seconds the player takes to fade in inside the portal.
@export var player_fade_time := 1.0
## How many glyphs the wizard summons.
@export var glyph_count := 8
## Size of the glyph ring around the wizard when the glyphs first appear.
@export var cast_radius := 70.0
## Size of the glyph ring above the wizard.
@export var ring_radius := 100.0
## Seconds the glyph ring takes to move up above the wizard.
@export var ring_move_time := 1.1
## Degrees per second the glyph ring turns.
@export var ring_spin := 30.0
## Seconds the rune circle plays before it turns into the portal.
@export var rune_circle_time := 1.6
## How far the wizard moves to the right to make room once the portal is open.
@export var wizard_step := 130.0
## Seconds the wizard takes to move out of the way.
@export var wizard_step_time := 0.8
## Seconds the player takes to float down to the ground.
@export var float_down_time := 1.8
# give the player control at the end
@export var give_control_at_end := true

@export_group("After landing")
# how far the player walks left
@export var player_step := 130.0
# how long the walk takes
@export var player_step_time := 0.7
# how long the rune door takes to appear
@export var door_appear_time := 0.6
# how long the keys take to fly to their spots
@export var key_fly_time := 1.3
# how high the keys go when they fly
@export var key_arc_height := 200.0
# time between each key
@export var key_stagger := 0.35
# how small the cards are while they circle
@export var card_mini_scale := 0.35
# size of the card circle (wide and flat so it stays off the ground)
@export var card_ring_radius := Vector2(110, 62)
# middle of the card circle
@export var card_ring_center := Vector2(0, -72)
# how fast the cards spin
@export var card_ring_spin := 120.0
# how long the cards spin
@export var card_circle_time := 1.6
# how long the cards take to fly to their spots
@export var card_fly_time := 1.0
# time between each card
@export var card_fly_stagger := 0.12
# how high the cards go when they fly
@export var card_arc_height := 140.0
# how far from the door the wizard stands at the end
@export var farewell_wizard_gap := 140.0

@export_group("Skip")
# level that escape skips to (empty = the door's next level)
@export_file("*.tscn") var skip_to_level := ""
# skip text in the top right
@export var skip_text := "Press Escape to Skip Tutorial"

@export_group("Sounds")
# glyph appearing
@export var glyph_sound: AudioStream = preload("res://audio/level/intro/glyph_appear.wav")
# ward appearing
@export var ward_sound: AudioStream = preload("res://audio/level/intro/ward_appear.wav")
# portal opening
@export var portal_open_sound: AudioStream = preload("res://audio/level/intro/portal_open.wav")
# portal staying open (loops)
@export var portal_loop_sound: AudioStream = preload("res://audio/level/intro/portal_loop.wav")
# portal closing
@export var portal_close_sound: AudioStream = preload("res://audio/level/intro/portal_close.wav")
# player being summoned
@export var summon_sound: AudioStream = preload("res://audio/level/intro/character_summon.wav")
# card flying
@export var card_sound: AudioStream = preload("res://audio/cards/oxidvideos-taking-playing-card-3-522513.mp3")
# volume of all the sounds
@export var sound_volume_db := -4.0

@export_group("Dialogue")
# what the wizard says after the player lands
@export var dialogue_lines: PackedStringArray = [
	"Ah, there you are! The portal worked. Welcome, traveler.",
	"I am the keeper of these wilds, and I need your help. Step aside for a moment and let me summon a portal.",
]
# what he says after the keys
@export var after_keys_lines: PackedStringArray = [
	"Ah it seems your summoning left  magical interference which has locked the portal.",
	"Those are rune keys. The rune door needs both of them before it will open a portal.",
	"But you will need some help reaching them. Let me give you something.",
]
# what he says after the cards
@export var after_cards_lines: PackedStringArray = [
	"Those are Wild Cards. These cards transform you into the creature on them.",
	"For a short amount of time, you can do anything they can do. Pick them up and try them out!",
	"Using the cards, bring both rune keys back to the rune door, and it will open a portal for you.", 
	"Good luck!",
]
# what he says when the portal is open
@export var farewell_lines: PackedStringArray = [
	"Well done! You opened the portal all by yourself.",
	"Now that the portal is opened let me tell you of your purpose here.",
	"You are to be my champion, spreading word of my magical prowess through your actions.",
	"More obstacles and puzzles are waiting on the other side. I will be watching.",
]
# portrait and voice
@export var dialogue_speaker: DialogueSpeaker = preload("res://assets/characters/wizard/wizard_speaker.tres")
# move the camera down so the dialogue box doesn't cover them
@export var dialogue_camera_follow := true
# how long the camera takes to move
@export var dialogue_camera_time := 0.6

@onready var wizard: Wizard = $Wizard
@onready var portal_spot: Marker2D = $PortalSpot
@onready var landing: Marker2D = $PlayerLanding
@onready var effects: Node2D = $Effects
@onready var rune_door: RuneDoor = get_node_or_null("RuneDoor")

var _glyphs: Array[Node2D] = []
var _ring_center := Vector2.ZERO
var _ring_radius := 0.0
var _ring_angle := 0.0
var _spinning := false
var _done := false
var player: Player
var _portal_hum: AudioStreamPlayer
var _keys: Array[RuneKey] = []
var _cards: Array[card_pickup] = []
var _card_homes := {}
var _home_scales := {}
var _card_center := Vector2.ZERO
var _card_angle := 0.0
var _cards_spinning := false
var _skip_label: Label
var _skipping := false
var _ui_hidden: CanvasItem


func _ready() -> void:
	wizard.visible = false
	_find_props(self)
	# hide the keys, cards and door until they appear
	for key in _keys:
		_home_scales[key] = key.scale
		key.visible = false
		key.set_deferred("monitoring", false)
	for card in _cards:
		_card_homes[card] = card.global_position
		_home_scales[card] = card.scale
		card.visible = false
		card.set_deferred("monitoring", false)
	if rune_door:
		rune_door.visible = false
		rune_door.process_mode = Node.PROCESS_MODE_DISABLED
		rune_door.before_portal_enter = _farewell
	_make_skip_label()


func play_level_intro(level_player: Player) -> void:
	player = level_player
	player.begin_cutscene()
	player.visible = false
	player.global_position = landing.global_position
	play.call_deferred()


func play() -> void:
	# wizard summons the player
	await _wait(start_delay)
	await wizard.teleport_in(wizard_appear_height, wizard_float_time)
	await _wait(0.5)
	await _summon_glyphs()
	await _wait(0.4)
	await _raise_glyphs()
	var circle := await _open_rune_circle()
	var portal := await _swap_to_portal(circle)
	await _wizard_step_aside()
	await _summon_player(portal)
	await _close_portal(portal)
	wizard.face("left")
	await _wait(0.3)
	# first dialogue
	await _talk(dialogue_lines)
	# player moves left and the rune door appears
	await _player_step_left()
	await _raise_rune_door()
	# keys fly to their spots
	await _send_keys_out()
	# dialogue about the keys
	await _talk(after_keys_lines)
	# cards spin around the wizard then fly to their spots
	await _wait(0.3)
	await _deal_cards()
	# last dialogue
	await _talk(after_cards_lines)
	# give the player control (the goodbye is in _farewell)
	_done = true
	finished.emit()
	if give_control_at_end:
		player.end_cutscene()


func is_done() -> bool:
	return _done


func _process(delta: float) -> void:
	if _skip_label:
		_skip_label.visible = not _skipping and player != null and player.in_cutscene
	if _cards_spinning:
		_card_angle += deg_to_rad(card_ring_spin) * delta
		_place_cards()
	if not _spinning:
		return
	_ring_angle += deg_to_rad(ring_spin) * delta
	_place_glyphs()


func _place_glyphs() -> void:
	for i in _glyphs.size():
		var a := _ring_angle + TAU * i / _glyphs.size() - PI / 2.0
		_glyphs[i].global_position = _ring_center + Vector2.from_angle(a) * _ring_radius


func _summon_glyphs() -> void:
	_ring_center = wizard.global_position + WIZARD_BODY
	_ring_radius = cast_radius
	_spinning = true
	for i in glyph_count:
		var g := GLYPH_SCENE.instantiate() as VerdantGlyph
		g.glyph = i % 12
		g.scale = Vector2.ZERO
		g.modulate.a = 0.0
		effects.add_child(g)
		_glyphs.append(g)
		_place_glyphs()
		_play_sound(glyph_sound, pow(2.0, GLYPH_NOTES[i % GLYPH_NOTES.size()] / 12.0))
		var tween := create_tween().set_parallel(true)
		tween.tween_property(g, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(g, "modulate:a", 1.0, 0.2)
		await _wait(0.09)
	await _wait(0.25)


func _raise_glyphs() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "_ring_center", portal_spot.global_position, ring_move_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "_ring_radius", ring_radius, ring_move_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _open_rune_circle() -> AnimatedSprite2D:
	var circle := CIRCLE_SCENE.instantiate() as AnimatedSprite2D
	var full := circle.scale
	circle.scale = Vector2.ZERO
	circle.modulate.a = 0.0
	effects.add_child(circle)
	effects.move_child(circle, 0)
	circle.global_position = portal_spot.global_position
	_play_sound(ward_sound)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(circle, "scale", full, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(circle, "modulate:a", 1.0, 0.4)
	await tween.finished
	await _wait(rune_circle_time)
	return circle


func _swap_to_portal(circle: AnimatedSprite2D) -> AnimatedSprite2D:
	_play_sound(portal_open_sound)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(circle, "scale", circle.scale * 1.35, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(circle, "modulate", Color(2.5, 2.5, 2.5, 0.0), 0.45)
	await tween.finished
	circle.queue_free()
	var portal := PORTAL_SCENE.instantiate() as AnimatedSprite2D
	effects.add_child(portal)
	effects.move_child(portal, 0)
	portal.global_position = portal_spot.global_position
	portal.play("open")
	await portal.animation_finished
	portal.play("idle")
	_portal_hum = _play_sound(portal_loop_sound, 1.0, true)
	await _wait(0.35)
	return portal


func _wizard_step_aside() -> void:
	wizard.face("right")
	var tween := create_tween()
	tween.tween_property(wizard, "global_position:x", wizard.global_position.x + wizard_step, wizard_step_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	wizard.face("left")
	await _wait(0.25)


func _summon_player(portal: AnimatedSprite2D) -> void:
	player.global_position = portal.global_position
	player.set_idle_animation()
	player.scale = PLAYER_HIDDEN_SCALE
	player.modulate.a = 0.0
	player.visible = true
	_play_sound(summon_sound)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(player, "scale", Vector2.ONE, player_fade_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(player, "modulate:a", 1.0, player_fade_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished
	await _wait(0.3)
	tween = create_tween()
	tween.tween_property(player, "global_position:y", landing.global_position.y, float_down_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _close_portal(portal: AnimatedSprite2D) -> void:
	_spinning = false
	var tween := create_tween().set_parallel(true)
	for i in _glyphs.size():
		var g := _glyphs[i]
		var delay := 0.05 * i
		tween.tween_property(g, "global_position", portal.global_position, 0.4).set_delay(delay) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(g, "scale", Vector2(0.3, 0.3), 0.4).set_delay(delay)
		tween.tween_property(g, "modulate:a", 0.0, 0.4).set_delay(delay)
	await tween.finished
	for g in _glyphs:
		g.queue_free()
	_glyphs.clear()
	portal.play("close")
	_play_sound(portal_close_sound)
	_stop_portal_hum()
	await portal.animation_finished
	portal.queue_free()


# show the wizard's lines (moves the camera if needed)
func _talk(lines: PackedStringArray) -> void:
	if lines.is_empty():
		return
	var camera := get_viewport().get_camera_2d()
	_hide_ui(true)
	var pan := 0.0
	if dialogue_camera_follow and camera:
		var lowest := player.global_position + PLAYER_FEET
		if wizard.visible and wizard.global_position.y > lowest.y:
			lowest = wizard.global_position
		pan = DialogueBox.camera_pan_to_clear(camera, lowest)
	await _pan_camera(camera, pan)
	await DialogueBox.create(self).play(lines, dialogue_speaker)
	await _pan_camera(camera, -pan)
	_hide_ui(false)


func _hide_ui(hidden: bool) -> void:
	if hidden:
		var camera := get_viewport().get_camera_2d()
		_ui_hidden = camera.get_node_or_null("UI") as CanvasItem if camera else null
		if _ui_hidden:
			_ui_hidden.visible = false
	elif _ui_hidden:
		_ui_hidden.visible = true
		_ui_hidden = null


func _pan_camera(camera: Camera2D, distance: float) -> void:
	if camera == null or is_zero_approx(distance):
		return
	var tween := create_tween()
	tween.tween_property(camera, "global_position:y", camera.global_position.y + distance, dialogue_camera_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _player_step_left() -> void:
	if is_zero_approx(player_step):
		return
	_face_player(true)
	_set_player_walking(true)
	var tween := create_tween()
	tween.tween_property(player, "global_position:x", player.global_position.x - player_step, player_step_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_set_player_walking(false)
	await _wait(0.15)
	_face_player(false)
	await _wait(0.2)


func _face_player(left: bool) -> void:
	player.sprite.flip_h = left
	player.change_facing(Character.Facing.LEFT if left else Character.Facing.RIGHT)


func _set_player_walking(walking: bool) -> void:
	player.animation_tree["parameters/conditions/idle"] = not walking
	player.animation_tree["parameters/conditions/moving"] = walking


func _raise_rune_door() -> void:
	if rune_door == null:
		return
	var full := rune_door.scale
	rune_door.visible = true
	rune_door.scale = full * 0.2
	rune_door.modulate.a = 0.0
	_play_sound(ward_sound)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(rune_door, "scale", full, door_appear_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(rune_door, "modulate:a", 1.0, door_appear_time * 0.6)
	await tween.finished
	rune_door.process_mode = Node.PROCESS_MODE_INHERIT
	await _wait(0.3)


func _send_keys_out() -> void:
	if _keys.is_empty():
		return
	var from := rune_door.circle.global_position if rune_door else portal_spot.global_position
	for i in _keys.size():
		_fly_key(_keys[i], from, i)
		await _wait(key_stagger)
	await _wait(key_fly_time - key_stagger + 0.3)


func _fly_key(key: RuneKey, from: Vector2, index: int) -> void:
	var to := key.home
	var control := _arc_control(from, to, key_arc_height, index)
	key.global_position = from
	var full: Vector2 = _home_scales[key]
	key.scale = full * 0.3
	key.modulate.a = 0.0
	key.visible = true
	_play_sound(glyph_sound, pow(2.0, (GLYPH_NOTES[index % GLYPH_NOTES.size()] - 5) / 12.0))
	var tween := create_tween().set_parallel(true)
	tween.tween_method(func(t: float): key.global_position = _bezier(from, control, to, t), 0.0, 1.0, key_fly_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(key, "scale", full, key_fly_time * 0.5)
	tween.tween_property(key, "modulate:a", 1.0, 0.25)
	await tween.finished
	key.global_position = to
	key.set_deferred("monitoring", true)


func _deal_cards() -> void:
	if _cards.is_empty():
		return
	_card_center = wizard.global_position + card_ring_center
	_card_angle = 0.0
	_cards_spinning = true
	for i in _cards.size():
		var card := _cards[i]
		card.scale = Vector2(0.01, 0.01)
		card.modulate.a = 0.0
		card.visible = true
		card.z_index += 5
		_place_cards()
		var tween := create_tween().set_parallel(true)
		tween.tween_property(card, "scale", _home_scales[card] * card_mini_scale, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "modulate:a", 1.0, 0.2)
		_play_sound(glyph_sound, pow(2.0, GLYPH_NOTES[i % GLYPH_NOTES.size()] / 12.0))
		await _wait(0.09)
	await _wait(card_circle_time)
	_cards_spinning = false
	for i in _cards.size():
		_fly_card(_cards[i], i)
		await _wait(card_fly_stagger)
	await _wait(card_fly_time + 0.2)


func _place_cards() -> void:
	for i in _cards.size():
		var card := _cards[i]
		var a := _card_angle + TAU * i / _cards.size() - PI / 2.0
		# put the card on the circle
		var offset := Vector2(cos(a) * card_ring_radius.x, sin(a) * card_ring_radius.y)
		card.global_position = _card_center + offset - Vector2(0, CARD_BOTTOM * card.scale.y)


func _fly_card(card: card_pickup, index: int) -> void:
	var from := card.global_position
	var to: Vector2 = _card_homes[card]
	var control := _arc_control(from, to, card_arc_height, index)
	_play_sound(card_sound, randf_range(0.95, 1.1))
	var tween := create_tween().set_parallel(true)
	tween.tween_method(func(t: float): card.global_position = _bezier(from, control, to, t), 0.0, 1.0, card_fly_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(card, "scale", _home_scales[card], card_fly_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	card.global_position = to
	card.scale = _home_scales[card]
	card.z_index -= 5
	card.set_deferred("monitoring", true)


# middle point for the curve (not in the center so it's uneven)
func _arc_control(from: Vector2, to: Vector2, height: float, index: int) -> Vector2:
	var lean := 0.3 if index % 2 == 0 else 0.68
	lean += randf_range(-0.06, 0.06)
	return Vector2(lerpf(from.x, to.x, lean), minf(from.y, to.y) - height)


static func _bezier(a: Vector2, control: Vector2, b: Vector2, t: float) -> Vector2:
	return a.lerp(control, t).lerp(control.lerp(b, t), t)


# wizard says goodbye at the portal before the player goes in
func _farewell(p: Player) -> void:
	if wizard.visible:
		await wizard.teleport_out()
	var door_at := rune_door.global_position if rune_door else p.global_position
	var side := -1.0 if p.global_position.x >= door_at.x else 1.0
	wizard.global_position = Vector2(door_at.x + side * farewell_wizard_gap, door_at.y)
	wizard.face("left" if side > 0.0 else "right")
	await wizard.teleport_in()
	await _wait(0.3)
	await _talk(farewell_lines)
	await _wait(0.2)


func _find_props(node: Node) -> void:
	for child in node.get_children():
		if child is RuneKey:
			_keys.append(child)
		elif child is card_pickup:
			_cards.append(child)
		else:
			_find_props(child)


func _make_skip_label() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 49
	add_child(layer)
	_skip_label = Label.new()
	_skip_label.text = skip_text
	_skip_label.add_theme_font_override("font", SKIP_FONT)
	_skip_label.add_theme_font_size_override("font_size", 15)
	_skip_label.add_theme_color_override("font_color", Color(1, 0.97, 0.88))
	_skip_label.add_theme_color_override("font_shadow_color", Color(0.15, 0.1, 0.1, 0.85))
	_skip_label.add_theme_constant_override("shadow_offset_x", 1)
	_skip_label.add_theme_constant_override("shadow_offset_y", 1)
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_skip_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	# under the settings gear
	_skip_label.offset_left = -436
	_skip_label.offset_right = -16
	_skip_label.offset_top = 116
	_skip_label.offset_bottom = 134
	_skip_label.visible = false
	layer.add_child(_skip_label)


func _unhandled_input(event: InputEvent) -> void:
	if _skip_label == null or not _skip_label.visible:
		return
	if event.is_action_pressed("skip_tutorial") and not event.is_echo():
		get_viewport().set_input_as_handled()
		skip()


# skip to the next level
func skip() -> void:
	if _skipping:
		return
	_skipping = true
	_hide_ui(false)
	var target := skip_to_level
	if target.is_empty() and rune_door:
		target = rune_door.next_level
	var world := get_parent()
	while world and not world.has_method("load_level"):
		world = world.get_parent()
	if world and not target.is_empty():
		world.load_level.call_deferred(target)


# play a sound (looping sounds need loop turned on in the import settings)
func _play_sound(stream: AudioStream, pitch := 1.0, loop := false) -> AudioStreamPlayer:
	if stream == null:
		return null
	var sound := AudioStreamPlayer.new()
	sound.stream = stream
	sound.pitch_scale = pitch
	sound.volume_db = sound_volume_db
	sound.bus = &"Sound Effects"
	add_child(sound)
	if not loop:
		sound.finished.connect(sound.queue_free)
	sound.play()
	return sound


func _stop_portal_hum() -> void:
	if _portal_hum == null:
		return
	var hum := _portal_hum
	_portal_hum = null
	var tween := create_tween()
	tween.tween_property(hum, "volume_db", -40.0, 0.4)
	tween.tween_callback(hum.queue_free)


func _wait(seconds: float) -> void:
	if not is_inside_tree():
		# level changed so stop here
		await tree_entered
	await get_tree().create_timer(seconds, false).timeout
