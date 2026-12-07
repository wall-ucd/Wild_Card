extends Node2D
 
const levels = [
	"res://scenes/levels/intro_level.tscn",
	"res://scenes/levels/level1.tscn",
	"res://scenes/levels/level2.tscn",
	"res://scenes/levels/level3.tscn",
	"res://scenes/levels/level4.tscn",
	"res://scenes/levels/level5.tscn",
	"res://scenes/levels/level6.tscn",
	"res://scenes/levels/level7.tscn",
	"res://scenes/levels/level8.tscn",
	"res://scenes/levels/level9.tscn",
	"res://scenes/levels/level10.tscn",
	"res://scenes/levels/MichaelLevel1.tscn",
	"res://scenes/levels/level_sean1.tscn",
	"res://scenes/levels/MichaelLevel2.tscn"
]
 
@export_file("*.tscn") var starting_level: String = levels[0]
var fallback_level := "res://scenes/levels/test_level.tscn"
 
var current_level: Node2D
 
const PORTAL_SCENE := preload("res://scenes/portal.tscn")
# SpawnPoint is where the player's origin stands; the portal's origin (the bottom of its arch) sits on the floor below.
const SPAWN_PORTAL_OFFSET := Vector2(0, 36)
 
# Following camera settings (used ONLY on intro_level.tscn, recycled from ECS 179 Obscura PushBox + Smooth Catchup).
const INTRO_LEVEL_PATH := "res://scenes/levels/intro_level.tscn"
# Turn this off (World node > Inspector) to keep the camera fixed at the level's
# SpawnPoint/CameraPosition marker instead of following the player.
@export var follow_camera_enabled := false
const INTRO_CAM_PUSH_RATIO := 0.5
const INTRO_CAM_PUSHBOX_HALF := Vector2(260.0, 150.0)
const INTRO_CAM_SPEEDUP_HALF := Vector2(120.0, 70.0)
const INTRO_CAM_CATCHUP_SPEED := 360.0
const INTRO_CAM_CATCHUP_REF_DIST := 220.0
 
var _intro_follow_camera := false
var _intro_cam_bounds := Rect2()
var _intro_cam_settling := false
 
func _ready() -> void:
	# Start the level music here too, so it plays even when world.tscn is run directly.
	MusicManager.play_gameplay_music()
	var index: int = GlobalVariables.level
	var target: String = levels[index] if index >= 0 and index < levels.size() else fallback_level
	load_level(target)
 
func load_level(scene_path: String) -> void:
	var target := scene_path if ResourceLoader.exists(scene_path) else fallback_level
	var level_index := levels.find(target)
	if level_index >= 0:
		GlobalVariables.level = level_index
		GlobalVariables.levelsBeaten = maxi(GlobalVariables.levelsBeaten, level_index)
	var packed := load(target) as PackedScene
	if packed == null:
		push_error("Cannot load level: " + target)
		return
	var next_level := packed.instantiate() as Node2D
	if next_level == null or not next_level.has_node("SpawnPoint"):
		if next_level: next_level.free()
		push_error("Level needs a Node2D root and SpawnPoint: " + target)
		return
	# Wire exits (ExitPortal or RuneDoor) to the next level in `levels`, or back to Menu after the last level.
	if level_index >= 0:
		var next_index := level_index + 1
		var next_target: String = levels[next_index] if next_index < levels.size() else "res://menu.tscn"
		for node in next_level.find_children("*", "Area2D", true, false):
			if node.has_signal("level_requested") and "next_level" in node:
				node.set("next_level", next_target)
	# Remove the previous scene before activating the next scene's physics/background.
	for old_level in $LevelContainer.get_children():
		$LevelContainer.remove_child(old_level)
		old_level.queue_free()
	current_level = next_level
	var spawn := current_level.get_node("SpawnPoint") as Marker2D
	$Player.teleport_to_spawn($LevelContainer.to_global(spawn.position))
	PhysicsServer2D.body_set_state($Player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, $Player.global_transform)
	$SignalManager.onLevelChange()
	$LevelContainer.add_child(current_level)
	for node in current_level.find_children("*", "Area2D", true, false):
		if node.has_signal("level_requested"):
			node.level_requested.connect(_on_level_requested)
	$Player.teleport_to_spawn(spawn.global_position)
	var camera_position := spawn.get_node_or_null("CameraPosition") as Marker2D
	$Camera2D.global_position = camera_position.global_position if camera_position else spawn.global_position
	_intro_follow_camera = follow_camera_enabled and (target == INTRO_LEVEL_PATH)
	_intro_cam_bounds = _compute_level_bounds(current_level) if _intro_follow_camera else Rect2()
	_intro_cam_settling = _intro_follow_camera
	if current_level.has_method("play_level_intro"):
		current_level.play_level_intro($Player)
	else:
		_play_spawn_portal(spawn.global_position)
 
 
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("retry") or event.is_echo():
		return
	if current_level == null or $Player.in_cutscene or $Player.dying or $Player._dead or not $Camera2D/UI.visible:
		return
	_intro_cam_settling = _intro_follow_camera
	$Camera2D/UI.signalRetryLevel()
	get_viewport().set_input_as_handled()
 
 
