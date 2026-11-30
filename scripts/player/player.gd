class_name Player
extends Character

#Defaults
var DASH_DURATION:float = 0.15
var GLIDE_DURATION:float = 2
var SPEED_DURATION:float = 2
var JUMP_DURATION:float = 2
var WALL_JUMP_BOUNCE_DURATION:float = 0.2
var SHRINK_DURATION:float = 5

#make true to enable ability use on key press
@export var ABILITY_DEBUG:bool = false

#Variables to assist with abilities
var dashing:bool = false
var dashCount:float = DASH_DURATION
var gliding:bool = false
var glideCount:float = GLIDE_DURATION
var speedBoost:bool = false
var speedCount:float = SPEED_DURATION
var jumpBoost:bool = false
var jumpCount:float = JUMP_DURATION
var wallJumping:bool = false
var wallCount:float = WALL_JUMP_BOUNCE_DURATION
var shrunk:bool = false
var shrunkCount:float = SHRINK_DURATION
var inShrinkDeathZone:bool = false

var _dead:bool = false
# Playing the death animation: frozen until it finishes, then back to the checkpoint.
var dying:bool = false
const DEATH_ANIM_SPEED := 1.4   # play the death animation a bit faster than written (0.8s -> ~0.57s)
const DEATH_UNTRANSFORM_TIME := 0.15 # when transformed: smoke back into the owl first, then die
# True while a portal cutscene is moving the player: no input, physics or abilities.
var in_cutscene:bool = false
var _last_teleported_position:Vector2 = Vector2(0, 0)
var previous_frame_position:Vector2
signal died_and_respawned
# UI: which cards can be used right now (tints the rest red), and the timer rings for lasting buffs
signal setAbilityUsability(type : Globals.animal_type, val : bool)
signal addEffect(type : Globals.animal_type)
signal removeEffect(type : Globals.animal_type)
# buffs that last a while and get a timer ring (and can't be used again until they end)
const LASTING_BUFFS = [Globals.animal_type.CAT, Globals.animal_type.MOUSE, Globals.animal_type.SNAIL, Globals.animal_type.BAT]
var _effects_on := {}

@onready var animation_tree: AnimationTree = $AnimationTree

var ability0:Command #teleport
var ability1:Command #double jump
var ability2:Command #dash
var ability3:Command #glide
var ability4:Command #speed boost
var ability5:Command #jump boost
var ability6:Command #wall jump
var ability7:Command #shrink
var ability8:Command #Slowdown speed up

# ---- Transformations ----
# The quick transform sequence lives on the Transformation node (scripts/player/transformation.gd).
const FROG_JUMP_MULTIPLIER := 1.5  # frog high jump = normal jump x this
const SPIDER_WALL_SLIDE := 60.0    # max fall speed while the spider clings to a wall

@onready var transformation: Transformation = $Transformation
# the animal we're turned into right now (null = the owl)
var form: AnimalAnimator:
	get: return transformation.form if transformation else null

func teleport_to_spawn(spawn_position: Vector2) -> void:
	# Set the checkpoint explicitly, including short-distance level transitions.
	global_position = spawn_position
	_last_teleported_position = spawn_position
	previous_frame_position = spawn_position
	velocity = Vector2.ZERO
	movement_speed = DEFAULT_MOVE_VELOCITY
	jump_velocity = DEFAULT_JUMP_VELOCITY
	change_facing(Facing.RIGHT)
	sprite.flip_h = false
	dashing = false
	dashCount = DASH_DURATION
	gliding = false
	glideCount = GLIDE_DURATION
	jumpBoost = false
	jumpCount = JUMP_DURATION
	speedBoost = false
	speedCount = SPEED_DURATION
	gravity = DEFAULT_GRAVITY
	wallJumping = false
	wallCount = WALL_JUMP_BOUNCE_DURATION
	shrunk = false
	shrunkCount = SHRINK_DURATION
	scale = Vector2(1, 1)
	Engine.time_scale = 1.0
	_effects_on.clear()
	if transformation:
		transformation.reset()


func begin_cutscene() -> void:
	in_cutscene = true
	velocity = Vector2.ZERO
	transformation.reset() # portals always show the owl


func end_cutscene() -> void:
	in_cutscene = false
	scale = Vector2(1, 1)
	modulate.a = 1.0
	visible = true
	velocity = Vector2.ZERO
	# don't mistake the cutscene's movement for a teleport
	previous_frame_position = global_position


# Show the idle animation (used by portal cutscenes, where physics isn't updating the animation).
func set_idle_animation() -> void:
	animation_tree["parameters/conditions/idle"] = true
	animation_tree["parameters/conditions/moving"] = false
	animation_tree["parameters/conditions/jumping"] = false
	animation_tree["parameters/conditions/on_floor"] = true


