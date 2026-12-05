class_name RuneKey
extends Area2D

enum State { HOME, FOLLOWING, DEPOSITING, DEPOSITED }

## Which of the 12 arcane runes this key is (0 - 11). -1 = pick one at random.
@export_range(-1, 11) var glyph := -1
## Seconds it stays solid between shimmers.
@export var solid_time := 2.0
## How fast the shimmer plays (frames per second). 7 frames, so 14 = half a second.
@export var shimmer_fps := 14.0

const GLOW_FRAMES := 8
const BOB_HEIGHT := 4.0
const BOB_SPEED := 0.7
const RETURN_TIME := 0.6
const DEPOSIT_TIME := 0.45

@onready var sprite: Sprite2D = $Sprite
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound

var state := State.HOME
var home := Vector2.ZERO
var _t := 0.0
var _anim_t := 0.0
var _solid_for := 0.0
var _tween: Tween


func _ready() -> void:
	add_to_group("rune_keys")
	if glyph < 0:
		glyph = randi() % 12
	home = global_position
	_t = randf() * 10.0
	_solid_for = solid_time
	_anim_t = randf() * solid_time
	body_entered.connect(_on_body_entered)
	_animate(0.0)


func _process(delta: float) -> void:
	_animate(delta)


func _animate(delta: float) -> void:
	_t += delta
	_anim_t += delta
	var shimmer_time := (GLOW_FRAMES - 1) / shimmer_fps
	if _anim_t >= _solid_for + shimmer_time:
		_anim_t -= _solid_for + shimmer_time
		_solid_for = solid_time * randf_range(0.8, 1.2)
	var f := 0
	if _anim_t >= _solid_for:
		f = 1 + mini(int((_anim_t - _solid_for) * shimmer_fps), GLOW_FRAMES - 2)
	sprite.frame = glyph * GLOW_FRAMES + f
	sprite.position.y = round(sin(_t * TAU * BOB_SPEED) * BOB_HEIGHT)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if state != State.HOME or player == null or player.dying or player._dead or player.in_cutscene:
		return
	state = State.FOLLOWING
	set_deferred("monitoring", false)
	pickup_sound.play()
	RuneKeyTrail.get_trail(self, player).add_key(self)


func return_home() -> void:
	state = State.HOME
	_kill_tween()
	var tween := create_tween().set_parallel(true)
	_tween = tween
	tween.tween_property(self, "global_position", home, RETURN_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	modulate.a = 0.35
	tween.tween_property(self, "modulate:a", 1.0, RETURN_TIME)
	await tween.finished
	if state == State.HOME:
		set_deferred("monitoring", true)


func deposit(door: Node2D, target: Vector2, delay: float) -> void:
	state = State.DEPOSITING
	_kill_tween()
	var tween := create_tween()
	_tween = tween
	tween.tween_interval(delay)
	tween.tween_property(self, "global_position", target, DEPOSIT_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "scale", Vector2(0.4, 0.4), DEPOSIT_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished
	if state != State.DEPOSITING:
		return
	state = State.DEPOSITED
	visible = false
	if is_instance_valid(door):
		door.key_arrived(self)


func reset_to_home() -> void:
	_kill_tween()
	visible = true
	scale = Vector2.ONE
	return_home()


func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null
