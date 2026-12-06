extends Node2D

# Wild Card Level Editor & Custom Level Player.
# Recycles:
# - ECS 179 Obscura camera logic (EditorCamera2D: fixed for Small, PushBox+Smooth follow for Medium/Big)
# - ECS 179 ElkSong Command Pattern (EditorCommandHistory + EditorCommands for Undo)
# - ECS 179 Aegis spec/factory pattern (EditorCatalog)
# Exports directly to res://scenes/levels/level<N>.tscn (+ editable JSON in res://custom_levels/).

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const CARD_DISPLAY_SCENE := preload("res://scenes/ui/card_display.tscn")
const EFFECT_DISPLAY_SCENE := preload("res://scenes/ui/effect_display.tscn")
const ICON_RESET := preload("res://assets/ui/reset.png")
const ICON_HOME := preload("res://assets/ui/home.png")

# Map state
var map_size_id: String = "small"
var theme_id: String = "grassland"
var spawn_pos: Vector2 = Vector2(128.0, 512.0)
var exit_pos: Vector2 = Vector2(1088.0, 544.0)

# Tile storage: Dictionary[Vector2i, String]
var _tile_map: Dictionary = {}
var _tile_layers: Dictionary = {}
var _liquid_map: Dictionary = {}
var _liquid_layer: TileMapLayer

# Placed objects: Dictionary[int (uid), Dictionary]
# Entry: {"uid": int, "kind": String, "node": Node2D, "data": Dictionary}
var _objects: Dictionary = {}
var _next_uid: int = 1

# Editor tool state
var _is_playing: bool = false
var _play_only_mode: bool = false
var _loaded_custom_path: String = ""
var _tool_kind: String = "platform"
var _tool_subtype: String = "grassland"
var _place_rot_deg: int = 0
var _has_two_point_pending_a: bool = false
var _two_point_pending_a: Vector2 = Vector2.ZERO
var _pending_overwrite_number: int = -1

# Brush stroke tracking (tiles or liquids)
var _stroke_active: bool = false
var _stroke_erasing: bool = false
var _stroke_is_liquid: bool = false
var _stroke_changes: Dictionary = {}
var _middle_panning: bool = false

# Command Pattern undo stack
var _history := EditorCommandHistory.new()

# Scene nodes
@onready var background_parallax: LevelBackground = $Background/Parallax
@onready var tile_layers_root: Node2D = $WorldRoot/TileLayers
@onready var objects_root: Node2D = $WorldRoot/Objects
@onready var markers_root: Node2D = $WorldRoot/Markers
@onready var camera: EditorCamera2D = $EditorCamera2D
@onready var overlay: EditorOverlay = $EditorOverlay
@onready var editor_ui_layer: CanvasLayer = $EditorUILayer
@onready var play_hud_layer: CanvasLayer = $PlayHUDLayer

var _spawn_marker: Marker2D
var _exit_portal: Portal
var _killzone: Area2D
var _player: Player

# Editor UI references
var _top_bar_panel: PanelContainer
var _bottom_bar_panel: PanelContainer
var _drawer_panel: PanelContainer
var _drawer_title: Label
var _drawer_content: VBoxContainer
var _open_menu_id: String = ""
var _status_label: Label
var _active_tool_btn: Button
var _undo_btn: Button
var _save_number_input: LineEdit
var _load_picker: OptionButton
var _size_buttons: Dictionary = {}
var _theme_buttons: Dictionary = {}
var _burger_buttons: Dictionary = {}
var _quick_buttons: Dictionary = {}

# Play HUD references
var _play_hud_root: Control
var _card_display: CardDisplay
var _effect_display: Control
var _stopwatch_label: Label
var _attempts_label: Label
var _hotkey_label: Label
var _hotkey_tween: Tween
var _play_edit_btn: Button
var _complete_panel: PanelContainer
var _complete_title: Label
var _complete_next_btn: Button
var _play_start_msec: int = 0
var _play_attempts: int = 1


func _ready() -> void:
	_setup_tile_layers()
	_setup_markers()
	_build_editor_ui()
	_build_play_hud()
	_history.history_changed.connect(_on_history_changed)
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()

	_play_only_mode = GlobalVariables.custom_level_play_only
	_loaded_custom_path = GlobalVariables.custom_level_path
	GlobalVariables.custom_level_play_only = false
	GlobalVariables.custom_level_path = ""

	if not _loaded_custom_path.is_empty() and FileAccess.file_exists(_loaded_custom_path):
		var loaded := CustomLevelStore.load_level(_loaded_custom_path)
		if not loaded.is_empty():
			apply_level_dict(loaded, true)
			var num := int(loaded.get("number", 0))
			if num > 0 and _save_number_input != null:
				_save_number_input.text = str(num)
			_set_status("Loaded Level %d." % num)
		else:
			_init_default_starter_level("small")
	else:
		_init_default_starter_level("small")
		if _save_number_input != null:
			_save_number_input.text = str(CustomLevelStore.next_available_number())

	_refresh_load_picker()
	_select_tool("platform", "grassland")

	if _play_only_mode:
		start_play_mode()
	else:
		stop_play_mode()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_resized):
		vp.size_changed.disconnect(_on_viewport_resized)


func _setup_tile_layers() -> void:
	# Liquid layer sits slightly behind terrain platforms.
	_liquid_layer = TileMapLayer.new()
	_liquid_layer.name = "Water"
	_liquid_layer.scale = EditorCatalog.TILEMAP_SCALE
	_liquid_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_liquid_layer.tile_set = load(EditorCatalog.LIQUIDS_TILESET)
	tile_layers_root.add_child(_liquid_layer)

	for theme_spec in EditorCatalog.THEMES:
		var tid: String = theme_spec["id"]
		var layer := TileMapLayer.new()
		layer.name = "Platforms_" + tid
		layer.scale = EditorCatalog.TILEMAP_SCALE
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.tile_set = load(theme_spec["tileset"])
		tile_layers_root.add_child(layer)
		_tile_layers[tid] = layer


func _setup_markers() -> void:
	_spawn_marker = Marker2D.new()
	_spawn_marker.name = "SpawnPoint"
	markers_root.add_child(_spawn_marker)

	var portal_scene := load(EditorCatalog.PORTAL_SCENE) as PackedScene
	_exit_portal = portal_scene.instantiate() as Portal
	_exit_portal.name = "ExitPortal"
	_exit_portal.is_exit = true
	_exit_portal.next_level = "__custom_complete__"
	_exit_portal.level_requested.connect(_on_exit_portal_reached)
	markers_root.add_child(_exit_portal)

	var kz_scene := load(EditorCatalog.KILLZONE_SCENE) as PackedScene
	_killzone = kz_scene.instantiate() as Area2D
	_killzone.name = "LevelKillzone"
	markers_root.add_child(_killzone)


func _init_default_starter_level(size_id: String) -> void:
	var starter := _make_starter_level_dict(size_id, theme_id)
	apply_level_dict(starter, true)
	_history.clear()


func _make_starter_level_dict(size_id: String, chosen_theme: String) -> Dictionary:
	var spec := EditorCatalog.get_size_spec(size_id)
	var cols: int = spec["cols"]
	var rows: int = spec["rows"]
	var floor_row := rows - 2
	var ts := float(EditorCatalog.TILE_SIZE)

	var starter_tiles: Array = []
	for c in range(2, mini(10, cols - 2)):
		starter_tiles.append([c, floor_row])
		starter_tiles.append([c, floor_row + 1])
	for c in range(maxi(cols - 10, 12), cols - 2):
		starter_tiles.append([c, floor_row])
		starter_tiles.append([c, floor_row + 1])

	var spawn_x := 4.0 * ts
	var spawn_y := floor_row * ts - 44.0
	var exit_x := (cols - 5) * ts
	var exit_y := floor_row * ts

	var tiles_by_theme: Dictionary = {}
	tiles_by_theme[chosen_theme] = starter_tiles

	return {
		"version": 2,
		"size": size_id,
		"theme": chosen_theme,
		"spawn": [spawn_x, spawn_y],
		"exit": [exit_x, exit_y],
		"tiles": tiles_by_theme,
		"liquids": {},
		"moving_platforms": [],
		"spikes": [],
		"scene_assets": [],
		"cards": [],
		"unimplemented": [],
	}


# =============================================================================
# Level State Serialization & Mutation (called by EditorCommands and Save/Load)
# =============================================================================

func export_level_dict() -> Dictionary:
	var tiles_by_theme: Dictionary = {}
	for cell: Vector2i in _tile_map.keys():
		var tid: String = _tile_map[cell]
		if not tiles_by_theme.has(tid):
			tiles_by_theme[tid] = []
		tiles_by_theme[tid].append([cell.x, cell.y])

	var liquids_by_type: Dictionary = {}
	for cell: Vector2i in _liquid_map.keys():
		var lid: String = _liquid_map[cell]
		if not liquids_by_type.has(lid):
			liquids_by_type[lid] = []
		liquids_by_type[lid].append([cell.x, cell.y])

	var moving_list: Array = []
	var spike_list: Array = []
	var scene_asset_list: Array = []
	var card_list: Array = []
	var wip_list: Array = []
	var uids := _objects.keys()
	uids.sort()
	for uid in uids:
		var entry: Dictionary = _objects[uid]
		var data: Dictionary = entry["data"]
		match entry["kind"]:
			"moving_platform":
				var a: Vector2 = data["a"]
				var b: Vector2 = data["b"]
				moving_list.append({
					"a": [roundi(a.x), roundi(a.y)],
					"b": [roundi(b.x), roundi(b.y)],
					"width": int(data.get("width", 5)),
					"travel_time": float(data.get("travel_time", 2.0)),
					"hold_time": float(data.get("hold_time", 0.5)),
					"theme": str(data.get("theme", theme_id)),
				})
			"spike":
				var p: Vector2 = data["pos"]
				spike_list.append({
					"pos": [roundi(p.x), roundi(p.y)],
					"rot_deg": int(data.get("rot_deg", 0)),
				})
			"scene_asset":
				if data.has("a") and data.has("b"):
					var a: Vector2 = data["a"]
					var b: Vector2 = data["b"]
					scene_asset_list.append({
						"asset_id": str(data["asset_id"]),
						"a": [roundi(a.x), roundi(a.y)],
						"b": [roundi(b.x), roundi(b.y)],
					})
				else:
					var p: Vector2 = data["pos"]
					scene_asset_list.append({
						"asset_id": str(data["asset_id"]),
						"pos": [roundi(p.x), roundi(p.y)],
						"rot_deg": int(data.get("rot_deg", 0)),
					})
			"card":
				var p: Vector2 = data["pos"]
				card_list.append({
					"animal": str(data.get("animal", "FROG")),
					"pos": [roundi(p.x), roundi(p.y)],
				})
			"unimplemented":
				var p: Vector2 = data["pos"]
				wip_list.append({
					"wip_id": str(data["wip_id"]),
					"pos": [roundi(p.x), roundi(p.y)],
					"rot_deg": int(data.get("rot_deg", 0)),
				})

	return {
		"version": 2,
		"size": map_size_id,
		"theme": theme_id,
		"spawn": [roundi(spawn_pos.x), roundi(spawn_pos.y)],
		"exit": [roundi(exit_pos.x), roundi(exit_pos.y)],
		"tiles": tiles_by_theme,
		"liquids": liquids_by_type,
		"moving_platforms": moving_list,
		"spikes": spike_list,
		"scene_assets": scene_asset_list,
		"cards": card_list,
		"unimplemented": wip_list,
	}


