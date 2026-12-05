class_name RuneKeyTrail
extends Node2D

const FIRST_GAP := 58.0
const GAP := 44.0
const MIN_PLAYER_DIST := 52.0
const MIN_KEY_DIST := 40.0
const FOLLOW_SHARPNESS := 9.0
const RECORD_STEP := 3.0
const PLAYER_OFFSET := Vector2(2, -10)

var player: Player
var keys: Array[RuneKey] = []
var _path: PackedVector2Array = []
var _deaths := 0


static func get_trail(from: Node, for_player: Player) -> RuneKeyTrail:
	var trail := find(from)
	if trail == null:
		trail = RuneKeyTrail.new()
		trail.name = "RuneKeyTrail"
		from.get_parent().add_child(trail)
	trail.player = for_player
	return trail


static func find(from: Node) -> RuneKeyTrail:
	for node in from.get_tree().get_nodes_in_group("rune_key_trail"):
		return node as RuneKeyTrail
	return null


func _ready() -> void:
	add_to_group("rune_key_trail")
	_deaths = GlobalVariables.playerDieCount


func add_key(key: RuneKey) -> void:
	if key in keys:
		return
	var head := _player_point()
	if _path.is_empty():
		_path.append(head)
	_path.append(key.global_position)
	keys.append(key)


func take_keys() -> Array[RuneKey]:
	var taken := keys.duplicate()
	keys.clear()
	_path.clear()
	return taken


func _player_point() -> Vector2:
	return player.global_position + PLAYER_OFFSET * player.scale


func _physics_process(delta: float) -> void:
	if GlobalVariables.playerDieCount != _deaths:
		_deaths = GlobalVariables.playerDieCount
		for key in keys:
			key.return_home()
		keys.clear()
		_path.clear()
	if keys.is_empty() or not is_instance_valid(player):
		return

	var head := _player_point()
	if _path.is_empty() or head.distance_to(_path[0]) >= RECORD_STEP:
		_path.insert(0, head)
	else:
		_path[0] = head
	_trim_path(FIRST_GAP + GAP * keys.size() + 64.0)

	var targets: Array[Vector2] = []
	for i in keys.size():
		targets.append(_point_along(FIRST_GAP + GAP * i))
	_spread(targets, head)

	var weight := 1.0 - exp(-FOLLOW_SHARPNESS * delta)
	for i in keys.size():
		keys[i].global_position = keys[i].global_position.lerp(targets[i], weight)


func _point_along(distance: float) -> Vector2:
	var left := distance
	for i in range(1, _path.size()):
		var seg := _path[i - 1].distance_to(_path[i])
		if seg >= left:
			return _path[i - 1].lerp(_path[i], left / seg if seg > 0.0 else 0.0)
		left -= seg
	return _path[_path.size() - 1]


func _trim_path(length: float) -> void:
	var total := 0.0
	for i in range(1, _path.size()):
		total += _path[i - 1].distance_to(_path[i])
		if total > length:
			_path.resize(i + 1)
			return


func _spread(targets: Array[Vector2], head: Vector2) -> void:
	var behind := Vector2.LEFT if player.facing == Character.Facing.RIGHT else Vector2.RIGHT
	for pass_i in 2:
		for i in targets.size():
			var away := targets[i] - head
			if away.length() < MIN_PLAYER_DIST:
				var dir := away.normalized() if away.length() > 0.5 else behind
				targets[i] = head + dir * MIN_PLAYER_DIST
			for j in i:
				var gap := targets[i] - targets[j]
				if gap.length() < MIN_KEY_DIST:
					var dir := gap.normalized() if gap.length() > 0.5 else behind
					targets[i] = targets[j] + dir * MIN_KEY_DIST
