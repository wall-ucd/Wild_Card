@tool
class_name WizardTrigger
extends Area2D
# when the player walks in, the wizard teleports to WizardSpot, talks, then leaves
# the player can't move while this happens
# to use: add wizard_trigger.tscn to a level, resize the CollisionShape2D,
# move WizardSpot to where he should stand and type the lines in the Inspector

# what the wizard says
@export_multiline var dialogue_lines: PackedStringArray = ["..."]:
	set(value):
		dialogue_lines = value
		update_configuration_warnings()
# portrait and voice
@export var speaker: DialogueSpeaker = preload("res://assets/characters/wizard/wizard_speaker.tres")

@export_group("Wizard")
# leave empty to use the level's wizard
@export var wizard: Wizard
# which way the wizard faces
@export_enum("Toward player", "Left", "Right", "Front") var wizard_facing := 0
# wait before talking
@export var pause_before_dialogue := 0.3
# wait before leaving
@export var pause_after_dialogue := 0.2

@export_group("Trigger")
# only happens once
@export var only_once := true
# wait for the player to land first
@export var wait_for_ground := true

@export_group("Screen")
# hide the timer and buttons while he talks
@export var hide_ui := true
# move the camera down so the dialogue box doesn't cover them
@export var camera_follow := true
# how long the camera takes to move
@export var camera_pan_time := 0.6

const WIZARD_SCENE_PATH := "res://scenes/npcs/wizard.tscn"
const PREVIEW_TEXTURE := preload("res://assets/characters/wizard/wizard_sheet_24x40.png")
# where the wizard preview is drawn
const PREVIEW_RECT := Rect2(-24, -70, 48, 80)

# so two triggers can't play at once
static var _running := false

var _used := false
var _last_spot := Vector2.INF

@onready var _spot: Marker2D = get_node_or_null("WizardSpot")


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(true)
		return
	set_process(false)


func _process(_delta: float) -> void:
	# redraw the preview when WizardSpot moves (editor only)
	if _spot and _spot.position != _last_spot:
		_last_spot = _spot.position
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint() or _spot == null:
		return
	draw_dashed_line(Vector2.ZERO, _spot.position, Color(0.5, 1.0, 0.6, 0.6), 2.0, 6.0)
	var rect := PREVIEW_RECT
	rect.position += _spot.position
	draw_texture_rect_region(PREVIEW_TEXTURE, rect, Rect2(0, 0, 24, 40), Color(1, 1, 1, 0.55))


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if get_node_or_null("WizardSpot") == null:
		warnings.append("Add a Marker2D child named WizardSpot where the wizard should stand.")
	if dialogue_lines.is_empty():
		warnings.append("No dialogue lines: the wizard will appear and leave without talking.")
	return warnings


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or _used or _running:
		return
	for body in get_overlapping_bodies():
		if body is Player and _player_ready(body):
			_play(body)
			return


func _player_ready(p: Player) -> bool:
	if p.in_cutscene or p.dying or p._dead or not p.visible:
		return false
	return p.is_on_floor() or not wait_for_ground


# lock the player, wizard comes in, talks, then leaves
func _play(p: Player) -> void:
	_used = true
	_running = true
	p.begin_cutscene()
	p.set_idle_animation()
	var w := _find_wizard()
	var camera := get_viewport().get_camera_2d()
	var ui := camera.get_node_or_null("UI") as CanvasItem if camera and hide_ui else null
	if ui:
		ui.visible = false

	if w.visible:
		await w.teleport_out()
	w.global_position = _spot.global_position if _spot else global_position
	_face(w, p)
	await w.teleport_in()
	await _wait(pause_before_dialogue)

	if not dialogue_lines.is_empty():
		var pan := 0.0
		if camera_follow:
			var lowest := maxf(p.global_position.y + 34.0, w.global_position.y)
			pan = DialogueBox.camera_pan_to_clear(camera, Vector2(0, lowest))
		await _pan(camera, pan)
		await DialogueBox.create(self).play(dialogue_lines, speaker)
		await _pan(camera, -pan)

	await _wait(pause_after_dialogue)
	await w.teleport_out()
	if ui:
		ui.visible = true
	if is_instance_valid(p):
		p.end_cutscene()
	_running = false
	if not only_once:
		# wait for the player to leave before it can happen again
		while is_instance_valid(p) and overlaps_body(p):
			await get_tree().physics_frame
		_used = false


func _find_wizard() -> Wizard:
	if wizard:
		return wizard
	var level := owner if owner else get_parent()
	var found := _search_wizard(level)
	if found == null:
		found = (load(WIZARD_SCENE_PATH) as PackedScene).instantiate() as Wizard
		found.visible = false
		get_parent().add_child(found)
	wizard = found
	return found


func _search_wizard(node: Node) -> Wizard:
	if node is Wizard:
		return node
	for child in node.get_children():
		var found := _search_wizard(child)
		if found:
			return found
	return null


func _face(w: Wizard, p: Player) -> void:
	match wizard_facing:
		1: w.face("left")
		2: w.face("right")
		3: w.face("front")
		_: w.face("left" if p.global_position.x < w.global_position.x else "right")


func _pan(camera: Camera2D, distance: float) -> void:
	if camera == null or is_zero_approx(distance):
		return
	var tween := create_tween()
	tween.tween_property(camera, "global_position:y", camera.global_position.y + distance, camera_pan_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _wait(seconds: float) -> void:
	if seconds > 0.0:
		await get_tree().create_timer(seconds, false).timeout


func _exit_tree() -> void:
	# if the level changes mid scene let the next trigger work
	if not Engine.is_editor_hint() and _used and _running:
		_running = false
