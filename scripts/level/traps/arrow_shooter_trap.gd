class_name ArrowShooterTrap
extends Node2D

const ARROW_SCENE := preload("res://scenes/traps/arrow_projectile.tscn")
const FIRE_FRAME := 1

## Seconds between shots.
@export var fire_interval := 2.0
## Extra wait before the first shot. Give shooters next to each other different delays.
@export var start_delay := 0.0
## How fast the arrow flies (pixels per second).
@export var arrow_speed := 450.0
## The arrow is removed after flying this far, even if it never hits anything.
@export var max_distance := 3000.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var muzzle: Marker2D = $Muzzle

var _timer := 0.0


func _ready() -> void:
	_timer = fire_interval + start_delay
	sprite.play("idle")
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = fire_interval
		sprite.play("fire")


func _on_frame_changed() -> void:
	if sprite.animation == &"fire" and sprite.frame == FIRE_FRAME:
		shoot()


func _on_animation_finished() -> void:
	if sprite.animation == &"fire":
		sprite.play("idle")


func shoot() -> ArrowProjectile:
	var arrow := ARROW_SCENE.instantiate() as ArrowProjectile
	arrow.speed = arrow_speed
	arrow.max_distance = max_distance
	arrow.direction = global_transform.y.normalized()
	var parent := get_parent() if get_parent() else self
	parent.add_child(arrow)
	arrow.global_position = muzzle.global_position
	arrow.global_rotation = global_rotation
	return arrow
