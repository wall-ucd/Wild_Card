class_name EditorCamera2D
extends Camera2D

# 2D camera controller for the Level Editor and Custom Levels.
# Play mode recycles the ECS 179 Obscura PushBoxCamera (_follow_axis) + PositionLockSmooth catchup
# ported from 3D XZ to 2D XY, plus bottom HUD padding so bottom-row cards/tiles stay above CardDisplay.

enum Mode {
	EDIT,
	PLAY,
}

# Screen pixels reserved at the bottom for CardDisplay during Play mode.
const HUD_BOTTOM_SCREEN_PX := 168.0
const HUD_TOP_SCREEN_PX := 44.0

# Edit-mode pan/zoom settings.
@export var edit_pan_speed: float = 900.0
@export var edit_min_zoom: float = 0.35
@export var edit_max_zoom: float = 1.6

# Recycled Obscura PushBoxCamera parameters (in world pixels around camera center).
@export_range(0.0, 1.0) var push_ratio: float = 0.5
@export var pushbox_half_size: Vector2 = Vector2(220.0, 130.0)
@export var speedup_half_size: Vector2 = Vector2(100.0, 60.0)

# Recycled Obscura PositionLockSmooth gentle catchup when the player stops moving.
@export var catchup_speed: float = 220.0
@export var catchup_reference_distance: float = 180.0

var mode: Mode = Mode.EDIT
var map_size_id: String = "small"
var map_pixel_size: Vector2 = Vector2(1280.0, 640.0)
var target: CharacterBody2D = null

var _edit_zoom: float = 0.72
var _dragging: bool = false


func configure_map(size_id: String) -> void:
	map_size_id = size_id
	map_pixel_size = EditorCatalog.get_map_pixel_size(size_id)
	if mode == Mode.EDIT:
		frame_map()
	else:
		_apply_play_zoom()
		snap_to_target()


func set_mode(new_mode: Mode, follow_target: CharacterBody2D = null) -> void:
	mode = new_mode
	target = follow_target
	_dragging = false
	if mode == Mode.EDIT:
		zoom = Vector2(_edit_zoom, _edit_zoom)
		_clamp_edit_position()
	else:
		_apply_play_zoom()
		snap_to_target()


func frame_map() -> void:
	var vp := _get_viewport_size()
	# Leave space for the top bar (~52px) and bottom editor bar (~100px).
	var avail_w := maxf(vp.x - 40.0, 200.0)
	var avail_h := maxf(vp.y - 170.0, 150.0)
	var fit_zoom := minf(avail_w / maxf(map_pixel_size.x, 1.0), avail_h / maxf(map_pixel_size.y, 1.0))
	_edit_zoom = clampf(fit_zoom, edit_min_zoom, 1.0)
	zoom = Vector2(_edit_zoom, _edit_zoom)
	# Shift camera center slightly down so the map sits centered between top bar and bottom bar.
	var vertical_ui_bias := (100.0 - 52.0) * 0.5 / _edit_zoom
	global_position = Vector2(map_pixel_size.x * 0.5, map_pixel_size.y * 0.5 + vertical_ui_bias)


func zoom_edit_by(factor: float, screen_mouse_pos: Vector2) -> void:
	if mode != Mode.EDIT:
		return
	var before_world := _screen_to_world(screen_mouse_pos)
	_edit_zoom = clampf(_edit_zoom * factor, edit_min_zoom, edit_max_zoom)
	zoom = Vector2(_edit_zoom, _edit_zoom)
	var after_world := _screen_to_world(screen_mouse_pos)
	global_position += (before_world - after_world)
	_clamp_edit_position()


func set_edit_drag(active: bool) -> void:
	_dragging = active


func pan_edit_screen_delta(screen_delta: Vector2) -> void:
	if mode != Mode.EDIT:
		return
	global_position -= screen_delta / maxf(zoom.x, 0.01)
	_clamp_edit_position()


func snap_to_target() -> void:
	if mode != Mode.PLAY:
		return
	var spec := EditorCatalog.get_size_spec(map_size_id)
	if bool(spec["fixed_camera"]):
		global_position = _compute_fixed_play_center()
		return
	if target != null and is_instance_valid(target):
		global_position = _clamp_play_position(target.global_position)
	else:
		global_position = _clamp_play_position(map_pixel_size * 0.5)


func _process(delta: float) -> void:
	if mode == Mode.EDIT:
		_update_edit_camera(delta)
	else:
		_update_play_camera(delta)


func _update_edit_camera(delta: float) -> void:
	# Do not pan with WASD while typing in the level number LineEdit.
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit or focused is TextEdit:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	if dir != Vector2.ZERO:
		global_position += dir.normalized() * (edit_pan_speed / maxf(zoom.x, 0.25)) * delta
		_clamp_edit_position()


