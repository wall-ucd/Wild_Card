class_name LevelSceneExporter
extends RefCounted

# Exports a Level Editor dictionary directly to a real, Godot-editable .tscn scene
# inside res://scenes/levels/level<N>.tscn so teammates can open it in Godot,
# load it in world.tscn, or commit it directly in a PR.

const LEVELS_DIR := "res://scenes/levels"
const LEVEL_BG_SCRIPT := preload("res://scripts/level/level_background.gd")


static func get_tscn_path(level_number: int) -> String:
	return LEVELS_DIR.path_join("level%d.tscn" % level_number)


static func export_to_tscn(level_number: int, data: Dictionary) -> Dictionary:
	if level_number <= 0:
		return {"ok": false, "error": "Level number must be 1 or greater."}

	var size_id := str(data.get("size", "small"))
	var theme_id := str(data.get("theme", "grassland"))
	var size_spec := EditorCatalog.get_size_spec(size_id)
	var theme_spec := EditorCatalog.get_theme_spec(theme_id)
	var map_px := EditorCatalog.get_map_pixel_size(size_id)

	var root := Node2D.new()
	root.name = "Level%d" % level_number
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.set_meta("map_size", size_id)

	# 1. Background parallax (same node structure as level1..level16).
	var bg_layer := CanvasLayer.new()
	bg_layer.name = "Background"
	bg_layer.layer = -10
	root.add_child(bg_layer)
	bg_layer.owner = root

	var parallax := Node2D.new()
	parallax.name = "Parallax"
	parallax.set_script(LEVEL_BG_SCRIPT)
	parallax.set("scenery", theme_spec["scenery"])
	bg_layer.add_child(parallax)
	parallax.owner = root

	# 2. Platform TileMapLayers (one per used theme; named "Platforms" if only 1 theme is used).
	var tiles_dict: Dictionary = data.get("tiles", {})
	var used_themes: Array[String] = []
	for tid in tiles_dict.keys():
		var arr = tiles_dict[tid]
		if typeof(arr) == TYPE_ARRAY and not arr.is_empty():
			used_themes.append(str(tid))

	if used_themes.is_empty():
		used_themes.append(theme_id)

	for tid in used_themes:
		var t_spec := EditorCatalog.get_theme_spec(tid)
		var layer := TileMapLayer.new()
		layer.name = "Platforms" if used_themes.size() == 1 else "Platforms_" + tid
		layer.scale = EditorCatalog.TILEMAP_SCALE
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.tile_set = load(t_spec["tileset"])
		root.add_child(layer)
		layer.owner = root

		var cells_set: Dictionary = {}
		var coords = tiles_dict.get(tid, [])
		if typeof(coords) == TYPE_ARRAY:
			for item in coords:
				if typeof(item) == TYPE_ARRAY and item.size() >= 2:
					cells_set[Vector2i(int(item[0]), int(item[1]))] = true
		for cell: Vector2i in cells_set.keys():
			_set_autotiled_cell(layer, cell, cells_set)

	# 3. Liquid TileMapLayer (Water / Lava / Oil), if any liquid tiles exist.
	var liquids_dict: Dictionary = data.get("liquids", {})
	var has_liquids := false
	for lid in liquids_dict.keys():
		var arr = liquids_dict[lid]
		if typeof(arr) == TYPE_ARRAY and not arr.is_empty():
			has_liquids = true
			break
	if has_liquids:
		var water_layer := TileMapLayer.new()
		water_layer.name = "Water"
		water_layer.scale = EditorCatalog.TILEMAP_SCALE
		water_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		water_layer.tile_set = load(EditorCatalog.LIQUIDS_TILESET)
		root.add_child(water_layer)
		water_layer.owner = root
		for lid in liquids_dict.keys():
			var l_spec := EditorCatalog.get_liquid_spec(str(lid))
			if l_spec.is_empty():
				continue
			var src_id: int = l_spec["source_id"]
			var l_cells: Dictionary = {}
			for item in liquids_dict[lid]:
				if typeof(item) == TYPE_ARRAY and item.size() >= 2:
					l_cells[Vector2i(int(item[0]), int(item[1]))] = true
			for cell: Vector2i in l_cells.keys():
				var atlas_y := 1 if l_cells.has(cell + Vector2i(0, -1)) else 0
				water_layer.set_cell(cell, src_id, Vector2i(0, atlas_y), 0)

	# 4. Containers for gameplay objects.
	var moving_root := _make_container(root, "MovingPlatforms")
	var traps_root := _make_container(root, "Traps")
	var mechanics_root := _make_container(root, "Mechanics")
	var cards_root := _make_container(root, "Cards")
	var decor_root := _make_container(root, "Decorations")
	var wip_root := _make_container(root, "Unimplemented")

	# 5. Moving platforms (custom 2-point MovingPlatformEx).
	var mp_idx := 1
	for m in data.get("moving_platforms", []):
		if typeof(m) != TYPE_DICTIONARY:
			continue
		var mp_scene := load(EditorCatalog.MOVING_PLATFORM_SCENE) as PackedScene
		var mp := mp_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as MovingPlatformEx
		var a_arr = m.get("a", [256, 480])
		var b_arr = m.get("b", [512, 480])
		var a := Vector2(float(a_arr[0]), float(a_arr[1]))
		var b := Vector2(float(b_arr[0]), float(b_arr[1]))
		var t_spec := EditorCatalog.get_theme_spec(str(m.get("theme", theme_id)))
		mp.name = "MovingPlatform_%d" % mp_idx
		mp_idx += 1
		mp.position = a
		mp.atlasTexture = t_spec["terrain_png"]
		mp.width = int(m.get("width", 5))
		mp.travelTime = float(m.get("travel_time", 2.0))
		mp.holdTime = float(m.get("hold_time", 0.5))
		mp.startAction = MovingPlatformEx.Action.HOLDING_A
		mp.startActionTimer = 0.0
		moving_root.add_child(mp)
		mp.owner = root
		root.set_editable_instance(mp, true)
		(mp.get_node("Point A") as Node2D).position = Vector2.ZERO
		(mp.get_node("Point B") as Node2D).position = (b - a) / mp.scale

	# 6. Legacy spikes list (backwards compatible with v1 custom_levels JSON).
	var spike_idx := 1
	for s in data.get("spikes", []):
		if typeof(s) != TYPE_DICTIONARY:
			continue
		var sp_scene := load(EditorCatalog.SPIKE_SCENE) as PackedScene
		var sp := sp_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
		var p_arr = s.get("pos", [304, 496])
		sp.name = "Spike_%d" % spike_idx
		spike_idx += 1
		sp.position = Vector2(float(p_arr[0]), float(p_arr[1]))
		sp.rotation_degrees = float(s.get("rot_deg", 0))
		traps_root.add_child(sp)
		sp.owner = root

	# 7. Generalized scene assets (all traps, 2-point traps, mechanics, preset moving platforms, decorations).
	var asset_idx := 1
	for item in data.get("scene_assets", []):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var asset_id := str(item.get("asset_id", ""))
		var spec := EditorCatalog.get_scene_asset_spec(asset_id)
		if spec.is_empty():
			continue
		var packed_item := load(str(spec["scene"])) as PackedScene
		if packed_item == null:
			continue
		var inst := packed_item.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
		inst.name = "%s_%d" % [asset_id.to_pascal_case(), asset_idx]
		asset_idx += 1

		var parent_node := traps_root
		match str(spec.get("category", "Traps")):
			"MovingPlatforms":
				parent_node = moving_root
			"Mechanics":
				parent_node = mechanics_root
			"Decorations":
				parent_node = decor_root
			_:
				parent_node = traps_root

		if bool(spec.get("two_point", false)):
			var a_arr = item.get("a", [256, 480])
			var b_arr = item.get("b", [448, 480])
			var a := Vector2(float(a_arr[0]), float(a_arr[1]))
			var b := Vector2(float(b_arr[0]), float(b_arr[1]))
			inst.position = a
			parent_node.add_child(inst)
			inst.owner = root
			root.set_editable_instance(inst, true)
			if inst.has_node("PointA"):
				(inst.get_node("PointA") as Node2D).position = Vector2.ZERO
			if inst.has_node("PointB"):
				(inst.get_node("PointB") as Node2D).position = b - a
		else:
			var p_arr = item.get("pos", [256, 480])
			inst.position = Vector2(float(p_arr[0]), float(p_arr[1]))
			inst.rotation_degrees = float(item.get("rot_deg", 0))
			parent_node.add_child(inst)
			inst.owner = root

	# 8. Cards.
	var card_idx := 1
	for c in data.get("cards", []):
		if typeof(c) != TYPE_DICTIONARY:
			continue
		var c_spec := EditorCatalog.get_card_spec(str(c.get("animal", "FROG")))
		var c_scene := load(c_spec["scene"]) as PackedScene
		var card := c_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
		var p_arr = c.get("pos", [256, 448])
		card.name = "%sCard_%d" % [c_spec["label"], card_idx]
		card_idx += 1
		card.position = Vector2(float(p_arr[0]), float(p_arr[1]))
		card.scale = EditorCatalog.CARD_WORLD_SCALE
		cards_root.add_child(card)
		card.owner = root

	# 9. Unimplemented WIP asset placeholders (Sprite2D with real first-frame sprite).
	var wip_idx := 1
	for w in data.get("unimplemented", []):
		if typeof(w) != TYPE_DICTIONARY:
			continue
		var wip_id := str(w.get("wip_id", ""))
		var w_spec := EditorCatalog.get_unimplemented_spec(wip_id)
		if w_spec.is_empty():
			continue
		var sp := Sprite2D.new()
		sp.name = "%s_%d" % [wip_id.to_pascal_case(), wip_idx]
		wip_idx += 1
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.texture = load(w_spec["texture"])
		sp.region_enabled = true
		sp.region_rect = w_spec["region"]
		sp.scale = Vector2(2, 2)
		var p_arr = w.get("pos", [256, 480])
		sp.position = Vector2(float(p_arr[0]), float(p_arr[1]))
		sp.rotation_degrees = float(w.get("rot_deg", 0))
		sp.set_meta("wip_asset", wip_id)
		wip_root.add_child(sp)
		sp.owner = root

	# Remove empty optional containers so the exported .tscn stays super clean.
	for container in [moving_root, traps_root, mechanics_root, decor_root, wip_root]:
		if container.get_child_count() == 0:
			root.remove_child(container)
			container.free()

	# 10. ExitPortal, SpawnPoint (+ CameraPosition), and LevelKillzone.
	var portal_scene := load(EditorCatalog.PORTAL_SCENE) as PackedScene
	var exit_portal := portal_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	exit_portal.name = "ExitPortal"
	var ex_arr = data.get("exit", [map_px.x - 160.0, map_px.y - 64.0])
	exit_portal.position = Vector2(float(ex_arr[0]), float(ex_arr[1]))
	root.add_child(exit_portal)
	exit_portal.owner = root

	var spawn := Marker2D.new()
	spawn.name = "SpawnPoint"
	var sp_arr = data.get("spawn", [128.0, map_px.y - 108.0])
	spawn.position = Vector2(float(sp_arr[0]), float(sp_arr[1]))
	root.add_child(spawn)
	spawn.owner = root

	var cam_pos := Marker2D.new()
	cam_pos.name = "CameraPosition"
	cam_pos.position = Vector2(map_px.x * 0.5, map_px.y * 0.5 + 80.0) - spawn.position
	spawn.add_child(cam_pos)
	cam_pos.owner = root

	var kz_scene := load(EditorCatalog.KILLZONE_SCENE) as PackedScene
	var kz := kz_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Area2D
	kz.name = "LevelKillzone"
	kz.position = Vector2(map_px.x * 0.5, map_px.y + 220.0)
	kz.scale = Vector2(maxf(map_px.x / 20.0, 64.0), 2.5)
	root.add_child(kz)
	kz.owner = root

	# Pack & save as .tscn!
	var packed := PackedScene.new()
	var pack_err := packed.pack(root)
	root.free()
	if pack_err != OK:
		return {"ok": false, "error": "Failed to pack level scene (code %d)." % pack_err}

	var abs_dir := ProjectSettings.globalize_path(LEVELS_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path := get_tscn_path(level_number)
	var save_err := ResourceSaver.save(packed, out_path)
	if save_err != OK:
		return {"ok": false, "error": "Failed to save .tscn to %s (code %d)." % [out_path, save_err]}
	return {"ok": true, "tscn_path": out_path, "size": size_spec["id"]}


static func _make_container(root: Node2D, node_name: String) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	root.add_child(n)
	n.owner = root
	return n


static func _set_autotiled_cell(layer: TileMapLayer, cell: Vector2i, cells_set: Dictionary) -> void:
	var has_up := cells_set.has(cell + Vector2i(0, -1))
	var has_down := cells_set.has(cell + Vector2i(0, 1))
	var has_left := cells_set.has(cell + Vector2i(-1, 0))
	var has_right := cells_set.has(cell + Vector2i(1, 0))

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