func take_damage():
	if dying:
		return
	# This just oofs the player.
	$TakeDamageSound.pitch_scale = randf_range(0.65, 1.2)
	$TakeDamageSound.play(0.7)
	_dead = true
	
func enter_shrink_zone():
	inShrinkDeathZone = true

func exit_shrink_zone():
	inShrinkDeathZone = false

# Can this card be used right now? (The card isn't used up if not.)
func can_use_ability(animal: Globals.animal_type) -> bool:
	if in_cutscene or _dead or dying:
		return false
	if transformation.state != Transformation.State.IDLE and transformation.animal == animal:
		return false              # already turning into / being this animal
	if animal in LASTING_BUFFS and buff_active(animal):
		return false              # can't use a buff again while it's still going
	match animal:
		Globals.animal_type.FROG:
			return is_on_floor()      # high jump needs the ground
		Globals.animal_type.BAT:
			return not is_on_floor()  # gliding needs to be in the air
	return true


# Is this animal's lasting buff on right now?
func buff_active(animal: Globals.animal_type) -> bool:
	match animal:
		Globals.animal_type.CAT:
			return transformation.is_cat_speed_on()
		Globals.animal_type.MOUSE:
			return shrunk
		Globals.animal_type.SNAIL:
			return Engine.time_scale < 1.0 and speedBoost
		Globals.animal_type.BAT:
			return gliding
	return false


# Tell the UI which cards can be used, and start/stop the buff timer rings.
func _update_card_ui() -> void:
	for animal in Globals.animal_type.values():
		setAbilityUsability.emit(animal, can_use_ability(animal))
	for animal in LASTING_BUFFS:
		var on := buff_active(animal)
		if on != _effects_on.get(animal, false):
			_effects_on[animal] = on
			if on:
				addEffect.emit(animal)
			else:
				removeEffect.emit(animal)


# Using a card: turn into the animal (Transformation), which then calls perform_ability().
func use_ability(animal : Globals.animal_type):
	if not can_use_ability(animal):
		return
	if animal == Globals.animal_type.AXOLOTL:
		ability0.execute(self) # not reworked yet: plain teleport, no transformation
		return
	transformation.start(animal)


# The ability itself, done once the animal has appeared.
func perform_ability(animal: Globals.animal_type) -> void:
	match animal:
		Globals.animal_type.FROG:
			velocity.y = DEFAULT_JUMP_VELOCITY * FROG_JUMP_MULTIPLIER # high jump
		Globals.animal_type.BUNNY:
			velocity.y = DEFAULT_JUMP_VELOCITY # extra jump, on the ground or in the air
		Globals.animal_type.HEDGEHOG:
			ability2.execute(self) # dash
		Globals.animal_type.BAT:
			ability3.execute(self) # glide
		Globals.animal_type.CAT:
			ability4.execute(self) # speed boost
		Globals.animal_type.MOUSE:
			var was_on_floor := is_on_floor()
			var feet_before := scale.y * 34.0
			ability7.execute(self) # shrink
			if was_on_floor:
				# shrinking pulls the hitbox in around its middle: keep the feet on the ground
				global_position.y += feet_before - scale.y * 34.0
		Globals.animal_type.SNAIL:
			ability8.execute(self) # slow time
		Globals.animal_type.SPIDER:
			pass # while you're the spider: cling to walls and press jump on a wall to wall jump

