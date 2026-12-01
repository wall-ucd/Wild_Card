class_name Transformation
extends Node

enum State { IDLE, HOLD_IN, ACTIVE, HOLD_OUT }

const ANIMAL_SCENES = {
	Globals.animal_type.FROG: preload("res://scenes/animals/frog.tscn"),
	Globals.animal_type.CAT: preload("res://scenes/animals/cat.tscn"),
	Globals.animal_type.HEDGEHOG: preload("res://scenes/animals/hedgehog.tscn"),
	Globals.animal_type.BUNNY: preload("res://scenes/animals/bunny.tscn"),
	Globals.animal_type.SNAIL: preload("res://scenes/animals/snail.tscn"),
	Globals.animal_type.MOUSE: preload("res://scenes/animals/mouse.tscn"),
	Globals.animal_type.BAT: preload("res://scenes/animals/bat.tscn"),
	Globals.animal_type.SPIDER: preload("res://scenes/animals/spider.tscn"),
}
const SMOKE_SCENE = preload("res://scenes/fx/transformation_smoke.tscn")
const FORM_FEET := Vector2(2, 34) # bottom of the player's hitbox; animal scenes stand on their origin
const WALL_CLING_NUDGE := 3.0

@export var holdTime := 0.15
@export var spiderTime := 3.0
#Var for how long you stay the animal after using buff cards
@export var buffFormTime := 2.5     
@export var maxFormTime := 6.0

@onready var player: Player = get_parent()

var state := State.IDLE
var form: AnimalAnimator = null
var animal: Globals.animal_type
var _hold_left := 0.0
var _saved_velocity := Vector2.ZERO
var _active_time := 0.0
var _real_time := 0.0
var _cat_speed_on := false
var _buff_order: Array[int] = []
var _restoring_buff := false

func is_holding() -> bool:
	return state == State.HOLD_IN or state == State.HOLD_OUT


func is_cat_speed_on() -> bool:
	return _cat_speed_on


func is_spider() -> bool:
	return state == State.ACTIVE and animal == Globals.animal_type.SPIDER


func start(new_animal: Globals.animal_type) -> void:
	if not ANIMAL_SCENES.has(new_animal):
		return
	if state == State.ACTIVE:
		if not (animal in Player.LASTING_BUFFS and player.buff_active(animal)):
			_stop_ability(animal)
	_restoring_buff = false
	_hold(true)
	_set_form(new_animal)
	animal = new_animal
	state = State.HOLD_IN


func reset() -> void:
	if state == State.ACTIVE:
		_stop_ability(animal)
	if is_holding():
		player.velocity = Vector2.ZERO
	state = State.IDLE
	_set_form(null, false)
	_cat_speed_on = false
	player.get_node("SpeedAura").hide()
	player.get_node("WeakenAura").hide()
	player.get_node("SlowClock").hideNow()
	_buff_order.clear()
	_restoring_buff = false


func reset_with_smoke() -> void:
	if form != null:
		_puff_smoke()
	reset()


func _physics_process(delta: float) -> void:
	if player.in_cutscene or player.dying:
		return
	match state:
		State.HOLD_IN:
			_update_form(Vector2.ZERO, delta)
			_hold_left -= delta
			if _hold_left <= 0.0:
				player.velocity = _saved_velocity
				state = State.ACTIVE
				_active_time = 0.0
				_real_time = 0.0
				
				if not _restoring_buff:
					form.playAbility()
					player.perform_ability(animal)
					if animal == Globals.animal_type.CAT:
						_cat_speed_on = true
					if animal in Player.LASTING_BUFFS:
						_remember_buff(animal)
				_restoring_buff = false
		State.ACTIVE:
			_active_time += delta
			_real_time += delta / Engine.time_scale
			_update_form(player.velocity, delta)
			if _ability_done() or _active_time >= maxFormTime:
				var previous_animal = animal
				var latest_buff = _get_latest_active_buff()
				if latest_buff != null and latest_buff != previous_animal:
					_stop_ability(previous_animal)
					_hold(true)
					_set_form(latest_buff)
					animal = latest_buff
					_restoring_buff = true
					state = State.HOLD_IN
				else:
					_stop_ability(animal)
					_hold(false)
					_set_form(null)
					state = State.HOLD_OUT
		State.HOLD_OUT:
			_hold_left -= delta
			if _hold_left <= 0.0:
				player.velocity = _saved_velocity
				state = State.IDLE
	_update_auras()


