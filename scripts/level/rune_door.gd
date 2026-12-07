class_name RuneDoor
extends Area2D

signal level_requested(scene_path: String)
signal unlocked

## Level to go to once the door opens.
@export_file("*.tscn") var next_level := ""
## How many keys open the door. -1 = every rune key in the level.
@export var keys_required := -1
## false (default) = dying resets the level: keys already put in the door (or flying into it) go back
## to where they were placed. true = keys put in the door stay there when the player dies.
@export var keep_keys_on_death := false

const PORTAL_SCENE := preload("res://scenes/portal.tscn")
const KEY_STAGGER := 0.15
const SLOT_GAP := 34.0
const SLOT_EMPTY := Color(0.35, 0.3, 0.45, 0.55)
const UNLOCK_PAUSE := 0.35
const FLASH_TIME := 0.45

# optional: given to the portal so it runs before the player walks in
var before_portal_enter: Callable

@onready var circle: AnimatedSprite2D = $Circle
@onready var slots: Node2D = $Slots
@onready var deposit_sound: AudioStreamPlayer2D = $DepositSound

var deposited := 0
var _slot_sprites: Array[Sprite2D] = []
var _in_door: Array[RuneKey] = []
var _flying: Array[RuneKey] = []
var _unlocking := false
var _deaths := 0
var _player: Player


func _ready() -> void:
	circle.play("idle")
	_deaths = GlobalVariables.playerDieCount
	_setup_slots.call_deferred()


func required() -> int:
	if keys_required >= 0:
		return keys_required
	return get_tree().get_nodes_in_group("rune_keys").size()


func _setup_slots() -> void:
	if not is_inside_tree():
		return  # level was changed before this ran
	for s in _slot_sprites:
		s.queue_free()
	_slot_sprites.clear()
	var template := slots.get_node("Template") as Sprite2D
	template.visible = false
	var count := required()
	for i in count:
		var s := template.duplicate() as Sprite2D
		s.visible = true
		s.position = Vector2((i - (count - 1) / 2.0) * SLOT_GAP, 0)
		s.modulate = SLOT_EMPTY
		slots.add_child(s)
		_slot_sprites.append(s)
	if count == 0:
		_unlock.call_deferred()


func _physics_process(_delta: float) -> void:
	if GlobalVariables.playerDieCount != _deaths:
		_deaths = GlobalVariables.playerDieCount
		if not keep_keys_on_death and not _unlocking:
			_reset_keys()
	if _unlocking:
		return
	for body in get_overlapping_bodies():
		var player := body as Player
		if player == null or player.dying or player._dead or player.in_cutscene:
			continue
		var trail := RuneKeyTrail.find(self)
		if trail == null or trail.keys.is_empty():
			continue
		_player = player
		var keys := trail.take_keys()
		for i in keys.size():
			_flying.append(keys[i])
			keys[i].deposit(self, circle.global_position, i * KEY_STAGGER)


func key_arrived(key: RuneKey) -> void:
	_flying.erase(key)
	if _unlocking:
		return
	_in_door.append(key)
	if deposited < _slot_sprites.size():
		var slot := _slot_sprites[deposited]
		slot.frame = key.glyph * RuneKey.GLOW_FRAMES
		slot.modulate = Color.WHITE
		var tween := create_tween()
		slot.scale = Vector2(1.6, 1.6)
		tween.tween_property(slot, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	deposited += 1
	deposit_sound.pitch_scale = 1.0 + 0.08 * deposited
	deposit_sound.play()
	if deposited >= required():
		_unlock()


func _reset_keys() -> void:
	for key in _in_door + _flying:
		if is_instance_valid(key):
			key.reset_to_home()
	_in_door.clear()
	_flying.clear()
	deposited = 0
	for s in _slot_sprites:
		s.modulate = SLOT_EMPTY


func _unlock() -> void:
	if _unlocking or not is_inside_tree():
		return
	_unlocking = true
	unlocked.emit()
	var player := _player
	if player == null:
		for body in get_tree().root.find_children("*", "CharacterBody2D", true, false):
			if body is Player:
				player = body
				break
	if player:
		player.begin_cutscene()
		player.set_idle_animation()
	await get_tree().create_timer(UNLOCK_PAUSE, false).timeout

	var tween := create_tween().set_parallel(true)
	tween.tween_property(circle, "scale", circle.scale * 1.35, FLASH_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(circle, "modulate", Color(2.5, 2.5, 2.5, 0.0), FLASH_TIME)
	tween.tween_property(slots, "modulate:a", 0.0, FLASH_TIME * 0.6)
	await tween.finished
	circle.visible = false
	slots.visible = false

	var portal := PORTAL_SCENE.instantiate() as Portal
	portal.is_exit = true
	portal.next_level = next_level
	portal.position = position
	portal.level_requested.connect(func(path): level_requested.emit(path))
	portal.before_enter = before_portal_enter
	get_parent().add_child(portal)
	if player:
		portal.play_unlock_sequence(player)
