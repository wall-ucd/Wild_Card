class_name Transformation
extends Node

# Quick transformations (the "Transformation" node in player.tscn).
#
# Using a card runs one quick sequence:
#   1. HOLD_IN   smoke puff, the owl becomes the animal, and the player is held in place for a moment
#   2. ACTIVE    the animal does its ability (jump, dash, glide...) until it's finished
#   3. HOLD_OUT  smoke puff, back to the owl, held in place for a moment
# While held, the player's velocity is saved and given back afterwards, so speed isn't lost.
# The buff animals (cat, snail, mouse) also stay held while they cast, even in mid-air.
# Using another card during a sequence goes straight into the new animal.
#
# Buff auras (cat speed, mouse weaken, snail clock) stay up for as long as the buff is on,
# even after the player has turned back into the owl.
#
# What an animal can't do while you ARE it (jump, move) is set on its animal scene
# (canJump / canMove in the Inspector).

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
const WALL_CLING_NUDGE := 3.0      # move the spider this far toward the wall so its legs touch it

@export var holdTime := 0.15        # how long the player is held in place while the smoke covers the change
@export var spiderTime := 3.0       # how long you stay a spider (to reach a wall and wall jump)
@export var maxFormTime := 6.0      # safety: never stay an animal longer than this

@onready var player: Player = get_parent()

var state := State.IDLE
var form: AnimalAnimator = null     # the animal we're turned into (null = the owl)
var animal: Globals.animal_type     # which animal
var _hold_left := 0.0
var _saved_velocity := Vector2.ZERO
var _active_time := 0.0
var _cat_speed_on := false          # the speed aura belongs to the cat's speed boost


# Buff animals can't move while casting: they're frozen in place (even in mid-air) until the cast ends.
const CAST_IN_PLACE = [Globals.animal_type.CAT, Globals.animal_type.SNAIL, Globals.animal_type.MOUSE]


func is_holding() -> bool:
	return state == State.HOLD_IN or state == State.HOLD_OUT or _casting_in_place()


func _casting_in_place() -> bool:
	return state == State.ACTIVE and animal in CAST_IN_PLACE


func is_cat_speed_on() -> bool:
	return _cat_speed_on


func is_spider() -> bool:
	return state == State.ACTIVE and animal == Globals.animal_type.SPIDER


# Start a transformation (the card has already been checked with Player.can_use_ability).
func start(new_animal: Globals.animal_type) -> void:
	if not ANIMAL_SCENES.has(new_animal):
		return
	if state == State.ACTIVE:
		_stop_ability(animal) # e.g. stop gliding if we switch from the bat
	_hold(true)
	_set_form(new_animal)
	animal = new_animal
	state = State.HOLD_IN


# Back to the owl straight away, no smoke (respawn, level change, portal cutscenes).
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


# Back to the owl with a smoke puff (used when the player dies while transformed).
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
				# buff animals stay frozen for their cast; everyone else gets their velocity back now
				if not animal in CAST_IN_PLACE:
					player.velocity = _saved_velocity
				state = State.ACTIVE
				_active_time = 0.0
				form.playAbility()
				player.perform_ability(animal)
				if animal == Globals.animal_type.CAT:
					_cat_speed_on = true
		State.ACTIVE:
			_active_time += delta
			_update_form(player.velocity, delta)
			if _ability_done() or _active_time >= maxFormTime:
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


# Is the animal's ability finished, so we can turn back?
func _ability_done() -> bool:
	match animal:
		Globals.animal_type.FROG, Globals.animal_type.BUNNY:
			# turn back at the top of the jump (or if we land / hit a ceiling first)
			return _active_time > 0.1 and (player.velocity.y >= 0.0 or player.is_on_floor())
		Globals.animal_type.HEDGEHOG:
			return not player.dashing and not form.isPlayingAbility()
		Globals.animal_type.BAT:
			return not player.gliding
		Globals.animal_type.SPIDER:
			return _active_time >= spiderTime
	# cat, mouse, snail: once their ability animation has played
	return not form.isPlayingAbility()


# Stop the parts of an ability that only make sense while you're that animal.
func _stop_ability(which: Globals.animal_type) -> void:
	if which == Globals.animal_type.BAT and player.gliding:
		player.gliding = false
		player.glideCount = player.GLIDE_DURATION
		player.gravity = player.DEFAULT_GRAVITY


# Freeze the player in place, remembering their velocity (only the first time if holds chain together).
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
	# cat: speed aura while the speed boost lasts
	var speed_aura: BuffAura = player.get_node("SpeedAura")
	if _cat_speed_on and not player.speedBoost:
		_cat_speed_on = false
	if _cat_speed_on and not speed_aura.visible:
		speed_aura.show()
	elif not _cat_speed_on and speed_aura.visible and speed_aura.get_node("Aura").animation != &"end":
		speed_aura.playEnd()

	# mouse: weaken aura while shrunk
	var weaken: BuffAura = player.get_node("WeakenAura")
	if player.shrunk and not weaken.visible:
		weaken.show()
	elif not player.shrunk and weaken.visible and weaken.get_node("Aura").animation != &"end":
		weaken.playEnd()

	# snail: clock above the player while time is slowed, finishing its loop when the slow ends
	var clock: SlowClock = player.get_node("SlowClock")
	if Engine.time_scale < 1.0 and player.speedBoost:
		clock.setProgress(1.0 - player.speedCount / player.SPEED_DURATION)
	elif clock.visible:
		clock.finish()


func _puff_smoke() -> void:
	var smoke := SMOKE_SCENE.instantiate() as TransformationSmoke
	smoke.deleteWhenDone = true
	smoke.position = Vector2(2, 2)
	player.add_child(smoke)
