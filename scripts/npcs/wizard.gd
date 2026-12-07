class_name Wizard
extends Node2D

const TELEPORT_SCENE := preload("res://scenes/fx/verdant_teleport.tscn")
const FADE_IN_FRAME := 3

## Which way the wizard faces.
@export_enum("front", "back", "right", "left") var facing := "front":
	set(value):
		facing = value
		if is_node_ready():
			_play_idle()
## Seconds the wizard takes to fade in or out when teleporting.
@export var teleport_fade_time := 0.45
# teleport sound
@export var teleport_sound: AudioStream = preload("res://audio/level/intro/wizard_teleport.wav")
# teleport sound volume
@export var teleport_volume_db := -4.0

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_play_idle()


func face(direction: String) -> void:
	facing = direction


func _play_idle() -> void:
	sprite.play("idle_" + facing)


func teleport_in(float_down := 0.0, float_time := 0.7) -> void:
	modulate.a = 0.0
	visible = true
	var ground_y := global_position.y
	global_position.y -= float_down
	var fx := _spawn_teleport(Vector2(global_position.x, ground_y))
	await fx.wait_for_frame(FADE_IN_FRAME)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, teleport_fade_time)
	await tween.finished
	if float_down > 0.0:
		tween = create_tween()
		tween.tween_property(self, "global_position:y", ground_y, float_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tween.finished


func teleport_out() -> void:
	_spawn_teleport(global_position)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, teleport_fade_time)
	await tween.finished
	visible = false


func _spawn_teleport(at: Vector2) -> OneShotEffect:
	_play_teleport_sound()
	var fx := TELEPORT_SCENE.instantiate() as OneShotEffect
	get_parent().add_child(fx)
	fx.global_position = at
	return fx


func _play_teleport_sound() -> void:
	if teleport_sound == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = teleport_sound
	player.volume_db = teleport_volume_db
	player.bus = &"Sound Effects"
	get_parent().add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
