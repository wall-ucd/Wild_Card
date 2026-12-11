extends Node2D

const TRANSITION_TIME := 0.35
const SEGMENTS := [
	{"name":"Frog", "animal": Globals.animal_type.FROG, "max_time": 4.8},
	{"name":"Cat", "animal": Globals.animal_type.CAT, "max_time": 4.2},
	{"name":"Bunny", "animal": Globals.animal_type.BUNNY, "max_time": 5.2},
	{"name":"Hedgehog", "animal": Globals.animal_type.HEDGEHOG, "max_time": 4.6},
	{"name":"Mouse", "animal": Globals.animal_type.MOUSE, "max_time": 5.0},
	{"name":"Snail", "animal": Globals.animal_type.SNAIL, "max_time": 5.0},
	{"name":"Bat", "animal": Globals.animal_type.BAT, "max_time": 5.4},
	{"name":"Spider", "animal": Globals.animal_type.SPIDER, "max_time": 6.0},
]

@onready var camera: Camera2D = $World/Camera2D
@onready var player: Player = $World/Player
@onready var segments_root: Node2D = $World/Segments

var _started := false
var _segment_index := -1
var _segment_time := 0.0
var _transition_time := 0.0
var _transitioning := false
var _jumped := false
var _ability_used := false
var _wall_jump_cooldown := 0.0


func _ready() -> void:
	visible = false
	set_process(false)
	set_physics_process(false)
	player.visible = false
	player.HOTKEYS_FREE = true
	player.ABILITY_DEBUG = false
	player.hasCardCheck = func(_animal): return true
	player.set_hotkey_mode(false)


func start() -> void:
	if _started:
		return
	_started = true
	visible = true
	set_process(true)
	set_physics_process(true)
	_goto_segment(0)


func _process(delta: float) -> void:
	if not _started:
		return
	if _transitioning:
		_transition_time -= delta
		if _transition_time <= 0.0:
			_transitioning = false
			if _segment_index + 1 < SEGMENTS.size():
				_goto_segment(_segment_index + 1)
			else:
				set_process(false)
				set_physics_process(false)


func _physics_process(delta: float) -> void:
	if not _started or _transitioning:
		return
	_segment_time += delta
	_wall_jump_cooldown = maxf(0.0, _wall_jump_cooldown - delta)

	match _current_name():
		"Frog":
			_update_frog()
		"Cat":
			_update_cat()
		"Bunny":
			_update_bunny()
		"Hedgehog":
			_update_hedgehog()
		"Mouse":
			_update_mouse()
		"Snail":
			_update_snail()
		"Bat":
			_update_bat()
		"Spider":
			_update_spider()

	if _segment_finished() or _segment_time >= _current_data()["max_time"]:
		_begin_transition()


func _goto_segment(index: int) -> void:
	_segment_index = index
	_segment_time = 0.0
	_transitioning = false
	_jumped = false
	_ability_used = false
	_wall_jump_cooldown = 0.0
	var segment := _current_segment()
	camera.global_position = segment.get_node("CameraMarker").global_position
	player.teleport_to_spawn(segment.get_node("Spawn").global_position)
	player.visible = true
	player.transformation.reset()
	player.set_idle_animation()


func _begin_transition() -> void:
	_transitioning = true
	_transition_time = TRANSITION_TIME
	player.idle.execute(player)
	player.velocity = Vector2.ZERO


func _current_segment() -> Node2D:
	return segments_root.get_node(_current_name()) as Node2D


func _current_name() -> String:
	return SEGMENTS[_segment_index]["name"]


func _current_data() -> Dictionary:
	return SEGMENTS[_segment_index]


func _current_goal() -> Marker2D:
	return _current_segment().get_node("Goal") as Marker2D


func _card(name: String) -> card_pickup:
	return _current_segment().get_node(name) as card_pickup


func _move_right() -> void:
	player.right_cmd.execute(player)


func _move_left() -> void:
	player.left_cmd.execute(player)


func _idle() -> void:
	player.idle.execute(player)


func _jump() -> void:
	player.up_cmd.execute(player)


func _use(animal: Globals.animal_type) -> void:
	player.use_ability(animal)
	_ability_used = true


func _segment_finished() -> bool:
	var goal := _current_goal().global_position
	match _current_name():
		"Frog", "Bunny", "Bat", "Spider":
			return player.global_position.distance_to(goal) < 80.0 and player.is_on_floor()
		_:
			return player.global_position.x >= goal.x


func _update_frog() -> void:
	var segment := _current_segment()
	var card := _card("FrogCard")
	if not card.used:
		_move_right()
		return
	_move_right()
	var jump_point := (segment.get_node("JumpPoint") as Marker2D).global_position.x
	if not _ability_used and player.is_on_floor() and player.global_position.x >= jump_point:
		_use(Globals.animal_type.FROG)


func _update_cat() -> void:
	var card := _card("CatCard")
	if not card.used:
		_move_right()
		return
	if not _ability_used:
		_use(Globals.animal_type.CAT)
	_move_right()


func _update_bunny() -> void:
	var segment := _current_segment()
	var card := _card("BunnyCard")
	if not card.used:
		_move_right()
		return
	_move_right()
	var jump_point := (segment.get_node("JumpPoint") as Marker2D).global_position.x
	if not _jumped and player.is_on_floor() and player.global_position.x >= jump_point:
		_jump()
		_jumped = true
	elif _jumped and not _ability_used and not player.is_on_floor() and player.velocity.y < 120.0:
		_use(Globals.animal_type.BUNNY)


func _update_hedgehog() -> void:
	var segment := _current_segment()
	var card := _card("HedgehogCard")
	if not card.used:
		_move_right()
		return
	if player.global_position.x < (segment.get_node("DashPoint") as Marker2D).global_position.x:
		_move_right()
		return
	if not _ability_used:
		_use(Globals.animal_type.HEDGEHOG)
	else:
		_move_right()


func _update_mouse() -> void:
	var card := _card("MouseCard")
	if not card.used:
		_move_right()
		return
	if not _ability_used:
		_use(Globals.animal_type.MOUSE)
	_move_right()


func _update_snail() -> void:
	var card := _card("SnailCard")
	if not card.used:
		_move_right()
		return
	if not _ability_used:
		_use(Globals.animal_type.SNAIL)
	_move_right()


func _update_bat() -> void:
	var segment := _current_segment()
	var card := _card("BatCard")
	if not card.used:
		_move_right()
		return
	_move_right()
	var jump_point := (segment.get_node("JumpPoint") as Marker2D).global_position.x
	if not _jumped and player.is_on_floor() and player.global_position.x >= jump_point:
		_jump()
		_jumped = true
	elif _jumped and not _ability_used and not player.is_on_floor() and player.velocity.y > -160.0:
		_use(Globals.animal_type.BAT)


func _update_spider() -> void:
	var segment := _current_segment()
	var card := _card("SpiderCard")
	if not card.used:
		_move_right()
		return
	if not _ability_used:
		_use(Globals.animal_type.SPIDER)
	var shaft_x := (segment.get_node("ShaftEntry") as Marker2D).global_position.x
	if player.global_position.x < shaft_x:
		_move_right()
		return
	if player.is_on_floor() and not _jumped:
		_jump()
		_jumped = true
	if not player.is_on_floor():
		if player.facing == Character.Facing.RIGHT:
			_move_right()
		else:
			_move_left()
	if player.is_on_wall_only() and _wall_jump_cooldown <= 0.0:
		player.ability6.execute(player)
		_wall_jump_cooldown = 0.3