func _update_play_camera(delta: float) -> void:
	var spec := EditorCatalog.get_size_spec(map_size_id)
	if bool(spec["fixed_camera"]):
		_apply_play_zoom()
		global_position = _compute_fixed_play_center()
		return
	if target == null or not is_instance_valid(target):
		return

	var player_pos := target.global_position
	var vel := target.velocity
	var cam_pos := global_position

	# Recycled Obscura PushBoxCamera axis tracking.
	cam_pos.x = _follow_axis(
		cam_pos.x, player_pos.x, vel.x, 16.0,
		-pushbox_half_size.x, pushbox_half_size.x,
		-speedup_half_size.x, speedup_half_size.x, delta
	)
	cam_pos.y = _follow_axis(
		cam_pos.y, player_pos.y, vel.y, 26.0,
		-pushbox_half_size.y, pushbox_half_size.y,
		-speedup_half_size.y, speedup_half_size.y, delta
	)

	# Recycled Obscura PositionLockSmooth gentle catchup when the player stands still.
	if vel.length_squared() < 1.0:
		var dist := cam_pos.distance_to(player_pos)
		var speed := catchup_speed * dist / maxf(catchup_reference_distance, 1.0)
		cam_pos = cam_pos.move_toward(player_pos, speed * delta)

	global_position = _clamp_play_position(cam_pos)


# Directly adapted from Obscura's PushBoxCamera._follow_axis().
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
			ratio = clampf(push_ratio, 0.0, 1.0)
	elif velocity > 0.0:
		if high >= outer_max:
			ratio = 1.0
		elif high > inner_max:
			ratio = clampf(push_ratio, 0.0, 1.0)
	camera += velocity * ratio * delta
	return clampf(camera, player + half_size - outer_max, player - half_size - outer_min)


func _apply_play_zoom() -> void:
	var spec := EditorCatalog.get_size_spec(map_size_id)
	var vp := _get_viewport_size()
	if bool(spec["fixed_camera"]):
		# Fit the entire Small map cleanly inside the area ABOVE the bottom card HUD.
		var safe_w := maxf(vp.x - 24.0, 200.0)
		var safe_h := maxf(vp.y - HUD_BOTTOM_SCREEN_PX - HUD_TOP_SCREEN_PX, 150.0)
		var z := minf(safe_w / maxf(map_pixel_size.x, 1.0), safe_h / maxf(map_pixel_size.y, 1.0))
		z = clampf(z, 0.4, 1.2)
		zoom = Vector2(z, z)
	else:
		var z := float(spec["play_zoom"])
		zoom = Vector2(z, z)


func _compute_fixed_play_center() -> Vector2:
	# Place the Small map centered in the clear band between top HUD text and bottom CardDisplay.
	var offset_y := (HUD_BOTTOM_SCREEN_PX - HUD_TOP_SCREEN_PX) * 0.5 / maxf(zoom.y, 0.01)
	return Vector2(map_pixel_size.x * 0.5, map_pixel_size.y * 0.5 + offset_y)


func _clamp_play_position(pos: Vector2) -> Vector2:
	var vp := _get_viewport_size()
	var half_view := vp * 0.5 / zoom
	var hud_bottom_world := HUD_BOTTOM_SCREEN_PX / maxf(zoom.y, 0.01)
	var hud_top_world := HUD_TOP_SCREEN_PX / maxf(zoom.y, 0.01)

	var min_x := half_view.x
	var max_x := map_pixel_size.x - half_view.x
	if min_x > max_x:
		pos.x = map_pixel_size.x * 0.5
	else:
		pos.x = clampf(pos.x, min_x, max_x)

	# Allow camera to scroll far enough down that map_pixel_size.y sits ABOVE the bottom card HUD.
	var min_y := half_view.y - hud_top_world
	var max_y := map_pixel_size.y + hud_bottom_world - half_view.y
	if min_y > max_y:
		pos.y = _compute_fixed_play_center().y
	else:
		pos.y = clampf(pos.y, min_y, max_y)
	return pos


func _clamp_edit_position() -> void:
	var pad := 320.0
	global_position.x = clampf(global_position.x, -pad, map_pixel_size.x + pad)
	global_position.y = clampf(global_position.y, -pad, map_pixel_size.y + pad)


func _get_viewport_size() -> Vector2:
	var vp := get_viewport()
	if vp == null:
		return Vector2(1152.0, 648.0)
	var rect_size := vp.get_visible_rect().size
	return rect_size if rect_size.x > 0.0 and rect_size.y > 0.0 else Vector2(1152.0, 648.0)


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	var vp_size := _get_viewport_size()
	return global_position + (screen_pos - vp_size * 0.5) / zoom
