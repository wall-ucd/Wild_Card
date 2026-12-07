class_name VerdantGlyph
extends Sprite2D

const GLOW_FRAMES := 8

## Which of the 12 verdant runes to show (0 - 11). -1 = pick one at random.
@export_range(-1, 11) var glyph := -1
## Seconds it stays solid between shimmers.
@export var solid_time := 1.6
## How fast the shimmer plays (frames per second).
@export var shimmer_fps := 14.0

var _anim_t := 0.0
var _solid_for := 0.0


func _ready() -> void:
	if glyph < 0:
		glyph = randi() % 12
	_solid_for = solid_time
	_anim_t = randf() * solid_time
	_animate(0.0)


func _process(delta: float) -> void:
	_animate(delta)


func _animate(delta: float) -> void:
	_anim_t += delta
	var shimmer_time := (GLOW_FRAMES - 1) / shimmer_fps
	if _anim_t >= _solid_for + shimmer_time:
		_anim_t -= _solid_for + shimmer_time
		_solid_for = solid_time * randf_range(0.8, 1.2)
	var f := 0
	if _anim_t >= _solid_for:
		f = 1 + mini(int((_anim_t - _solid_for) * shimmer_fps), GLOW_FRAMES - 2)
	frame = glyph * GLOW_FRAMES + f