func _ability_done() -> bool:
	match animal:
		Globals.animal_type.FROG, Globals.animal_type.BUNNY:
			return _active_time > 0.1 and (player.velocity.y >= 0.0 or player.is_on_floor())
		Globals.animal_type.HEDGEHOG:
			return not player.dashing and not form.isPlayingAbility()
		Globals.animal_type.BAT:
			return not player.gliding
		Globals.animal_type.SPIDER:
			return _active_time >= spiderTime
		Globals.animal_type.CAT:
			return not player.speedBoost
		Globals.animal_type.MOUSE:
			return not player.shrunk
		Globals.animal_type.SNAIL:
			return not player.slowTime
	return not form.isPlayingAbility()


func _stop_ability(which: Globals.animal_type) -> void:
	if which == Globals.animal_type.BAT and player.gliding:
		player.gliding = false
		player.glideCount = player.GLIDE_DURATION
		player.gravity = player.DEFAULT_GRAVITY


func _hold(entering: bool) -> void:
	if not is_holding():
		_saved_velocity = player.velocity
	player.velocity = Vector2.ZERO
	_hold_left = holdTime
	_puff_smoke()


func _set_form(new_animal, smoke := true) -> void:
	if form:
		form.queue_free()
		form = null
	if new_animal == null:
		player.sprite.visible = true
		return
	form = ANIMAL_SCENES[new_animal].instantiate() as AnimalAnimator
	form.position = FORM_FEET
	player.add_child(form)
	form.faceLeft(player.facing == Character.Facing.LEFT)
	player.sprite.visible = false


func _update_form(velocity: Vector2, delta: float) -> void:
	if form == null:
		return
	form.faceLeft(player.facing == Character.Facing.LEFT)
	var on_wall: bool = is_spider() and player.is_on_wall_only()
	form.position.x = FORM_FEET.x - player.get_wall_normal().x * WALL_CLING_NUDGE if on_wall else FORM_FEET.x
	form.updateAnimation(velocity, player.is_on_floor(), delta, on_wall)


func _update_auras() -> void:
	var speed_aura: BuffAura = player.get_node("SpeedAura")
	if _cat_speed_on and not player.speedBoost:
		_cat_speed_on = false
	if _cat_speed_on and not speed_aura.visible:
		speed_aura.show()
	elif not _cat_speed_on and speed_aura.visible and speed_aura.get_node("Aura").animation != &"end":
		speed_aura.playEnd()

	var weaken: BuffAura = player.get_node("WeakenAura")
	if player.shrunk and not weaken.visible:
		weaken.show()
	elif not player.shrunk and weaken.visible and weaken.get_node("Aura").animation != &"end":
		weaken.playEnd()

	var clock: SlowClock = player.get_node("SlowClock")
	if player.slowTime:
		clock.setProgress(1.0 - player.slowCount / player.SLOW_DURATION)
	elif clock.visible:
		clock.finish()


func _puff_smoke() -> void:
	var smoke := SMOKE_SCENE.instantiate() as TransformationSmoke
	smoke.deleteWhenDone = true
	smoke.position = Vector2(2, 2)
	player.add_child(smoke)

func _remember_buff(which: Globals.animal_type) -> void:
	_buff_order.erase(which)
	_buff_order.append(which)


func _get_latest_active_buff():
	for i in range(_buff_order.size() - 1, -1, -1):
		var buff = _buff_order[i]
		if player.buff_active(buff):
			return buff
	return null
