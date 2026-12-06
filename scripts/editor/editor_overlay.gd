class_name EditorOverlay
extends Node2D

# Draws the 32px map grid, map boundary, 2-point A->B tracks, invisible zone boxes,
# WIP badges, Spawn/Exit badges, and the live cursor ghost preview in Edit mode.

var map_cols: int = 40
var map_rows: int = 20
var show_overlay: bool = true

var hover_world: Vector2 = Vector2.ZERO
var hover_cell: Vector2i = Vector2i(-1, -1)
var hover_in_bounds: bool = false

var tool_kind: String = "platform"
var tool_subtype: String = "grassland"
var place_rot_deg: int = 0

var moving_pending_a: Vector2 = Vector2.ZERO
var has_moving_pending_a: bool = false

var spawn_pos: Vector2 = Vector2(128, 512)
var exit_pos: Vector2 = Vector2(1088, 544)
var moving_tracks: Array[Dictionary] = []
var zone_boxes: Array[Rect2] = []
var wip_badges: Array[Dictionary] = []

var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	z_index = 20


func set_grid_size(cols: int, rows: int) -> void:
	map_cols = cols
	map_rows = rows
	queue_redraw()


func _draw() -> void:
	if not show_overlay:
		return

	var ts := float(EditorCatalog.TILE_SIZE)
	var width := map_cols * ts
	var height := map_rows * ts

	# Subtle 32px grid inside map bounds.
	var grid_color := Color(1.0, 1.0, 1.0, 0.10)
	var major_color := Color(1.0, 1.0, 1.0, 0.22)
	for c in range(map_cols + 1):
		var x := c * ts
		var col := major_color if (c % 8 == 0) else grid_color
		draw_line(Vector2(x, 0.0), Vector2(x, height), col, 1.0)
	for r in range(map_rows + 1):
		var y := r * ts
		var col := major_color if (r % 8 == 0) else grid_color
		draw_line(Vector2(0.0, y), Vector2(width, y), col, 1.0)

	# Map border.
	draw_rect(Rect2(0.0, 0.0, width, height), Color(1.0, 0.92, 0.4, 0.85), false, 3.0)

	# Draw invisible shrink death zone boxes so editors can see & delete them easily.
	for zrect in zone_boxes:
		draw_rect(zrect, Color(0.75, 0.18, 0.95, 0.30), true)
		draw_rect(zrect, Color(0.92, 0.45, 1.0, 0.92), false, 2.0)
		_draw_tag(zrect.get_center(), "SHRINK", Color(0.95, 0.65, 1.0))

	# Draw A->B dashed paths for all 2-point objects (Moving Platform, Moving Shuriken, Spike Runner).
	for track in moving_tracks:
		var a: Vector2 = track["a"]
		var b: Vector2 = track["b"]
		var col: Color = track.get("color", Color(0.45, 0.92, 1.0, 0.85))
		draw_dashed_line(a, b, col, 3.0, 10.0)
		draw_circle(a, 6.0, col)
		draw_circle(b, 6.0, Color(1.0, 0.65, 0.2, 0.95))

	# Pending Point A -> cursor preview for 2-click placement.
	if has_moving_pending_a:
		var snapped_cursor := Vector2(hover_cell.x * ts + ts * 0.5, hover_cell.y * ts + ts * 0.5)
		draw_dashed_line(moving_pending_a, snapped_cursor, Color(0.2, 1.0, 0.5, 0.95), 3.5, 10.0)
		draw_circle(moving_pending_a, 8.0, Color(0.2, 1.0, 0.5, 0.95))
		draw_circle(snapped_cursor, 8.0, Color(1.0, 0.85, 0.2, 0.95))
		_draw_tag(moving_pending_a + Vector2(0, -18), "A", Color(0.2, 1.0, 0.5))
		_draw_tag(snapped_cursor + Vector2(0, -18), "B (Click)", Color(1.0, 0.85, 0.2))

	# WIP placeholder badges so unimplemented sprites stand out in Edit mode.
	for badge in wip_badges:
		_draw_tag(badge["pos"] + Vector2(0, 26), "WIP", Color(1.0, 0.82, 0.28))

	# Spawn & Exit badges.
	draw_circle(spawn_pos, 16.0, Color(0.15, 0.9, 0.35, 0.35))
	draw_arc(spawn_pos, 16.0, 0.0, TAU, 24, Color(0.2, 1.0, 0.45, 0.95), 2.5)
	_draw_tag(spawn_pos + Vector2(0, -26), "SPAWN", Color(0.25, 1.0, 0.5))

	draw_circle(exit_pos + Vector2(0, -40), 16.0, Color(0.55, 0.35, 1.0, 0.25))
	_draw_tag(exit_pos + Vector2(0, -96), "EXIT", Color(0.75, 0.55, 1.0))

	# Hover cell ghost preview.
	if hover_in_bounds:
		var cell_rect := Rect2(hover_cell.x * ts, hover_cell.y * ts, ts, ts)
		var center := cell_rect.get_center()
		match tool_kind:
			"platform":
				var theme_color: Color = EditorCatalog.get_theme_spec(tool_subtype)["color"]
				draw_rect(cell_rect, Color(theme_color.r, theme_color.g, theme_color.b, 0.45), true)
				draw_rect(cell_rect, Color(1.0, 1.0, 1.0, 0.9), false, 2.0)
			"liquid":
				var l_spec := EditorCatalog.get_liquid_spec(tool_subtype)
				var lc: Color = l_spec.get("color", Color(0.2, 0.6, 0.95))
				draw_rect(cell_rect, Color(lc.r, lc.g, lc.b, 0.48), true)
				draw_rect(cell_rect, Color(1.0, 1.0, 1.0, 0.85), false, 2.0)
			"delete":
				draw_rect(cell_rect, Color(1.0, 0.2, 0.2, 0.38), true)
				draw_rect(cell_rect, Color(1.0, 0.35, 0.35, 0.95), false, 2.0)
			"moving_platform":
				var plat_rect := Rect2(center - Vector2(80.0, 16.0), Vector2(160.0, 32.0))
				draw_rect(plat_rect, Color(0.25, 0.85, 1.0, 0.35), true)
				draw_rect(plat_rect, Color(0.35, 0.95, 1.0, 0.95), false, 2.0)
			"scene_asset":
				var spec := EditorCatalog.get_scene_asset_spec(tool_subtype)
				if bool(spec.get("two_point", false)):
					draw_circle(center, 22.0, Color(1.0, 0.45, 0.2, 0.38))
					draw_arc(center, 22.0, 0.0, TAU, 24, Color(1.0, 0.7, 0.3, 0.95), 2.5)
				elif tool_subtype == "shrink_death_zone":
					var sr := Rect2(center - Vector2(32.0, 32.0), Vector2(64.0, 64.0))
					draw_rect(sr, Color(0.75, 0.2, 0.95, 0.35), true)
					draw_rect(sr, Color(0.95, 0.55, 1.0, 0.95), false, 2.0)
				elif bool(spec.get("rotatable", false)):
					_draw_directional_ghost(center, deg_to_rad(float(place_rot_deg)), Color(1.0, 0.3, 0.3, 0.55))
				else:
					draw_rect(cell_rect.grow(6.0), Color(0.35, 0.85, 1.0, 0.30), true)
					draw_rect(cell_rect.grow(6.0), Color(0.75, 0.95, 1.0, 0.90), false, 2.0)
			"unimplemented":
				_draw_directional_ghost(center, deg_to_rad(float(place_rot_deg)), Color(1.0, 0.78, 0.22, 0.55))
			"card":
				var card_rect := Rect2(center - Vector2(36.0, 50.0), Vector2(72.0, 100.0))
				draw_rect(card_rect, Color(1.0, 0.85, 0.25, 0.3), true)
				draw_rect(card_rect, Color(1.0, 0.9, 0.35, 0.95), false, 2.0)
			"spawn":
				draw_circle(center, 16.0, Color(0.2, 1.0, 0.45, 0.45))
			"exit":
				var bottom_center := Vector2(center.x, cell_rect.end.y)
				draw_rect(Rect2(bottom_center - Vector2(20, 80), Vector2(40, 80)), Color(0.7, 0.45, 1.0, 0.4), true)


func _draw_directional_ghost(center: Vector2, rot: float, fill: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(-14.0, 14.0),
		Vector2(0.0, -14.0),
		Vector2(14.0, 14.0),
	])
	for i in pts.size():
		pts[i] = center + pts[i].rotated(rot)
	draw_colored_polygon(pts, fill)
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color(1.0, 0.9, 0.9, 0.95), 2.0)


func _draw_tag(pos: Vector2, text: String, color: Color) -> void:
	if _font == null:
		return
	var font_size := 14
	var sz := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var bg := Rect2(pos.x - sz.x * 0.5 - 5.0, pos.y - sz.y + 1.0, sz.x + 10.0, sz.y + 5.0)
	draw_rect(bg, Color(0.05, 0.06, 0.1, 0.82), true)
	draw_string(_font, Vector2(pos.x - sz.x * 0.5, pos.y + 1.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