func apply_level_dict(data: Dictionary, reframe_camera: bool = false) -> void:
	_cancel_two_point_pending()
	map_size_id = str(data.get("size", "small"))
	var size_spec := EditorCatalog.get_size_spec(map_size_id)
	map_size_id = size_spec["id"]
	var cols: int = size_spec["cols"]
	var rows: int = size_spec["rows"]

	apply_theme(str(data.get("theme", "grassland")))

	# Clear and populate terrain tiles.
	_tile_map.clear()
	for tid in _tile_layers.keys():
		(_tile_layers[tid] as TileMapLayer).clear()
	var tiles_dict = data.get("tiles", {})
	if typeof(tiles_dict) == TYPE_DICTIONARY:
		for tid in tiles_dict.keys():
			if not _tile_layers.has(tid):
				continue
			var coords = tiles_dict[tid]
			if typeof(coords) != TYPE_ARRAY:
				continue
			for item in coords:
				if typeof(item) == TYPE_ARRAY and item.size() >= 2:
					var cell := Vector2i(int(item[0]), int(item[1]))
					if cell.x >= 0 and cell.x < cols and cell.y >= 0 and cell.y < rows:
						_tile_map[cell] = tid
	_rebuild_all_autotiles()

	# Clear and populate liquid tiles.
	_liquid_map.clear()
	_liquid_layer.clear()
	var liquids_dict = data.get("liquids", {})
	if typeof(liquids_dict) == TYPE_DICTIONARY:
		for lid in liquids_dict.keys():
			if EditorCatalog.get_liquid_spec(str(lid)).is_empty():
				continue
			var coords = liquids_dict[lid]
			if typeof(coords) != TYPE_ARRAY:
				continue
			for item in coords:
				if typeof(item) == TYPE_ARRAY and item.size() >= 2:
					var cell := Vector2i(int(item[0]), int(item[1]))
					if cell.x >= 0 and cell.x < cols and cell.y >= 0 and cell.y < rows:
						_liquid_map[cell] = str(lid)
	_rebuild_all_liquids()

	# Clear and recreate placed objects.
	for uid in _objects.keys():
		var node: Node = _objects[uid]["node"]
		if is_instance_valid(node):
			node.queue_free()
	_objects.clear()

	for m in data.get("moving_platforms", []):
		if typeof(m) != TYPE_DICTIONARY:
			continue
		var a_arr = m.get("a", [256, 480])
		var b_arr = m.get("b", [512, 480])
		add_object_from_data({
			"kind": "moving_platform",
			"a": Vector2(float(a_arr[0]), float(a_arr[1])),
			"b": Vector2(float(b_arr[0]), float(b_arr[1])),
			"width": int(m.get("width", 5)),
			"travel_time": float(m.get("travel_time", 2.0)),
			"hold_time": float(m.get("hold_time", 0.5)),
			"theme": str(m.get("theme", theme_id)),
		})

	for s in data.get("spikes", []):
		if typeof(s) != TYPE_DICTIONARY:
			continue
		var p_arr = s.get("pos", [304, 496])
		add_object_from_data({
			"kind": "scene_asset",
			"asset_id": "spike",
			"pos": Vector2(float(p_arr[0]), float(p_arr[1])),
			"rot_deg": int(s.get("rot_deg", 0)),
		})

	for item in data.get("scene_assets", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var asset_id := str(item.get("asset_id", ""))
		if item.has("a") and item.has("b"):
			var a_arr = item["a"]
			var b_arr = item["b"]
			add_object_from_data({
				"kind": "scene_asset",
				"asset_id": asset_id,
				"a": Vector2(float(a_arr[0]), float(a_arr[1])),
				"b": Vector2(float(b_arr[0]), float(b_arr[1])),
			})
		else:
			var p_arr = item.get("pos", [256, 480])
			add_object_from_data({
				"kind": "scene_asset",
				"asset_id": asset_id,
				"pos": Vector2(float(p_arr[0]), float(p_arr[1])),
				"rot_deg": int(item.get("rot_deg", 0)),
			})

	for c in data.get("cards", []):
		if typeof(c) != TYPE_DICTIONARY:
			continue
		var p_arr = c.get("pos", [256, 448])
		add_object_from_data({
			"kind": "card",
			"animal": str(c.get("animal", "FROG")),
			"pos": Vector2(float(p_arr[0]), float(p_arr[1])),
		})

	for w in data.get("unimplemented", []):
		if typeof(w) != TYPE_DICTIONARY:
			continue
		var p_arr = w.get("pos", [256, 480])
		add_object_from_data({
			"kind": "unimplemented",
			"wip_id": str(w.get("wip_id", "")),
			"pos": Vector2(float(p_arr[0]), float(p_arr[1])),
			"rot_deg": int(w.get("rot_deg", 0)),
		})

	var sp = data.get("spawn", [128, (rows - 2) * EditorCatalog.TILE_SIZE - 44])
	var ex = data.get("exit", [(cols - 5) * EditorCatalog.TILE_SIZE, (rows - 2) * EditorCatalog.TILE_SIZE])
	set_marker_position("spawn", _clamp_point_to_map(Vector2(float(sp[0]), float(sp[1]))))
	set_marker_position("exit", _clamp_point_to_map(Vector2(float(ex[0]), float(ex[1]))))

	_update_killzone_bounds()
	overlay.set_grid_size(cols, rows)
	_sync_overlay_visuals()
	_update_size_button_styles()

	if reframe_camera:
		camera.configure_map(map_size_id)
	else:
		camera.map_size_id = map_size_id
		camera.map_pixel_size = EditorCatalog.get_map_pixel_size(map_size_id)


func apply_theme(new_theme_id: String) -> void:
	var spec := EditorCatalog.get_theme_spec(new_theme_id)
	theme_id = spec["id"]
	if background_parallax != null:
		background_parallax.scenery = spec["scenery"]
	_update_theme_button_styles()


func set_marker_position(marker_kind: String, pos: Vector2) -> void:
	if marker_kind == "spawn":
		spawn_pos = pos
		if _spawn_marker != null:
			_spawn_marker.position = spawn_pos
		overlay.spawn_pos = spawn_pos
	elif marker_kind == "exit":
		exit_pos = pos
		if _exit_portal != null:
			_exit_portal.position = exit_pos
		overlay.exit_pos = exit_pos
	overlay.queue_redraw()


# --- Terrain TileMapLayer helpers ---

func apply_tile_cell(cell: Vector2i, new_theme: String) -> void:
	if _tile_map.has(cell):
		var prev_tid: String = _tile_map[cell]
		(_tile_layers[prev_tid] as TileMapLayer).erase_cell(cell)
		_tile_map.erase(cell)
	if not new_theme.is_empty() and _tile_layers.has(new_theme):
		_tile_map[cell] = new_theme


func refresh_autotiles_for_entries(entries: Array[Dictionary]) -> void:
	var dirty: Dictionary = {}
	for entry in entries:
		var c: Vector2i = entry["cell"]
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				dirty[c + Vector2i(dx, dy)] = true
	for cell: Vector2i in dirty.keys():
		_update_autotile_cell(cell)


func _rebuild_all_autotiles() -> void:
	for cell: Vector2i in _tile_map.keys():
		_update_autotile_cell(cell)


func _update_autotile_cell(cell: Vector2i) -> void:
	if not _tile_map.has(cell):
		return
	var tid: String = _tile_map[cell]
	var layer := _tile_layers[tid] as TileMapLayer
	var has_up: bool = str(_tile_map.get(cell + Vector2i(0, -1), "")) == tid
	var has_down: bool = str(_tile_map.get(cell + Vector2i(0, 1), "")) == tid
	var has_left: bool = str(_tile_map.get(cell + Vector2i(-1, 0), "")) == tid
	var has_right: bool = str(_tile_map.get(cell + Vector2i(1, 0), "")) == tid

	var col_idx := 4
	if not has_left and has_right:
		col_idx = 3
	elif has_left and not has_right:
		col_idx = 5

	var row_idx := 2
	if not has_up:
		row_idx = 1
	elif not has_down:
		row_idx = 6

	layer.set_cell(cell, 0, Vector2i(col_idx, row_idx), 0)


# --- Liquid TileMapLayer helpers (Water / Lava / Oil) ---

func apply_liquid_cell(cell: Vector2i, new_liquid: String) -> void:
	if _liquid_map.has(cell):
		_liquid_layer.erase_cell(cell)
		_liquid_map.erase(cell)
	if not new_liquid.is_empty() and not EditorCatalog.get_liquid_spec(new_liquid).is_empty():
		_liquid_map[cell] = new_liquid


func refresh_liquid_cells(entries: Array[Dictionary]) -> void:
	var dirty: Dictionary = {}
	for entry in entries:
		var c: Vector2i = entry["cell"]
		dirty[c] = true
		dirty[c + Vector2i(0, 1)] = true
		dirty[c + Vector2i(0, -1)] = true
	for cell: Vector2i in dirty.keys():
		_update_liquid_cell(cell)


func _rebuild_all_liquids() -> void:
	for cell: Vector2i in _liquid_map.keys():
		_update_liquid_cell(cell)


func _update_liquid_cell(cell: Vector2i) -> void:
	if not _liquid_map.has(cell):
		return
	var lid: String = _liquid_map[cell]
	var spec := EditorCatalog.get_liquid_spec(lid)
	if spec.is_empty():
		return
	var has_above: bool = str(_liquid_map.get(cell + Vector2i(0, -1), "")) == lid
	var atlas_y := 1 if has_above else 0
	_liquid_layer.set_cell(cell, int(spec["source_id"]), Vector2i(0, atlas_y), 0)


# --- Placed Object Spawning & Removal ---

func add_object_from_data(obj_data: Dictionary, forced_uid: int = -1) -> int:
	var uid := forced_uid if forced_uid >= 0 else _next_uid
	_next_uid = maxi(_next_uid, uid + 1)

	var kind: String = str(obj_data.get("kind", ""))
	var node: Node2D = null
	match kind:
		"moving_platform":
			var scene := load(EditorCatalog.MOVING_PLATFORM_SCENE) as PackedScene
			var mp := scene.instantiate() as MovingPlatformEx
			var a: Vector2 = obj_data["a"]
			var b: Vector2 = obj_data["b"]
			var theme_spec := EditorCatalog.get_theme_spec(str(obj_data.get("theme", theme_id)))
			mp.position = a
			mp.atlasTexture = theme_spec["terrain_png"]
			mp.width = int(obj_data.get("width", 5))
			mp.travelTime = float(obj_data.get("travel_time", 2.0))
			mp.holdTime = float(obj_data.get("hold_time", 0.5))
			mp.startAction = MovingPlatformEx.Action.HOLDING_A
			mp.startActionTimer = 0.0
			(mp.get_node("Point A") as Node2D).position = Vector2.ZERO
			(mp.get_node("Point B") as Node2D).position = (b - a) / mp.scale
			objects_root.add_child(mp)
			mp.resetState()
			_set_subtree_active(mp, _is_playing)
			node = mp
		"spike":
			var scene := load(EditorCatalog.SPIKE_SCENE) as PackedScene
			var sp := scene.instantiate() as Area2D
			sp.position = obj_data["pos"]
			sp.rotation_degrees = float(obj_data.get("rot_deg", 0))
			objects_root.add_child(sp)
			node = sp
		"scene_asset":
			var asset_id := str(obj_data.get("asset_id", ""))
			var spec := EditorCatalog.get_scene_asset_spec(asset_id)
			if spec.is_empty():
				return -1
			var packed := load(str(spec["scene"])) as PackedScene
			if packed == null:
				return -1
			var inst := packed.instantiate() as Node2D
			if bool(spec.get("two_point", false)) and obj_data.has("a") and obj_data.has("b"):
				var a: Vector2 = obj_data["a"]
				var b: Vector2 = obj_data["b"]
				inst.position = a
				if inst.has_node("PointA"):
					(inst.get_node("PointA") as Node2D).position = Vector2.ZERO
				if inst.has_node("PointB"):
					(inst.get_node("PointB") as Node2D).position = b - a
			else:
				inst.position = obj_data["pos"]
				inst.rotation_degrees = float(obj_data.get("rot_deg", 0))
			objects_root.add_child(inst)
			# Pause active traps & moving presets in Edit mode so arrows/saws stay calm while building.
			if str(spec.get("category", "")) != "Decorations":
				_set_subtree_active(inst, _is_playing)
			node = inst
		"card":
			var card_spec := EditorCatalog.get_card_spec(str(obj_data.get("animal", "FROG")))
			var scene := load(card_spec["scene"]) as PackedScene
			var card := scene.instantiate() as Area2D
			card.position = obj_data["pos"]
			card.scale = EditorCatalog.CARD_WORLD_SCALE
			objects_root.add_child(card)
			node = card
		"unimplemented":
			var wip_id := str(obj_data.get("wip_id", ""))
			var w_spec := EditorCatalog.get_unimplemented_spec(wip_id)
			if w_spec.is_empty():
				return -1
			var sp := Sprite2D.new()
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.texture = load(w_spec["texture"])
			sp.region_enabled = true
			sp.region_rect = w_spec["region"]
			sp.scale = Vector2(2, 2)
			sp.position = obj_data["pos"]
			sp.rotation_degrees = float(obj_data.get("rot_deg", 0))
			sp.set_meta("wip_asset", wip_id)
			objects_root.add_child(sp)
			node = sp
		_:
			return -1

	if node == null:
		return -1
	node.set_meta("editor_uid", uid)
	_objects[uid] = {
		"uid": uid,
		"kind": kind,
		"node": node,
		"data": obj_data.duplicate(true),
	}
	_sync_overlay_visuals()
	return uid


func _set_subtree_active(n: Node, active: bool) -> void:
	n.set_process(active)
	n.set_physics_process(active)
	if n is AnimationPlayer:
		var ap := n as AnimationPlayer
		if active:
			if not ap.autoplay.is_empty():
				ap.play(ap.autoplay)
		else:
			ap.stop()
	for child in n.get_children():
		_set_subtree_active(child, active)


func get_object_data_by_uid(uid: int) -> Dictionary:
	if not _objects.has(uid):
		return {}
	return (_objects[uid]["data"] as Dictionary).duplicate(true)


func remove_object_by_uid(uid: int) -> bool:
	if not _objects.has(uid):
		return false
	var node: Node = _objects[uid]["node"]
	if is_instance_valid(node):
		node.queue_free()
	_objects.erase(uid)
	_sync_overlay_visuals()
	return true


func _find_object_uid_at(world_pos: Vector2) -> int:
	var uids := _objects.keys()
	uids.sort()
	uids.reverse()
	for uid in uids:
		var entry: Dictionary = _objects[uid]
		var data: Dictionary = entry["data"]
		match entry["kind"]:
			"moving_platform":
				var a: Vector2 = data["a"]
				var b: Vector2 = data["b"]
				var half_w := float(int(data.get("width", 5)) * 16)
				if Rect2(a - Vector2(half_w, 20.0), Vector2(half_w * 2.0, 40.0)).has_point(world_pos):
					return uid
				if a.distance_to(world_pos) < 28.0 or b.distance_to(world_pos) < 28.0:
					return uid
				if Geometry2D.get_closest_point_to_segment(world_pos, a, b).distance_to(world_pos) < 18.0:
					return uid
			"spike":
				if (data["pos"] as Vector2).distance_to(world_pos) <= 24.0:
					return uid
			"scene_asset":
				if data.has("a") and data.has("b"):
					var a: Vector2 = data["a"]
					var b: Vector2 = data["b"]
					if a.distance_to(world_pos) < 32.0 or b.distance_to(world_pos) < 32.0:
						return uid
					if Geometry2D.get_closest_point_to_segment(world_pos, a, b).distance_to(world_pos) < 20.0:
						return uid
				else:
					var p: Vector2 = data["pos"]
					var radius := 40.0 if str(data.get("asset_id", "")).begins_with("decor_") else 32.0
					if p.distance_to(world_pos) <= radius or (p + Vector2(0, -32)).distance_to(world_pos) <= radius:
						return uid
			"card":
				var p: Vector2 = data["pos"]
				if Rect2(p - Vector2(40.0, 56.0), Vector2(80.0, 112.0)).has_point(world_pos):
					return uid
			"unimplemented":
				if (data["pos"] as Vector2).distance_to(world_pos) <= 30.0:
					return uid
	return -1


func _sync_overlay_visuals() -> void:
	var tracks: Array[Dictionary] = []
	var zones: Array[Rect2] = []
	var wips: Array[Dictionary] = []
	for uid in _objects.keys():
		var entry: Dictionary = _objects[uid]
		var data: Dictionary = entry["data"]
		if entry["kind"] == "moving_platform":
			tracks.append({"a": data["a"], "b": data["b"], "color": Color(0.45, 0.92, 1.0, 0.85)})
		elif entry["kind"] == "scene_asset":
			if data.has("a") and data.has("b"):
				tracks.append({"a": data["a"], "b": data["b"], "color": Color(1.0, 0.42, 0.28, 0.90)})
			elif str(data.get("asset_id", "")) == "shrink_death_zone":
				var p: Vector2 = data["pos"]
				zones.append(Rect2(p - Vector2(32.0, 32.0), Vector2(64.0, 64.0)))
		elif entry["kind"] == "unimplemented":
			wips.append({"pos": data["pos"]})
	overlay.moving_tracks = tracks
	overlay.zone_boxes = zones
	overlay.wip_badges = wips
	overlay.queue_redraw()


func _update_killzone_bounds() -> void:
	if _killzone == null:
		return
	var map_px := EditorCatalog.get_map_pixel_size(map_size_id)
	_killzone.position = Vector2(map_px.x * 0.5, map_px.y + 220.0)
	_killzone.scale = Vector2(maxf(map_px.x / 20.0, 64.0), 2.5)


func _clamp_point_to_map(p: Vector2) -> Vector2:
	var map_px := EditorCatalog.get_map_pixel_size(map_size_id)
	return Vector2(clampf(p.x, 16.0, map_px.x - 16.0), clampf(p.y, 16.0, map_px.y - 16.0))


# =============================================================================
# Editor Input Handling
# =============================================================================

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE and _middle_panning:
			_middle_panning = false
			camera.set_edit_drag(false)
		elif (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT) and _stroke_active:
			_finish_tile_stroke()


func _is_mouse_over_editor_ui() -> bool:
	if _is_playing or _top_bar_panel == null or _bottom_bar_panel == null:
		return false
	var mp := get_viewport().get_mouse_position()
	if _top_bar_panel.get_global_rect().has_point(mp) or _bottom_bar_panel.get_global_rect().has_point(mp):
		return true
	if _drawer_panel != null and _drawer_panel.visible and _drawer_panel.get_global_rect().has_point(mp):
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if _is_playing:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			if not _play_only_mode:
				stop_play_mode()
				get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var focused := get_viewport().gui_get_focus_owner()
		if focused is LineEdit:
			if event.keycode == KEY_ESCAPE:
				focused.release_focus()
			return
		if event.keycode == KEY_Z and (event.ctrl_pressed or event.meta_pressed):
			_on_undo_pressed()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_R:
			_place_rot_deg = (_place_rot_deg + 90) % 360
			overlay.place_rot_deg = _place_rot_deg
			overlay.queue_redraw()
			_set_status("Placement rotation: %d deg (press R to rotate)." % _place_rot_deg)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_X:
			_select_tool("delete", "")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE:
			if not _open_menu_id.is_empty():
				_close_drawer()
				get_viewport().set_input_as_handled()
				return
			if _has_two_point_pending_a:
				_cancel_two_point_pending()
				_set_status("Cancelled 2-point placement.")
				get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and _is_mouse_over_editor_ui():
			return
		# Clicking canvas while a burger drawer is open closes the drawer first.
		if mb.pressed and not _open_menu_id.is_empty() and mb.button_index == MOUSE_BUTTON_LEFT:
			_close_drawer()
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			camera.zoom_edit_by(1.12, mb.position)
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			camera.zoom_edit_by(1.0 / 1.12, mb.position)
			return
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_middle_panning = mb.pressed
			camera.set_edit_drag(mb.pressed)
			return

		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_on_canvas_left_down()
			else:
				_finish_tile_stroke()
			return

		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				if _has_two_point_pending_a:
					_cancel_two_point_pending()
					_set_status("Cancelled 2-point placement.")
				else:
					_on_canvas_right_down()
			else:
				_finish_tile_stroke()
			return

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _middle_panning:
			camera.pan_edit_screen_delta(mm.relative)
			return
		_update_hover_cursor()
		if _stroke_active:
			_continue_tile_stroke()


func _process(_delta: float) -> void:
	if _is_playing:
		_update_play_stopwatch()
	else:
		_update_hover_cursor()


func _update_hover_cursor() -> void:
	var world_pos := get_global_mouse_position()
	var cell := _world_to_cell(world_pos)
	overlay.hover_world = world_pos
	overlay.hover_cell = cell
	overlay.hover_in_bounds = (not _is_mouse_over_editor_ui()) and _is_cell_in_bounds(cell)
	overlay.queue_redraw()


func _world_to_cell(world_pos: Vector2) -> Vector2i:
	var ts := float(EditorCatalog.TILE_SIZE)
	return Vector2i(floori(world_pos.x / ts), floori(world_pos.y / ts))


func _cell_to_center(cell: Vector2i) -> Vector2:
	var ts := float(EditorCatalog.TILE_SIZE)
	return Vector2(cell.x * ts + ts * 0.5, cell.y * ts + ts * 0.5)


func _is_cell_in_bounds(cell: Vector2i) -> bool:
	var spec := EditorCatalog.get_size_spec(map_size_id)
	return cell.x >= 0 and cell.x < int(spec["cols"]) and cell.y >= 0 and cell.y < int(spec["rows"])


func _on_canvas_left_down() -> void:
	var world_pos := get_global_mouse_position()
	var cell := _world_to_cell(world_pos)
	if not _is_cell_in_bounds(cell):
		return

	match _tool_kind:
		"platform":
			_begin_tile_stroke(false, false)
		"liquid":
			_begin_tile_stroke(false, true)
		"delete":
			var hit_uid := _find_object_uid_at(world_pos)
			if hit_uid >= 0:
				_history.perform(EditorCommands.DeleteObjectCommand.new(self, hit_uid))
				_set_status("Deleted object.")
			elif _liquid_map.has(cell) and not _tile_map.has(cell):
				_begin_tile_stroke(true, true)
			else:
				_begin_tile_stroke(true, false)
		"moving_platform":
			_handle_two_point_click(cell, "moving_platform", "")
		"scene_asset":
			var spec := EditorCatalog.get_scene_asset_spec(_tool_subtype)
			if spec.is_empty():
				return
			if bool(spec.get("two_point", false)):
				_handle_two_point_click(cell, "scene_asset", _tool_subtype)
			else:
				var rot := _place_rot_deg if bool(spec.get("rotatable", false)) else 0
				var place_pos := _cell_to_center(cell)
				# Floor-anchored traps/decorations sit nicely on the bottom edge of the cell.
				var cat := str(spec.get("category", ""))
				if cat == "Decorations" or _tool_subtype in ["spike_trap", "spear_trap", "rune_door"]:
					var ts := float(EditorCatalog.TILE_SIZE)
					place_pos = Vector2(cell.x * ts + ts * 0.5, (cell.y + 1) * ts)
				var cmd := EditorCommands.PlaceObjectCommand.new(self, {
					"kind": "scene_asset",
					"asset_id": _tool_subtype,
					"pos": place_pos,
					"rot_deg": rot,
				})
				_history.perform(cmd)
				_set_status("Placed %s." % spec["label"])
		"card":
			var cmd := EditorCommands.PlaceObjectCommand.new(self, {
				"kind": "card",
				"animal": _tool_subtype,
				"pos": _cell_to_center(cell),
			})
			_history.perform(cmd)
			_set_status("Placed %s card." % EditorCatalog.get_card_spec(_tool_subtype)["label"])
		"unimplemented":
			var w_spec := EditorCatalog.get_unimplemented_spec(_tool_subtype)
			var cmd := EditorCommands.PlaceObjectCommand.new(self, {
				"kind": "unimplemented",
				"wip_id": _tool_subtype,
				"pos": _cell_to_center(cell),
				"rot_deg": _place_rot_deg,
			})
			_history.perform(cmd)
			_set_status("Placed placeholder %s." % w_spec.get("label", _tool_subtype))
		"spawn":
			var new_pos := _cell_to_center(cell)
			_history.perform(EditorCommands.MoveMarkerCommand.new(self, "spawn", spawn_pos, new_pos))
			_set_status("Moved Spawn Point.")
		"exit":
			var ts := float(EditorCatalog.TILE_SIZE)
			var new_pos := Vector2(cell.x * ts + ts * 0.5, (cell.y + 1) * ts)
			_history.perform(EditorCommands.MoveMarkerCommand.new(self, "exit", exit_pos, new_pos))
			_set_status("Moved Exit Portal.")


func _handle_two_point_click(cell: Vector2i, kind: String, asset_id: String) -> void:
	var snapped := _cell_to_center(cell)
	if not _has_two_point_pending_a:
		_has_two_point_pending_a = true
		_two_point_pending_a = snapped
		overlay.has_moving_pending_a = true
		overlay.moving_pending_a = snapped
		overlay.queue_redraw()
		_set_status("Point A set. Click Point B for destination (Esc/Right-click to cancel).")
		return

	var point_b := snapped
	if point_b.distance_to(_two_point_pending_a) < 16.0:
		point_b = _two_point_pending_a + Vector2(192.0, 0.0)
	var point_a := _two_point_pending_a
	_cancel_two_point_pending()

	if kind == "moving_platform":
		var dist := point_a.distance_to(point_b)
		var travel := clampf(dist / 160.0, 0.8, 5.0)
		_history.perform(EditorCommands.PlaceObjectCommand.new(self, {
			"kind": "moving_platform",
			"a": point_a,
			"b": point_b,
			"width": 5,
			"travel_time": snappedf(travel, 0.1),
			"hold_time": 0.5,
			"theme": theme_id,
		}))
		_set_status("Placed Moving Platform (A -> B).")
	else:
		_history.perform(EditorCommands.PlaceObjectCommand.new(self, {
			"kind": "scene_asset",
			"asset_id": asset_id,
			"a": point_a,
			"b": point_b,
		}))
		_set_status("Placed %s (A -> B)." % EditorCatalog.get_scene_asset_spec(asset_id).get("label", asset_id))


func _on_canvas_right_down() -> void:
	var world_pos := get_global_mouse_position()
	var hit_uid := _find_object_uid_at(world_pos)
	if hit_uid >= 0:
		_history.perform(EditorCommands.DeleteObjectCommand.new(self, hit_uid))
		_set_status("Deleted object.")
		return
	var cell := _world_to_cell(world_pos)
	if _is_cell_in_bounds(cell):
		if _liquid_map.has(cell) and not _tile_map.has(cell):
			_begin_tile_stroke(true, true)
		else:
			_begin_tile_stroke(true, false)


func _begin_tile_stroke(erasing: bool, is_liquid: bool) -> void:
	_stroke_active = true
	_stroke_erasing = erasing
	_stroke_is_liquid = is_liquid
	_stroke_changes.clear()
	_continue_tile_stroke()


func _continue_tile_stroke() -> void:
	var cell := _world_to_cell(get_global_mouse_position())
	if not _is_cell_in_bounds(cell):
		return
	if _stroke_is_liquid:
		var target_lid := "" if _stroke_erasing else _tool_subtype
		var current_lid: String = _liquid_map.get(cell, "")
		if current_lid == target_lid:
			return
		var orig_lid: String = _stroke_changes[cell]["old_liquid"] if _stroke_changes.has(cell) else current_lid
		_stroke_changes[cell] = {"cell": cell, "old_liquid": orig_lid, "new_liquid": target_lid}
		apply_liquid_cell(cell, target_lid)
		refresh_liquid_cells([_stroke_changes[cell]])
	else:
		var target_theme := "" if _stroke_erasing else _tool_subtype
		var current_theme: String = _tile_map.get(cell, "")
		if current_theme == target_theme:
			return
		var orig_theme: String = _stroke_changes[cell]["old_theme"] if _stroke_changes.has(cell) else current_theme
		_stroke_changes[cell] = {"cell": cell, "old_theme": orig_theme, "new_theme": target_theme}
		apply_tile_cell(cell, target_theme)
		refresh_autotiles_for_entries([_stroke_changes[cell]])


func _finish_tile_stroke() -> void:
	if not _stroke_active:
		return
	_stroke_active = false
	var list: Array[Dictionary] = []
	for cell in _stroke_changes.keys():
		var entry: Dictionary = _stroke_changes[cell]
		if _stroke_is_liquid:
			if entry["old_liquid"] != entry["new_liquid"]:
				list.append(entry)
		else:
			if entry["old_theme"] != entry["new_theme"]:
				list.append(entry)
	_stroke_changes.clear()
	if not list.is_empty():
		if _stroke_is_liquid:
			_history.perform(EditorCommands.PaintLiquidsCommand.new(self, list))
		else:
			_history.perform(EditorCommands.PaintTilesCommand.new(self, list))


func _cancel_two_point_pending() -> void:
	_has_two_point_pending_a = false
	overlay.has_moving_pending_a = false
	overlay.queue_redraw()


# =============================================================================
# Play / Edit Mode Switching (with new Obscura 2D Camera + CanvasLayer HUD)
# =============================================================================

func start_play_mode() -> void:
	if _is_playing:
		return
	_close_drawer()
	_finish_tile_stroke()
	_cancel_two_point_pending()
	_is_playing = true
	_pending_overwrite_number = -1

	editor_ui_layer.visible = false
	play_hud_layer.visible = true
	_complete_panel.visible = false
	if _play_edit_btn != null:
		_play_edit_btn.visible = not _play_only_mode
	overlay.show_overlay = false
	overlay.queue_redraw()

	_reset_live_objects_for_play()

	_exit_portal._triggered = false
	_exit_portal.visible = true
	_exit_portal.sprite.visible = true
	_exit_portal.sprite.play("idle")

	if _player != null and is_instance_valid(_player):
		_player.queue_free()
	_player = PLAYER_SCENE.instantiate() as Player
	_player.name = "Player"
	_player.ABILITY_DEBUG = true
	var col := _player.get_node("CollisionShape2D") as CollisionShape2D
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = Vector2(29.0, 53.0)
	col.position = Vector2(1.5, 7.5)
	col.shape = rect_shape
	markers_root.add_child(_player)

	_player.get_node("CardsToPickupManager").card_pickup.connect(_on_play_card_pickup)
	_player.died_and_respawned.connect(_on_play_player_died)
	_player.setAbilityUsability.connect(_card_display.setAbilityUsability)
	_player.addEffect.connect(_effect_display.addEffect)
	_player.removeEffect.connect(_effect_display.removeEffect)
	_player.hotkeyUseCard.connect(_card_display.useCardByHotkey)
	_player.hotkeyModeChanged.connect(_set_play_hotkey_mode)
	_player.hasCardCheck = _card_display.hasCard
	_card_display.canUseCheck = _player.can_use_ability
	_set_play_hotkey_mode(GlobalVariables.hotkeyMode, false)

	_card_display.clearHand()
	_card_display.resetAbilityUsability()
	_effect_display.clearEffects()
	_play_attempts = 1
	_attempts_label.text = "Attempts: 1"
	_play_start_msec = Time.get_ticks_msec()

	_player.teleport_to_spawn(spawn_pos)
	PhysicsServer2D.body_set_state(_player.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, _player.global_transform)

	camera.set_mode(EditorCamera2D.Mode.PLAY, _player)
	MusicManager.play_gameplay_music()


func stop_play_mode() -> void:
	_is_playing = false
	Engine.time_scale = 1.0
	if _player != null and is_instance_valid(_player):
		_player.queue_free()
		_player = null

	_card_display.clearHand()
	_card_display.resetAbilityUsability()
	_effect_display.clearEffects()
	_complete_panel.visible = false

	# Rebuild objects cleanly back into paused Edit state (also removes any stray fired arrows).
	for child in objects_root.get_children():
		child.queue_free()
	var snapshot := export_level_dict()
	apply_level_dict(snapshot, false)

	_exit_portal._triggered = false
	_exit_portal.visible = true
	_exit_portal.sprite.visible = true
	_exit_portal.sprite.play("idle")

	play_hud_layer.visible = false
	editor_ui_layer.visible = true
	overlay.show_overlay = true
	overlay.queue_redraw()
	camera.set_mode(EditorCamera2D.Mode.EDIT, null)


func _reset_live_objects_for_play() -> void:
	var saved_entries: Array[Dictionary] = []
	var uids := _objects.keys()
	uids.sort()
	for uid in uids:
		saved_entries.append({"uid": uid, "data": _objects[uid]["data"].duplicate(true)})
		var n: Node = _objects[uid]["node"]
		if is_instance_valid(n):
			n.queue_free()
	_objects.clear()
	for item in saved_entries:
		add_object_from_data(item["data"], item["uid"])


func _on_play_card_pickup(animal: Globals.animal_type) -> void:
	_card_display.addCard(animal)


func _on_play_use_ability(animal: Globals.animal_type) -> void:
	if _player != null and is_instance_valid(_player):
		_player.use_ability(animal)


func _on_play_player_died() -> void:
	_play_attempts += 1
	_attempts_label.text = "Attempts: %d" % _play_attempts
	_card_display.clearHand()
	_card_display.resetAbilityUsability()
	_effect_display.clearEffects()
	if _player != null and is_instance_valid(_player):
		_player.on_death()
		camera.snap_to_target()


func _on_play_retry_pressed() -> void:
	if not _is_playing:
		return
	GlobalVariables.playerDieCount += 1
	_on_play_player_died()
	if _player != null and is_instance_valid(_player):
		_player.teleport_to_spawn(spawn_pos)
		camera.snap_to_target()


func _on_exit_portal_reached(_scene_path: String) -> void:
	if not _is_playing:
		return
	Engine.time_scale = 1.0
	var num_text := _save_number_input.text.strip_edges() if _save_number_input != null else ""
	_complete_title.text = "Level %s Complete!" % num_text if not num_text.is_empty() else "Custom Level Complete!"
	_complete_next_btn.visible = _find_next_custom_level_path() != ""
	_complete_panel.visible = true


func _find_next_custom_level_path() -> String:
	if _loaded_custom_path.is_empty():
		return ""
	var levels := CustomLevelStore.list_levels()
	for i in levels.size():
		if levels[i]["path"] == _loaded_custom_path and i + 1 < levels.size():
			return levels[i + 1]["path"]
	return ""


func _on_complete_next_pressed() -> void:
	var next_path := _find_next_custom_level_path()
	if next_path.is_empty():
		return
	GlobalVariables.custom_level_path = next_path
	GlobalVariables.custom_level_play_only = _play_only_mode
	get_tree().change_scene_to_file("res://scenes/editor/level_editor.tscn")


func _on_complete_replay_pressed() -> void:
	_complete_panel.visible = false
	stop_play_mode()
	start_play_mode()


func _update_play_stopwatch() -> void:
	var elapsed := int((Time.get_ticks_msec() - _play_start_msec) / 1000.0)
	var h := int(elapsed / 3600)
	var m := int((elapsed % 3600) / 60)
	var s := elapsed % 60
	_stopwatch_label.text = "Time: %02d:%02d:%02d" % [h, m, s]


func _set_play_hotkey_mode(on: bool, announce: bool = true) -> void:
	if _hotkey_label == null:
		return
	if _hotkey_tween:
		_hotkey_tween.kill()
	_hotkey_label.modulate.a = 1.0
	if on:
		_hotkey_label.text = "Ability hotkeys: ON (H)"
		_hotkey_label.visible = true
	elif announce:
		_hotkey_label.text = "Ability hotkeys: OFF (H)"
		_hotkey_label.visible = true
		_hotkey_tween = create_tween()
		_hotkey_tween.tween_interval(1.2)
		_hotkey_tween.tween_property(_hotkey_label, "modulate:a", 0.0, 0.5)
		_hotkey_tween.tween_callback(_hotkey_label.hide)
	else:
		_hotkey_label.visible = false


# =============================================================================
# Editor Actions (Size, Theme, Undo, Clear, Save -> .tscn + .json, Load)
# =============================================================================

func _on_size_selected(new_size_id: String) -> void:
	if new_size_id == map_size_id:
		return
	var before := export_level_dict()
	var after := before.duplicate(true)
	after["size"] = new_size_id
	var spec := EditorCatalog.get_size_spec(new_size_id)
	var max_w := float(int(spec["cols"]) * EditorCatalog.TILE_SIZE)
	var max_h := float(int(spec["rows"]) * EditorCatalog.TILE_SIZE)
	after["spawn"] = [clampf(float(after["spawn"][0]), 32.0, max_w - 32.0), clampf(float(after["spawn"][1]), 32.0, max_h - 32.0)]
	after["exit"] = [clampf(float(after["exit"][0]), 32.0, max_w - 32.0), clampf(float(after["exit"][1]), 32.0, max_h - 32.0)]
	_history.perform(EditorCommands.SnapshotCommand.new(self, before, after))
	camera.configure_map(map_size_id)
	var cam_note := "Fixed camera" if bool(spec["fixed_camera"]) else "Obscura 2D follow camera"
	_set_status("Map size: %s (%dx%d) - %s." % [spec["label"], spec["cols"], spec["rows"], cam_note])


func _on_theme_selected(new_theme_id: String) -> void:
	if new_theme_id == theme_id:
		return
	_history.perform(EditorCommands.ChangeThemeCommand.new(self, theme_id, new_theme_id))
	_set_status("Theme changed to %s." % EditorCatalog.get_theme_spec(new_theme_id)["label"])


func _on_undo_pressed() -> void:
	_cancel_two_point_pending()
	if _history.undo():
		_set_status("Undid last action (%d remaining)." % _history.size())
	else:
		_set_status("Nothing to undo.")


func _on_clear_pressed() -> void:
	_cancel_two_point_pending()
	var before := export_level_dict()
	var empty_state := _make_starter_level_dict(map_size_id, theme_id)
	empty_state["tiles"] = {}
	_history.perform(EditorCommands.SnapshotCommand.new(self, before, empty_state))
	_set_status("Cleared map (press Undo / Ctrl+Z to restore).")


func _on_save_pressed() -> void:
	var raw := _save_number_input.text
	var check := CustomLevelStore.validate_level_number(raw)
	if not check["ok"]:
		_pending_overwrite_number = -1
		_set_status(check["error"])
		return
	var num: int = check["number"]
	var allow_overwrite := (_pending_overwrite_number == num)
	var result := CustomLevelStore.save_level(num, export_level_dict(), allow_overwrite)
	if not result["ok"]:
		if result.get("exists", false):
			_pending_overwrite_number = num
		else:
			_pending_overwrite_number = -1
		_set_status(result["error"])
		return
	_pending_overwrite_number = -1
	_loaded_custom_path = result["path"]
	_refresh_load_picker()
	var tscn_path: String = str(result.get("tscn_path", ""))
	if not tscn_path.is_empty():
		_set_status("Saved Level %d -> %s (ready for Godot & PR!)" % [num, tscn_path])
	else:
		_set_status("Saved Level %d -> %s" % [num, result["path"]])


func _on_load_selected(idx: int) -> void:
	if idx <= 0:
		return
	var path: String = str(_load_picker.get_item_metadata(idx))
	var data := CustomLevelStore.load_level(path)
	if data.is_empty():
		_set_status("Could not load level file.")
		return
	_loaded_custom_path = path
	apply_level_dict(data, true)
	_history.clear()
	var num := int(data.get("number", 0))
	if num > 0:
		_save_number_input.text = str(num)
	_pending_overwrite_number = -1
	_set_status("Loaded Level %d." % num)


func _on_menu_pressed() -> void:
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://menu.tscn")


func _on_history_changed() -> void:
	if _undo_btn != null:
		_undo_btn.disabled = not _history.can_undo()


func _select_tool(kind: String, subtype: String) -> void:
	_cancel_two_point_pending()
	_close_drawer()
	_tool_kind = kind
	_tool_subtype = subtype
	overlay.tool_kind = kind
	overlay.tool_subtype = subtype
	overlay.queue_redraw()

	for k in _quick_buttons.keys():
		(_quick_buttons[k] as Button).button_pressed = (k == kind and subtype.is_empty())

	var active_label := ""
	var active_icon: Texture2D = null
	match kind:
		"platform":
			var spec := EditorCatalog.get_theme_spec(subtype)
			active_label = "%s Plat" % spec["short"]
			active_icon = EditorCatalog.make_platform_icon(subtype)
			_set_status("Paint %s platform tiles (drag to draw, right-click to erase)." % spec["label"])
		"liquid":
			var spec := EditorCatalog.get_liquid_spec(subtype)
			active_label = spec.get("label", subtype)
			active_icon = EditorCatalog.make_liquid_icon(subtype)
			_set_status("Paint %s liquid tiles (drag to draw, right-click to erase)." % active_label)
		"moving_platform":
			active_label = "Moving A->B"
			active_icon = EditorCatalog.make_moving_platform_icon(theme_id)
			_set_status("Moving Platform: click Point A, then click Point B.")
		"scene_asset":
			var spec := EditorCatalog.get_scene_asset_spec(subtype)
			active_label = str(spec.get("label", subtype))
			active_icon = EditorCatalog.get_asset_icon(spec)
			if bool(spec.get("two_point", false)):
				_set_status("%s: click Point A, then click Point B." % active_label)
			elif bool(spec.get("rotatable", false)):
				_set_status("%s (%d deg): click to place, press R to rotate." % [active_label, _place_rot_deg])
			else:
				_set_status("%s: click to place." % active_label)
		"card":
			var spec := EditorCatalog.get_card_spec(subtype)
			active_label = "%s Card" % spec["label"]
			active_icon = EditorCatalog.get_asset_icon(spec)
			_set_status("Card: %s. Click to place." % spec["label"])
		"unimplemented":
			var spec := EditorCatalog.get_unimplemented_spec(subtype)
			active_label = str(spec.get("label", subtype))
			active_icon = EditorCatalog.get_asset_icon(spec)
			_set_status("%s (placeholder sprite, press R to rotate)." % active_label)
		"delete":
			active_label = "Delete"
			_set_status("Delete tool: click or drag to erase tiles, liquids, and objects.")
		"spawn":
			active_label = "Spawn"
			_set_status("Click anywhere to move Spawn Point.")
		"exit":
			active_label = "Exit Portal"
			_set_status("Click anywhere to move Exit Portal.")

	if _active_tool_btn != null:
		_active_tool_btn.text = "Selected: " + active_label
		_active_tool_btn.icon = active_icon


func _set_status(msg: String) -> void:
	if _status_label != null:
		_status_label.text = msg


func _refresh_load_picker() -> void:
	if _load_picker == null:
		return
	_load_picker.clear()
	_load_picker.add_item("Load...")
	var levels := CustomLevelStore.list_levels()
	for entry in levels:
		var num: int = entry["number"]
		_load_picker.add_item("Level %d" % num)
		_load_picker.set_item_metadata(_load_picker.item_count - 1, entry["path"])


# =============================================================================
# Burger Category Drawer Menus (Platforms, Traps, Mechanics, Cards, Decor, WIP)
# =============================================================================

func _toggle_burger_menu(menu_id: String) -> void:
	if _open_menu_id == menu_id:
		_close_drawer()
		return
	_open_menu_id = menu_id
	for k in _burger_buttons.keys():
		(_burger_buttons[k] as Button).button_pressed = (k == menu_id)
	_populate_drawer(menu_id)
	_drawer_panel.visible = true


func _close_drawer() -> void:
	_open_menu_id = ""
	for k in _burger_buttons.keys():
		(_burger_buttons[k] as Button).button_pressed = false
	if _drawer_panel != null:
		_drawer_panel.visible = false


func _populate_drawer(menu_id: String) -> void:
	for child in _drawer_content.get_children():
		child.queue_free()

	match menu_id:
		"platforms":
			_drawer_title.text = "Platforms, Liquids & Moving Platforms"
			_add_drawer_section("Theme Platforms (Paint Tiles)", _build_theme_platform_items())
			_add_drawer_section("Animated Liquids (Paint Tiles)", _build_liquid_items())
			_add_drawer_section("Moving Platforms", _build_moving_platform_items())
		"traps":
			_drawer_title.text = "Traps & Hazards (Press R to Rotate)"
			var items: Array[Dictionary] = []
			for spec in EditorCatalog.TRAPS:
				var suffix := " [A->B]" if bool(spec.get("two_point", false)) else ""
				items.append({
					"label": str(spec["label"]) + suffix,
					"icon": EditorCatalog.get_asset_icon(spec),
					"kind": "scene_asset",
					"subtype": str(spec["id"]),
					"color": Color(0.56, 0.22, 0.26),
				})
			_add_drawer_section("Implemented Hazards", items)
		"mechanics":
			_drawer_title.text = "Level Mechanics & Pickups"
			var items: Array[Dictionary] = []
			for spec in EditorCatalog.MECHANICS:
				items.append({
					"label": str(spec["label"]),
					"icon": EditorCatalog.get_asset_icon(spec),
					"kind": "scene_asset",
					"subtype": str(spec["id"]),
					"color": Color(0.24, 0.40, 0.62),
				})
			_add_drawer_section("Interactive Objects", items)
		"cards":
			_drawer_title.text = "Animal Ability Cards"
			var items: Array[Dictionary] = []
			for spec in EditorCatalog.CARDS:
				items.append({
					"label": str(spec["label"]),
					"icon": EditorCatalog.get_asset_icon(spec),
					"kind": "card",
					"subtype": str(spec["id"]),
					"color": Color(0.32, 0.26, 0.46),
				})
			_add_drawer_section("All 9 Wild Cards", items)
		"decor":
			_drawer_title.text = "Decorations (All Biomes)"
			var grouped: Dictionary = {}
			for spec in EditorCatalog.get_decorations():
				var grp: String = spec["group"]
				if not grouped.has(grp):
					grouped[grp] = []
				grouped[grp].append({
					"label": str(spec["label"]),
					"icon": EditorCatalog.get_asset_icon(spec),
					"kind": "scene_asset",
					"subtype": str(spec["id"]),
					"color": Color(0.22, 0.36, 0.28),
				})
			for grp_spec in EditorCatalog.DECORATION_GROUPS:
				var g_label: String = grp_spec["label"]
				if grouped.has(g_label):
					var typed_items: Array[Dictionary] = []
					for it in grouped[g_label]:
						typed_items.append(it)
					_add_drawer_section(g_label, typed_items)
		"wip":
			_drawer_title.text = "Unimplemented Assets (Placeholder Sprites)"
			var items: Array[Dictionary] = []
			for spec in EditorCatalog.UNIMPLEMENTED:
				items.append({
					"label": str(spec["label"]),
					"icon": EditorCatalog.get_asset_icon(spec),
					"kind": "unimplemented",
					"subtype": str(spec["id"]),
					"color": Color(0.46, 0.36, 0.16),
				})
			_add_drawer_section("Not Yet Implemented (Saved as Sprite2D in .tscn)", items)


func _build_theme_platform_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for spec in EditorCatalog.THEMES:
		items.append({
			"label": str(spec["label"]),
			"icon": EditorCatalog.make_platform_icon(str(spec["id"])),
			"kind": "platform",
			"subtype": str(spec["id"]),
			"color": (spec["color"] as Color).darkened(0.45),
		})
	return items


func _build_liquid_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for spec in EditorCatalog.LIQUIDS:
		items.append({
			"label": str(spec["label"]),
			"icon": EditorCatalog.make_liquid_icon(str(spec["id"])),
			"kind": "liquid",
			"subtype": str(spec["id"]),
			"color": (spec["color"] as Color).darkened(0.4),
		})
	return items


func _build_moving_platform_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = [
		{
			"label": "Custom [A->B]",
			"icon": EditorCatalog.make_moving_platform_icon(theme_id),
			"kind": "moving_platform",
			"subtype": "",
			"color": Color(0.14, 0.48, 0.62),
		}
	]
	for spec in EditorCatalog.MOVING_PRESETS:
		items.append({
			"label": str(spec["label"]),
			"icon": EditorCatalog.make_moving_platform_icon("grassland"),
			"kind": "scene_asset",
			"subtype": str(spec["id"]),
			"color": Color(0.18, 0.38, 0.52),
		})
	return items


func _add_drawer_section(title: String, items: Array[Dictionary]) -> void:
	var header := Label.new()
	header.text = title
	header.add_theme_font_size_override("font_size", 13)
	header.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45))
	_drawer_content.add_child(header)

	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_drawer_content.add_child(grid)

	for item in items:
		var btn := Button.new()
		btn.text = str(item["label"])
		btn.custom_minimum_size = Vector2(108, 66)
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.clip_text = true
		if item["icon"] != null:
			btn.icon = item["icon"]
		var is_selected: bool = (item["kind"] == _tool_kind and item["subtype"] == _tool_subtype)
		_style_editor_btn(btn, item["color"], Color(0.96, 0.55, 0.12))
		btn.toggle_mode = true
		btn.button_pressed = is_selected
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(_select_tool.bind(str(item["kind"]), str(item["subtype"])))
		grid.add_child(btn)


