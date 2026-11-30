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
var _last_teleported_position:Vector2 = Vector2(0, 0)
var previous_frame_position:Vector2
signal died_and_respawned
signal setAbilityUsability(type : Globals.animal_type, val : bool)
signal addEffect(type : Globals.animal_type)
signal removeEffect(type : Globals.animal_type)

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


func take_damage():
	# This just oofs the player.
	$TakeDamageSound.pitch_scale = randf_range(0.65, 1.2)
	$TakeDamageSound.play(0.7)
	_dead = true
	
func enter_shrink_zone():
	inShrinkDeathZone = true

func exit_shrink_zone():
	inShrinkDeathZone = false

func use_ability(animal : Globals.animal_type):
	if(animal == Globals.animal_type.BUNNY):
		ability1.execute(self)
	if(animal == Globals.animal_type.HEDGEHOG):
		ability2.execute(self)
		setAbilityUsability.emit(Globals.animal_type.HEDGEHOG, false)
	if(animal == Globals.animal_type.BAT):
		ability3.execute(self)
		setAbilityUsability.emit(Globals.animal_type.BAT, false)
	if(animal == Globals.animal_type.CAT):
		ability4.execute(self)
		setAbilityUsability.emit(Globals.animal_type.CAT, false)
	if(animal == Globals.animal_type.FROG):
		ability5.execute(self)
		setAbilityUsability.emit(Globals.animal_type.FROG, false)
	

	if(animal == Globals.animal_type.MOUSE):
		ability7.execute(self)
	
	if(animal == Globals.animal_type.SNAIL):
		ability8.execute(self)
	#if(animal == Globals.animal_type.MOUSE):
	#	ability0.execute(self)
	if(animal == Globals.animal_type.AXOLOTL):
		ability0.execute(self)
	
	# Add effect
	addEffect.emit(animal)

func _physics_process(delta: float):
	if _dead:
		# Teleport back to last teleported position
		# or where the player started.
		teleport_to_spawn(_last_teleported_position)
		GlobalVariables.playerDieCount += 1
		emit_signal("died_and_respawned")
		_dead = false
		return
	
	# Detect a teleport and save it.
	if ((self.global_position - previous_frame_position).length() * delta > 4):
		_last_teleported_position = self.global_position
		print((self.global_position - previous_frame_position).length() * delta)
	previous_frame_position = self.global_position

	var move_input = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		
	if Input.is_action_just_pressed("jump"):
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
			setAbilityUsability.emit(Globals.animal_type.FROG, true)
			removeEffect.emit(Globals.animal_type.FROG)
			jump_velocity = DEFAULT_JUMP_VELOCITY
			jumpCount = JUMP_DURATION
	
	if speedBoost:
		speedCount -= delta
		if speedCount <= 0:
			speedBoost = false
			setAbilityUsability.emit(Globals.animal_type.CAT, true)
			removeEffect.emit(Globals.animal_type.CAT)
			movement_speed = DEFAULT_MOVE_VELOCITY
			speedCount = SPEED_DURATION
			Engine.time_scale = 1.0
	
	if gliding:
		glideCount -= delta
		if glideCount <= 0 || is_on_floor():
			gliding = false
			setAbilityUsability.emit(Globals.animal_type.BAT, true)
			removeEffect.emit(Globals.animal_type.BAT)
			glideCount = GLIDE_DURATION
			gravity = DEFAULT_GRAVITY
	
	if dashing:
		dashCount -= delta
		if dashCount <= 0:
			dashing = false
			setAbilityUsability.emit(Globals.animal_type.HEDGEHOG, true)
			removeEffect.emit(Globals.animal_type.HEDGEHOG)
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
	
	# Extra ability signaling
	setAbilityUsability.emit(Globals.animal_type.BUNNY, !is_on_floor() && !gliding)
	setAbilityUsability.emit(Globals.animal_type.BAT, !is_on_floor())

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