func _process(delta: float) -> void:
	if not _intro_follow_camera or current_level == null:
		return
	# Pause following while the intro cutscene or a WizardTrigger dialogue is controlling the camera.
	if $Player.in_cutscene or $Player.dying:
		_intro_cam_settling = true
		return
	var player_pos: Vector2 = $Player.global_position
	var vel: Vector2 = $Player.velocity
	var cam_pos: Vector2 = $Camera2D.global_position
 
	if _intro_cam_settling:
		var desired := _clamp_intro_camera(player_pos)
		cam_pos = cam_pos.move_toward(desired, 900.0 * delta)
		if cam_pos.distance_to(desired) <= 4.0:
			_intro_cam_settling = false
		$Camera2D.global_position = cam_pos
		return
 
	# Recycled Obscura PushBoxCamera 2D axis tracking.
	cam_pos.x = _follow_axis(
		cam_pos.x, player_pos.x, vel.x, 16.0,
		-INTRO_CAM_PUSHBOX_HALF.x, INTRO_CAM_PUSHBOX_HALF.x,
		-INTRO_CAM_SPEEDUP_HALF.x, INTRO_CAM_SPEEDUP_HALF.x, delta
	)
	cam_pos.y = _follow_axis(
		cam_pos.y, player_pos.y, vel.y, 26.0,
		-INTRO_CAM_PUSHBOX_HALF.y, INTRO_CAM_PUSHBOX_HALF.y,
		-INTRO_CAM_SPEEDUP_HALF.y, INTRO_CAM_SPEEDUP_HALF.y, delta
	)
	# Gentle catchup toward the player when standing still (Obscura PositionLockSmooth).
	if vel.length_squared() < 1.0:
		var dist := cam_pos.distance_to(player_pos)
		var speed := INTRO_CAM_CATCHUP_SPEED * dist / INTRO_CAM_CATCHUP_REF_DIST
		cam_pos = cam_pos.move_toward(player_pos, speed * delta)
 
	$Camera2D.global_position = _clamp_intro_camera(cam_pos)
 
 
func _follow_axis(
	camera: float, player: float, velocity: float, half_size: float,
	outer_min: float, outer_max: float, inner_min: float, inner_max: float, delta: float
) -> float:
	var low := player - half_size - camera
	var high := player + half_size - camera
	var ratio := 0.0
	if velocity < 0.0:
		if low <= outer_min:
			ratio = 1.0
		elif low < inner_min:
			ratio = INTRO_CAM_PUSH_RATIO
	elif velocity > 0.0:
		if high >= outer_max:
			ratio = 1.0
		elif high > inner_max:
			ratio = INTRO_CAM_PUSH_RATIO
	camera += velocity * ratio * delta
	return clampf(camera, player + half_size - outer_max, player - half_size - outer_min)
 
 
func _compute_level_bounds(level: Node2D) -> Rect2:
	var platforms := level.get_node_or_null("Platforms") as TileMapLayer
	if platforms == null or platforms.tile_set == null:
		return Rect2(-1184, -479, 3520, 2048)
	var used := platforms.get_used_rect()
	if used.size == Vector2i.ZERO:
		return Rect2(-1184, -479, 3520, 2048)
	var ts := Vector2(platforms.tile_set.tile_size)
	var top_left := platforms.to_global(Vector2(used.position) * ts)
	var bottom_right := platforms.to_global(Vector2(used.end) * ts)
	return Rect2(top_left, bottom_right - top_left)
 
 
func _clamp_intro_camera(pos: Vector2) -> Vector2:
	var vp := get_viewport()
	var vp_size: Vector2 = vp.get_visible_rect().size if vp else Vector2(1280.0, 720.0)
	var cam := $Camera2D as Camera2D
	var half_view: Vector2 = vp_size * 0.5 / cam.zoom
 
	var min_x: float = _intro_cam_bounds.position.x + half_view.x
	var max_x: float = _intro_cam_bounds.end.x - half_view.x
	pos.x = _intro_cam_bounds.get_center().x if min_x > max_x else clampf(pos.x, min_x, max_x)
 
	var min_y: float = _intro_cam_bounds.position.y + half_view.y
	var max_y: float = _intro_cam_bounds.end.y - half_view.y
	pos.y = _intro_cam_bounds.get_center().y if min_y > max_y else clampf(pos.y, min_y, max_y)
	return pos
 
 
func _play_spawn_portal(spawn_position: Vector2) -> void:
	var portal := PORTAL_SCENE.instantiate() as Portal
	portal.is_exit = false
	portal.position = current_level.to_local(spawn_position + SPAWN_PORTAL_OFFSET)
	current_level.add_child(portal)
	portal.play_spawn_sequence($Player)
 
func _on_level_requested(scene_path: String) -> void:
	if scene_path == "res://menu.tscn":
		get_tree().change_scene_to_file("res://menu.tscn")
		return
	load_level.call_deferred(scene_path)