# =============================================================================
# UI Construction (Editor Bars + Burger Drawer + Play HUD inside CanvasLayer)
# =============================================================================

func _make_bar_style(bg: Color, border: Color, radius: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


func _style_editor_btn(btn: Button, normal_col: Color, active_col: Color = Color(0.95, 0.55, 0.1)) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _make_bar_style(normal_col, normal_col.darkened(0.35)))
	btn.add_theme_stylebox_override("hover", _make_bar_style(normal_col.lightened(0.15), Color(1, 0.85, 0.35)))
	btn.add_theme_stylebox_override("pressed", _make_bar_style(active_col, Color(1, 0.95, 0.6)))
	btn.add_theme_stylebox_override("disabled", _make_bar_style(Color(0.22, 0.22, 0.25, 0.65), Color(0.15, 0.15, 0.18)))
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_font_size_override("font_size", 14)


func _build_editor_ui() -> void:
	var root := Control.new()
	root.name = "EditorRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	editor_ui_layer.add_child(root)

	# --- TOP BAR: Menu, Map Size, Theme Bar, Undo, Clear, Save #, Load, Play ---
	_top_bar_panel = PanelContainer.new()
	_top_bar_panel.anchor_left = 0.0
	_top_bar_panel.anchor_right = 1.0
	_top_bar_panel.anchor_top = 0.0
	_top_bar_panel.anchor_bottom = 0.0
	_top_bar_panel.offset_bottom = 48.0
	_top_bar_panel.add_theme_stylebox_override("panel", _make_bar_style(Color(0.08, 0.10, 0.14, 0.92), Color(0.24, 0.30, 0.42), 0))
	root.add_child(_top_bar_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 6)
	_top_bar_panel.add_child(top_hbox)

	var menu_btn := Button.new()
	menu_btn.text = "Menu"
	_style_editor_btn(menu_btn, Color(0.75, 0.18, 0.18))
	menu_btn.pressed.connect(_on_menu_pressed)
	top_hbox.add_child(menu_btn)

	top_hbox.add_child(_make_section_label("Size:"))
	for spec in EditorCatalog.MAP_SIZES:
		var sid: String = spec["id"]
		var btn := Button.new()
		btn.text = spec["label"]
		btn.toggle_mode = true
		_style_editor_btn(btn, Color(0.18, 0.28, 0.46), Color(0.15, 0.58, 0.92))
		btn.pressed.connect(_on_size_selected.bind(sid))
		top_hbox.add_child(btn)
		_size_buttons[sid] = btn

	top_hbox.add_child(_make_vsep())
	top_hbox.add_child(_make_section_label("Theme:"))
	for spec in EditorCatalog.THEMES:
		var tid: String = spec["id"]
		var btn := Button.new()
		btn.text = spec["short"]
		btn.toggle_mode = true
		var col: Color = spec["color"]
		_style_editor_btn(btn, col.darkened(0.45), col)
		btn.pressed.connect(_on_theme_selected.bind(tid))
		top_hbox.add_child(btn)
		_theme_buttons[tid] = btn

	top_hbox.add_child(_make_vsep())

	_undo_btn = Button.new()
	_undo_btn.text = "Undo"
	_undo_btn.disabled = true
	_style_editor_btn(_undo_btn, Color(0.32, 0.34, 0.42))
	_undo_btn.pressed.connect(_on_undo_pressed)
	top_hbox.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	_style_editor_btn(clear_btn, Color(0.58, 0.22, 0.22))
	clear_btn.pressed.connect(_on_clear_pressed)
	top_hbox.add_child(clear_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(spacer)

	top_hbox.add_child(_make_section_label("Level #:"))
	_save_number_input = LineEdit.new()
	_save_number_input.placeholder_text = "17"
	_save_number_input.custom_minimum_size = Vector2(58, 0)
	_save_number_input.max_length = 6
	_save_number_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_save_number_input.text_changed.connect(func(_t): _pending_overwrite_number = -1)
	top_hbox.add_child(_save_number_input)

	var save_btn := Button.new()
	save_btn.text = "Save"
	_style_editor_btn(save_btn, Color(0.15, 0.45, 0.85))
	save_btn.pressed.connect(_on_save_pressed)
	top_hbox.add_child(save_btn)

	_load_picker = OptionButton.new()
	_load_picker.focus_mode = Control.FOCUS_NONE
	_load_picker.custom_minimum_size = Vector2(92, 0)
	_load_picker.item_selected.connect(_on_load_selected)
	top_hbox.add_child(_load_picker)

	var play_btn := Button.new()
	play_btn.text = "Play"
	_style_editor_btn(play_btn, Color(0.05, 0.68, 0.25))
	play_btn.pressed.connect(start_play_mode)
	top_hbox.add_child(play_btn)

	# --- BURGER DRAWER POPUP PANEL (sits cleanly above the bottom bar when open) ---
	_drawer_panel = PanelContainer.new()
	_drawer_panel.visible = false
	_drawer_panel.anchor_left = 0.04
	_drawer_panel.anchor_right = 0.96
	_drawer_panel.anchor_top = 1.0
	_drawer_panel.anchor_bottom = 1.0
	_drawer_panel.offset_top = -380.0
	_drawer_panel.offset_bottom = -92.0
	_drawer_panel.add_theme_stylebox_override("panel", _make_bar_style(Color(0.07, 0.09, 0.13, 0.96), Color(0.95, 0.68, 0.22), 10))
	root.add_child(_drawer_panel)

	var drawer_vbox := VBoxContainer.new()
	drawer_vbox.add_theme_constant_override("separation", 6)
	_drawer_panel.add_child(drawer_vbox)

	var drawer_header := HBoxContainer.new()
	drawer_vbox.add_child(drawer_header)

	_drawer_title = Label.new()
	_drawer_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_title.add_theme_font_size_override("font_size", 16)
	_drawer_title.add_theme_color_override("font_color", Color.WHITE)
	drawer_header.add_child(_drawer_title)

	var close_drawer_btn := Button.new()
	close_drawer_btn.text = "X"
	_style_editor_btn(close_drawer_btn, Color(0.65, 0.20, 0.20))
	close_drawer_btn.pressed.connect(_close_drawer)
	drawer_header.add_child(close_drawer_btn)

	var drawer_scroll := ScrollContainer.new()
	drawer_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	drawer_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	drawer_vbox.add_child(drawer_scroll)

	_drawer_content = VBoxContainer.new()
	_drawer_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_content.add_theme_constant_override("separation", 8)
	drawer_scroll.add_child(_drawer_content)

	# --- BOTTOM EDITOR BAR: Status + Quick Tools + Burger Category Menus + Active Tool ---
	_bottom_bar_panel = PanelContainer.new()
	_bottom_bar_panel.anchor_left = 0.0
	_bottom_bar_panel.anchor_right = 1.0
	_bottom_bar_panel.anchor_top = 1.0
	_bottom_bar_panel.anchor_bottom = 1.0
	_bottom_bar_panel.offset_top = -86.0
	_bottom_bar_panel.add_theme_stylebox_override("panel", _make_bar_style(Color(0.08, 0.10, 0.14, 0.94), Color(0.24, 0.30, 0.42), 0))
	root.add_child(_bottom_bar_panel)

	var bottom_vbox := VBoxContainer.new()
	bottom_vbox.add_theme_constant_override("separation", 4)
	_bottom_bar_panel.add_child(bottom_vbox)

	_status_label = Label.new()
	_status_label.text = "Click a category menu (Platforms, Traps, Cards, Decor, WIP) to pick assets | Right-click erase | R rotate | WASD pan"
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
	bottom_vbox.add_child(_status_label)

	var bar_hbox := HBoxContainer.new()
	bar_hbox.add_theme_constant_override("separation", 6)
	bottom_vbox.add_child(bar_hbox)

	# Quick utility buttons
	_add_quick_btn(bar_hbox, "delete", "Delete (X)", Color(0.68, 0.20, 0.20))
	_add_quick_btn(bar_hbox, "spawn", "Spawn", Color(0.16, 0.52, 0.24))
	_add_quick_btn(bar_hbox, "exit", "Exit", Color(0.42, 0.24, 0.68))

	bar_hbox.add_child(_make_vsep())

	# Burger category menus (click to open drawer above the bar!)
	_add_burger_btn(bar_hbox, "platforms", "≡ Platforms", Color(0.22, 0.52, 0.30))
	_add_burger_btn(bar_hbox, "traps", "≡ Traps", Color(0.62, 0.24, 0.26))
	_add_burger_btn(bar_hbox, "mechanics", "≡ Mechanics", Color(0.22, 0.42, 0.66))
	_add_burger_btn(bar_hbox, "cards", "≡ Cards", Color(0.38, 0.26, 0.58))
	_add_burger_btn(bar_hbox, "decor", "≡ Decor", Color(0.24, 0.46, 0.38))
	_add_burger_btn(bar_hbox, "wip", "≡ WIP Assets", Color(0.56, 0.42, 0.16))

	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_hbox.add_child(bar_spacer)

	# Current selected item readout
	_active_tool_btn = Button.new()
	_active_tool_btn.text = "Selected: Grass Plat"
	_active_tool_btn.custom_minimum_size = Vector2(180, 44)
	_active_tool_btn.expand_icon = true
	_active_tool_btn.disabled = true
	_style_editor_btn(_active_tool_btn, Color(0.16, 0.20, 0.28))
	_active_tool_btn.add_theme_stylebox_override("disabled", _make_bar_style(Color(0.15, 0.19, 0.27), Color(0.95, 0.72, 0.25)))
	_active_tool_btn.add_theme_color_override("font_disabled_color", Color(1.0, 0.94, 0.75))
	bar_hbox.add_child(_active_tool_btn)


func _add_quick_btn(parent: HBoxContainer, kind: String, label_text: String, col: Color) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(74, 44)
	_style_editor_btn(btn, col, Color(0.96, 0.55, 0.12))
	btn.pressed.connect(_select_tool.bind(kind, ""))
	parent.add_child(btn)
	_quick_buttons[kind] = btn


func _add_burger_btn(parent: HBoxContainer, menu_id: String, label_text: String, col: Color) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(102, 44)
	_style_editor_btn(btn, col, Color(0.96, 0.55, 0.12))
	btn.pressed.connect(_toggle_burger_menu.bind(menu_id))
	parent.add_child(btn)
	_burger_buttons[menu_id] = btn


func _make_section_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
	return l


func _make_vsep() -> VSeparator:
	var s := VSeparator.new()
	s.custom_minimum_size = Vector2(6, 0)
	return s


func _update_size_button_styles() -> void:
	for sid in _size_buttons.keys():
		(_size_buttons[sid] as Button).button_pressed = (sid == map_size_id)


func _update_theme_button_styles() -> void:
	for tid in _theme_buttons.keys():
		(_theme_buttons[tid] as Button).button_pressed = (tid == theme_id)


func _build_play_hud() -> void:
	play_hud_layer.scale = Vector2(0.5, 0.5)

	_play_hud_root = Control.new()
	_play_hud_root.name = "PlayHUD"
	_play_hud_root.size = Vector2(2304.0, 1296.0)
	_play_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_hud_layer.add_child(_play_hud_root)

	_stopwatch_label = Label.new()
	_stopwatch_label.position = Vector2(46.0, 12.0)
	_stopwatch_label.text = "Time: 00:00:00"
	_stopwatch_label.add_theme_font_size_override("font_size", 32)
	_stopwatch_label.add_theme_color_override("font_color", Color.BLACK)
	_stopwatch_label.add_theme_color_override("font_outline_color", Color(0.85, 0.85, 0.85))
	_stopwatch_label.add_theme_constant_override("outline_size", 4)
	_play_hud_root.add_child(_stopwatch_label)

	_attempts_label = Label.new()
	_attempts_label.anchor_left = 1.0
	_attempts_label.anchor_right = 1.0
	_attempts_label.offset_left = -360.0
	_attempts_label.offset_right = -46.0
	_attempts_label.offset_top = 12.0
	_attempts_label.text = "Attempts: 1"
	_attempts_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_attempts_label.add_theme_font_size_override("font_size", 32)
	_attempts_label.add_theme_color_override("font_color", Color.BLACK)
	_attempts_label.add_theme_color_override("font_outline_color", Color(0.85, 0.85, 0.85))
	_attempts_label.add_theme_constant_override("outline_size", 4)
	_play_hud_root.add_child(_attempts_label)

	_hotkey_label = Label.new()
	_hotkey_label.anchor_left = 1.0
	_hotkey_label.anchor_right = 1.0
	_hotkey_label.offset_left = -520.0
	_hotkey_label.offset_right = -46.0
	_hotkey_label.offset_top = 56.0
	_hotkey_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hotkey_label.add_theme_font_size_override("font_size", 24)
	_hotkey_label.add_theme_color_override("font_color", Color.BLACK)
	_hotkey_label.add_theme_color_override("font_outline_color", Color(0.85, 0.85, 0.85))
	_hotkey_label.add_theme_constant_override("outline_size", 4)
	_hotkey_label.visible = false
	_play_hud_root.add_child(_hotkey_label)

	_play_edit_btn = Button.new()
	_play_edit_btn.text = "Back to Edit (Esc)"
	_play_edit_btn.anchor_left = 0.5
	_play_edit_btn.anchor_right = 0.5
	_play_edit_btn.offset_left = -180.0
	_play_edit_btn.offset_right = 180.0
	_play_edit_btn.offset_top = 12.0
	_play_edit_btn.offset_bottom = 72.0
	_play_edit_btn.focus_mode = Control.FOCUS_NONE
	_play_edit_btn.add_theme_font_size_override("font_size", 32)
	_play_edit_btn.add_theme_stylebox_override("normal", _make_bar_style(Color(0.95, 0.52, 0.08), Color(0.6, 0.3, 0.0), 12))
	_play_edit_btn.add_theme_stylebox_override("hover", _make_bar_style(Color(1.0, 0.62, 0.16), Color(0.6, 0.3, 0.0), 12))
	_play_edit_btn.pressed.connect(stop_play_mode)
	_play_hud_root.add_child(_play_edit_btn)

	var circle_normal := _make_bar_style(Color(0, 0, 0, 0.84), Color(0, 0, 0, 0.84), 100)
	var circle_hover := _make_bar_style(Color(0, 0, 0, 0.94), Color(0.3, 0.3, 0.3, 0.9), 100)
	var circle_pressed := _make_bar_style(Color(0.2, 0.2, 0.2, 0.84), Color(0.2, 0.2, 0.2, 0.84), 100)

	var retry_btn := Button.new()
	retry_btn.focus_mode = Control.FOCUS_NONE
	retry_btn.anchor_left = 1.0
	retry_btn.anchor_top = 1.0
	retry_btn.anchor_right = 1.0
	retry_btn.anchor_bottom = 1.0
	retry_btn.offset_left = -479.0
	retry_btn.offset_top = -253.0
	retry_btn.offset_right = -279.0
	retry_btn.offset_bottom = -53.0
	retry_btn.icon = ICON_RESET
	retry_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	retry_btn.add_theme_stylebox_override("normal", circle_normal)
	retry_btn.add_theme_stylebox_override("hover", circle_hover)
	retry_btn.add_theme_stylebox_override("pressed", circle_pressed)
	retry_btn.pressed.connect(_on_play_retry_pressed)
	_play_hud_root.add_child(retry_btn)

	var home_btn := Button.new()
	home_btn.focus_mode = Control.FOCUS_NONE
	home_btn.anchor_left = 1.0
	home_btn.anchor_top = 1.0
	home_btn.anchor_right = 1.0
	home_btn.anchor_bottom = 1.0
	home_btn.offset_left = -249.0
	home_btn.offset_top = -253.0
	home_btn.offset_right = -49.0
	home_btn.offset_bottom = -53.0
	home_btn.icon = ICON_HOME
	home_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	home_btn.add_theme_stylebox_override("normal", circle_normal)
	home_btn.add_theme_stylebox_override("hover", circle_hover)
	home_btn.add_theme_stylebox_override("pressed", circle_pressed)
	home_btn.pressed.connect(_on_menu_pressed)
	_play_hud_root.add_child(home_btn)

	_card_display = CARD_DISPLAY_SCENE.instantiate() as CardDisplay
	_card_display.useAbility.connect(_on_play_use_ability)
	_play_hud_root.add_child(_card_display)

	_effect_display = EFFECT_DISPLAY_SCENE.instantiate() as Control
	_play_hud_root.add_child(_effect_display)

	_complete_panel = PanelContainer.new()
	_complete_panel.visible = false
	_complete_panel.anchor_left = 0.5
	_complete_panel.anchor_top = 0.5
	_complete_panel.anchor_right = 0.5
	_complete_panel.anchor_bottom = 0.5
	_complete_panel.offset_left = -360.0
	_complete_panel.offset_top = -180.0
	_complete_panel.offset_right = 360.0
	_complete_panel.offset_bottom = 180.0
	_complete_panel.add_theme_stylebox_override("panel", _make_bar_style(Color(0.08, 0.11, 0.17, 0.95), Color(1.0, 0.78, 0.25), 16))
	_play_hud_root.add_child(_complete_panel)

	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 24)
	_complete_panel.add_child(cv)

	_complete_title = Label.new()
	_complete_title.text = "Custom Level Complete!"
	_complete_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_complete_title.add_theme_font_size_override("font_size", 54)
	_complete_title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	cv.add_child(_complete_title)

	var ch := HBoxContainer.new()
	ch.alignment = BoxContainer.ALIGNMENT_CENTER
	ch.add_theme_constant_override("separation", 20)
	cv.add_child(ch)

	var replay_btn := Button.new()
	replay_btn.text = "Replay"
	replay_btn.custom_minimum_size = Vector2(180, 76)
	_style_editor_btn(replay_btn, Color(0.0, 0.72, 0.28))
	replay_btn.add_theme_font_size_override("font_size", 34)
	replay_btn.pressed.connect(_on_complete_replay_pressed)
	ch.add_child(replay_btn)

	_complete_next_btn = Button.new()
	_complete_next_btn.text = "Next"
	_complete_next_btn.custom_minimum_size = Vector2(180, 76)
	_style_editor_btn(_complete_next_btn, Color(0.0, 0.36, 0.9))
	_complete_next_btn.add_theme_font_size_override("font_size", 34)
	_complete_next_btn.pressed.connect(_on_complete_next_pressed)
	ch.add_child(_complete_next_btn)

	var back_btn := Button.new()
	back_btn.text = "Menu"
	back_btn.custom_minimum_size = Vector2(180, 76)
	_style_editor_btn(back_btn, Color(0.85, 0.16, 0.16))
	back_btn.add_theme_font_size_override("font_size", 34)
	back_btn.pressed.connect(_on_menu_pressed)
	ch.add_child(back_btn)


func _on_viewport_resized() -> void:
	var vp := get_viewport()
	if vp == null or _play_hud_root == null:
		return
	var sz := vp.get_visible_rect().size
	if sz.x > 0.0 and sz.y > 0.0:
		_play_hud_root.size = sz * 2.0
