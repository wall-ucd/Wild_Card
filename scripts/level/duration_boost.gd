class_name DurationBoost
extends Area2D

## How much longer the next cat, mouse, snail or spider transformation lasts (1.5 = 50% longer).
@export var duration_multiplier := 1.5
## Seconds the player has to transform after picking it up, or the boost is lost.
@export var window := 5.0

const BOB_HEIGHT := 4.0
const BOB_SPEED := 0.6
const POP_TIME := 0.25
const RESPAWN_TIME := 0.35

@onready var visual: Node2D = $Visual
@onready var pickup_sound: AudioStreamPlayer2D = $PickupSound

var used := false
var _t := 0.0
var _deaths := 0


func _ready() -> void:
	_t = randf() * 10.0
	_deaths = GlobalVariables.playerDieCount
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if GlobalVariables.playerDieCount != _deaths:
		_deaths = GlobalVariables.playerDieCount
		if used:
			_respawn()
	_t += delta
	visual.position.y = round(sin(_t * TAU * BOB_SPEED) * BOB_HEIGHT)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if used or player == null or player.dying or player._dead or player.in_cutscene:
		return
	used = true
	set_deferred("monitoring", false)
	player.give_duration_boost(duration_multiplier, window)
	pickup_sound.play()
	var tween := create_tween().set_parallel(true)
	tween.tween_property(visual, "scale", Vector2(1.6, 1.6), POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(visual, "modulate:a", 0.0, POP_TIME)


func _respawn() -> void:
	used = false
	visual.scale = Vector2(0.6, 0.6)
	visual.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(visual, "scale", Vector2.ONE, RESPAWN_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(visual, "modulate:a", 1.0, RESPAWN_TIME)
	set_deferred("monitoring", true)
