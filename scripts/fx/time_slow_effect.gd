extends CanvasLayer

@export var activation_time := 0.45
@export var expiration_time := 0.45

@export_group("Sounds")
@export var activation_sound: AudioStream
@export var expiration_sound: AudioStream
@export var expiration_sound_lead_time := 1.31
@export var sound_volume_db := -6.0

@export var player: Player
@onready var overlay: ColorRect = $Overlay
@onready var sound: AudioStreamPlayer = $Sound

var shader_material: ShaderMaterial
var _active := false
var _tween: Tween
var _resume_sound_played := false
var _ending_started := false

func _ready() -> void:
	if player == null and get_parent() != null:
		player = get_parent().get_node_or_null("Player") as Player
	shader_material = overlay.material as ShaderMaterial
	sound.volume_db = sound_volume_db
	overlay.hide()


func _process(_delta: float) -> void:
	if player == null or shader_material == null:
		return

	if player.dying or player._dead or player.in_cutscene:
		if _active or overlay.visible or _tween != null:
			_reset_effect()
		return

	if player.slowTime and not _active:
		_active = true
		_ending_started = false
		_activate()

	elif not player.slowTime and _active:
		_active = false

		if not _ending_started:
			_deactivate()

	if player.slowTime:
		var remaining_time := player.slowCount / maxf(Engine.time_scale, 0.001)

		if not _resume_sound_played and expiration_sound != null:
			if remaining_time <= expiration_sound_lead_time:
				_resume_sound_played = true
				_play_sound(expiration_sound)

		if not _ending_started and remaining_time <= expiration_time:
			_ending_started = true
			_deactivate()


func _update_center() -> void:
	var screen_size := get_viewport().get_visible_rect().size
	if screen_size.x <= 0.0 or screen_size.y <= 0.0:
		return
	var screen_position := player.get_global_transform_with_canvas().origin
	var center := screen_position / screen_size
	var aspect := screen_size.x / screen_size.y

	center.y = (center.y - 0.5) * aspect + 0.5

	shader_material.set_shader_parameter("center", center)
	shader_material.set_shader_parameter(
		"max_radius",
		Vector2(1.0, aspect).length() + 0.2
	)


func _activate() -> void:
	_resume_sound_played = false

	if _tween:
		_tween.kill()

	_update_center()
	overlay.show()
	_play_sound(activation_sound)

	shader_material.set_shader_parameter("progress", 0.0)

	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(
		shader_material,
		"shader_parameter/progress",
		1.0,
		activation_time
	)


func _deactivate() -> void:
	if _tween:
		_tween.kill()

	_update_center()

	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(
		shader_material,
		"shader_parameter/progress",
		0.0,
		expiration_time
	)

	_tween.tween_callback(overlay.hide)


func _reset_effect() -> void:
	if _tween:
		_tween.kill()
		_tween = null

	_active = false
	_ending_started = false
	_resume_sound_played = false
	if shader_material != null:
		shader_material.set_shader_parameter("progress", 0.0)

	overlay.hide()
	sound.stop()


func _play_sound(stream: AudioStream) -> void:
	if stream == null:
		return

	sound.stream = stream
	sound.play()