func _physics_process(delta: float):
	_update_card_ui()
	if in_cutscene:
		return
	if dying:
		return # frozen while the death animation plays
	if _dead:
		_dead = false
		_play_death()
		return
	# held in place for a moment while transforming (the Transformation node gives velocity back)
	if transformation.is_holding():
		return
	
	# Detect a teleport and save it.
	if ((self.global_position - previous_frame_position).length() * delta > 4):
		_last_teleported_position = self.global_position
		print((self.global_position - previous_frame_position).length() * delta)
	previous_frame_position = self.global_position

	var move_input = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if form and not form.canMove:
		move_input = 0

	if Input.is_action_just_pressed("jump"):
		if transformation.is_spider() and is_on_wall_only():
			# face the wall so the wall jump pushes away from it
			change_facing(Facing.RIGHT if get_wall_normal().x < 0 else Facing.LEFT)
			ability6.execute(self)
		elif form == null or form.canJump:
			up_cmd.execute(self)
	
	if ABILITY_DEBUG:
		#Ability activations. Only works when ABILITY_DEBUG is true, otherwise handled through cards.
		if Input.is_action_just_pressed("ability0"):
			ability0.execute(self)
		if Input.is_action_just_pressed("ability1"):
			ability1.execute(self)
		if Input.is_action_just_pressed("ability2"):
			ability2.execute(self)
		if Input.is_action_just_pressed("ability3"):
			ability3.execute(self)
		if Input.is_action_just_pressed("ability4"):
			ability4.execute(self)
		if Input.is_action_just_pressed("ability5"):
			ability5.execute(self)
		if Input.is_action_just_pressed("ability6"):
			ability6.execute(self)
		if Input.is_action_just_pressed("ability7"):
			ability7.execute(self)
	
	if shrunk:
		shrunkCount -= delta
		if shrunkCount <= 0:
			if inShrinkDeathZone:
				_dead = true
			shrunk = false
			scale = Vector2(1, 1)
			shrunkCount = SHRINK_DURATION
	
	if jumpBoost:
		jumpCount -= delta
		if jumpCount <= 0:
			jumpBoost = false
			jump_velocity = DEFAULT_JUMP_VELOCITY
			jumpCount = JUMP_DURATION
	
	if speedBoost:
		speedCount -= delta
		if speedCount <= 0:
			speedBoost = false
			movement_speed = DEFAULT_MOVE_VELOCITY
			speedCount = SPEED_DURATION
			Engine.time_scale = 1.0
	
	if gliding:
		glideCount -= delta
		if glideCount <= 0 || is_on_floor():
			gliding = false
			glideCount = GLIDE_DURATION
			gravity = DEFAULT_GRAVITY
	
	if dashing:
		dashCount -= delta
		if dashCount <= 0:
			dashing = false
			dashCount = DASH_DURATION
	elif wallJumping:
		wallCount -= delta
		if wallCount <= 0:
			wallJumping = false
			wallCount = WALL_JUMP_BOUNCE_DURATION
	else:
		if move_input > 0.1:
			right_cmd.execute(self)
		elif move_input < -0.1:
			left_cmd.execute(self)
		else:
			idle.execute(self)

	super(delta)
	_manage_animation_tree_state()


func _ready():
	super()
	_last_teleported_position = self.global_position
	animation_tree.active = true
	previous_frame_position = self.global_position
	bind_player_input_commands()

func bind_player_input_commands():
	right_cmd = MoveRightCommand.new()
	left_cmd = MoveLeftCommand.new()
	up_cmd = JumpCommand.new()
	idle = IdleCommand.new()
	#abilities
	ability0 = TeleportCommand.new()
	ability1 = DoubleJumpCommand.new()
	ability2 = DashCommand.new()
	ability3 = GlideCommand.new()
	ability4 = SpeedBoostCommand.new()
	ability5 = JumpBoostCommand.new()
	ability6 = WallJumpCommand.new()
	ability7 = ShrinkCommand.new()
	ability8 = SlowDownSpeedUpCommand.new()

# Death: (turn back into the owl if transformed), play the death animation, then
# teleport back to the last teleported position (or where the player started).
func _play_death() -> void:
	dying = true
	velocity = Vector2.ZERO
	if form != null:
		transformation.reset_with_smoke()
		await get_tree().create_timer(DEATH_UNTRANSFORM_TIME, false).timeout
	animation_tree.active = false
	animation_player.speed_scale = DEATH_ANIM_SPEED
	animation_player.play("death")
	await animation_player.animation_finished
	animation_player.speed_scale = 1.0
	animation_tree.active = true
	dying = false
	teleport_to_spawn(_last_teleported_position)
	set_idle_animation()
	GlobalVariables.playerDieCount += 1
	emit_signal("died_and_respawned")


func unbind_player_input_commands():
	right_cmd = IdleCommand.new()
	left_cmd = IdleCommand.new()
	up_cmd = IdleCommand.new()
	idle = IdleCommand.new()
	#abilities
	ability0 = IdleCommand.new()
	ability1 = IdleCommand.new()
	ability2 = IdleCommand.new()
	ability3 = IdleCommand.new()
	ability4 = IdleCommand.new()
	ability5 = IdleCommand.new()
	ability6 = IdleCommand.new()
	ability7 = IdleCommand.new()


# Logic to support the state machine in the AnimationTree (idle <-> walk, jump on leaving the floor).
func _manage_animation_tree_state() -> void:
	if not is_zero_approx(velocity.x):
		animation_tree["parameters/conditions/idle"] = false
		animation_tree["parameters/conditions/moving"] = true
	else:
		animation_tree["parameters/conditions/idle"] = true
		animation_tree["parameters/conditions/moving"] = false

	if is_on_floor():
		animation_tree["parameters/conditions/jumping"] = false
		animation_tree["parameters/conditions/on_floor"] = true
	else:
		animation_tree["parameters/conditions/jumping"] = true
		animation_tree["parameters/conditions/on_floor"] = false


func _apply_gravity(delta: float) -> void:
	if dashing:
		velocity.y = 0
		return

	super._apply_gravity(delta)
	# the spider clings to walls: slide down slowly instead of falling
	if transformation.is_spider() and is_on_wall_only() and velocity.y > SPIDER_WALL_SLIDE:
		velocity.y = SPIDER_WALL_SLIDE
