@tool
class_name TrapArea
extends Area2D

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	hurt_overlapping()


func hurt_overlapping() -> void:
	if not monitoring:
		return
	for body in get_overlapping_bodies():
		TrapArea.hurt(body)


func _on_body_entered(body: Node2D) -> void:
	TrapArea.hurt(body)


static func hurt(body: Node) -> bool:
	var player := body as Player
	if player == null:
		return false
	if not player.dying and not player._dead and not player.in_cutscene:
		player.take_damage()
	return true


static func set_hitbox(shape: CollisionShape2D, on: bool) -> void:
	if shape and shape.disabled == on:
		shape.set_deferred("disabled", not on)
