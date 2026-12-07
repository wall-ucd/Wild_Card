class_name Portal
extends Area2D

# The node's origin is the bottom of the arch (put it on the floor). PlayerAnchor is where the
# player's origin goes when they stand in the middle of the arch.

signal level_requested(scene_path: String)
signal sequence_finished

@export_file("*.tscn") var next_level := ""
@export var is_exit := true

const WALK_IN_TIME := 0.35
const VANISH_TIME := 0.3
const APPEAR_TIME := 0.3
const IDLE_BEFORE_APPEAR := 0.35
const IDLE_AFTER_APPEAR := 0.3
const IDLE_BEFORE_ENTER := 0.35
const PLAYER_HIDDEN_SCALE := Vector2(0.1, 0.1)

# optional: runs before the player walks in (used for the wizard's goodbye)
var before_enter: Callable

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var anchor: Marker2D = $PlayerAnchor

var _triggered := false


func _ready() -> void:
	if is_exit:
		sprite.play("idle")
	else:
		sprite.visible = false


func _physics_process(_delta: float) -> void:
	# Checked every frame (instead of body_entered) so a player who is already standing in the
	# portal when a cutscene ends still triggers it.
	if not is_exit or _triggered or next_level.is_empty():
		return
	for body in get_overlapping_bodies():
		if body is Player and not body.in_cutscene and not body.dying:
			_triggered = true
			_enter_portal(body)
			return


func _enter_portal(player: Player) -> void:
	player.begin_cutscene()
	var tween := create_tween()
	tween.tween_property(player, "global_position", anchor.global_position, WALK_IN_TIME) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	player.set_idle_animation()
	tween = create_tween().set_parallel(true)
	tween.tween_property(player, "scale", PLAYER_HIDDEN_SCALE, VANISH_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(player, "modulate:a", 0.0, VANISH_TIME)
	await tween.finished
	player.visible = false
	await _play_once("close")
	sprite.visible = false
	level_requested.emit(next_level)


func play_spawn_sequence(player: Player) -> void:
	player.begin_cutscene()
	player.set_idle_animation()
	player.visible = false
	player.global_position = anchor.global_position
	sprite.visible = true
	await _play_once("open")
	sprite.play("idle")
	await get_tree().create_timer(IDLE_BEFORE_APPEAR, false).timeout
	player.global_position = anchor.global_position
	player.scale = PLAYER_HIDDEN_SCALE
	player.modulate.a = 0.0
	player.visible = true
	var tween := create_tween().set_parallel(true)
	tween.tween_property(player, "scale", Vector2.ONE, APPEAR_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(player, "modulate:a", 1.0, APPEAR_TIME)
	await tween.finished
	await get_tree().create_timer(IDLE_AFTER_APPEAR, false).timeout
	player.end_cutscene()
	await _play_once("close")
	sprite.visible = false
	sequence_finished.emit()
	queue_free()


func play_unlock_sequence(player: Player) -> void:
	_triggered = true
	player.begin_cutscene()
	player.set_idle_animation()
	sprite.visible = true
	await _play_once("open")
	sprite.play("idle")
	await get_tree().create_timer(IDLE_BEFORE_ENTER, false).timeout
	if before_enter.is_valid():
		await before_enter.call(player)
	_enter_portal(player)


func _play_once(animation_name: StringName) -> void:
	sprite.play(animation_name)
	await sprite.animation_finished
