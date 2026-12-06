extends SceneTree

# Run: godot --headless --path . --script res://tests/levels/level_editor_test.gd --quit-after 600

const TEST_LEVEL_NUM := 9999


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	# 1. Verify number-only validation and catalog completeness.
	assert(not CustomLevelStore.validate_level_number("")["ok"])
	assert(not CustomLevelStore.validate_level_number("abc")["ok"])
	assert(not CustomLevelStore.validate_level_number("level1")["ok"])
	assert(not CustomLevelStore.validate_level_number("-5")["ok"])
	assert(not CustomLevelStore.validate_level_number("0")["ok"])
	assert(CustomLevelStore.validate_level_number("17")["ok"])
	assert(CustomLevelStore.validate_level_number("17")["number"] == 17)
	assert(EditorCatalog.TRAPS.size() >= 8)
	assert(EditorCatalog.MECHANICS.size() >= 4)
	assert(EditorCatalog.CARDS.size() == 9)
	assert(EditorCatalog.get_decorations().size() >= 30)
	assert(EditorCatalog.UNIMPLEMENTED.size() >= 15)

	# 2. Verify Menu scene has LevelEditor button & LevelSelect CustomToggle.
	var menu = (load("res://menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await _frames(2)
	assert(menu.has_node("TitleScreen/LevelEditor"))
	assert(menu.has_node("LevelSelect/CustomToggle"))
	menu.get_node("LevelSelect").toggleCustomView()
	assert(menu.get_node("LevelSelect").showingCustom)
	menu.get_node("LevelSelect").toggleCustomView()
	assert(not menu.get_node("LevelSelect").showingCustom)
	menu.queue_free()
	await _frames(2)

	# 3. Instantiate Level Editor and test all 6 burger menus open & populate cleanly.
	var editor = (load("res://scenes/editor/level_editor.tscn") as PackedScene).instantiate()
	root.add_child(editor)
	await _frames(3)
	assert(editor.map_size_id == "small")
	assert(editor.theme_id == "grassland")
	for burger_id in ["platforms", "traps", "mechanics", "cards", "decor", "wip"]:
		editor._toggle_burger_menu(burger_id)
		assert(editor._drawer_panel.visible)
		assert(editor._drawer_content.get_child_count() > 0)
	editor._close_drawer()
	assert(not editor._drawer_panel.visible)

	# 4. Test terrain + liquid painting + Command Pattern Undo.
	var start_tile_count: int = editor._tile_map.size()
	var stroke_cmd := EditorCommands.PaintTilesCommand.new(editor, [
		{"cell": Vector2i(12, 14), "old_theme": "", "new_theme": "winter"},
		{"cell": Vector2i(13, 14), "old_theme": "", "new_theme": "winter"},
		{"cell": Vector2i(14, 14), "old_theme": "", "new_theme": "tropics"},
	])
	assert(editor._history.perform(stroke_cmd))
	assert(editor._tile_map.size() == start_tile_count + 3)
	assert(editor._history.undo())
	assert(editor._tile_map.size() == start_tile_count)

	assert(editor._history.perform(EditorCommands.PaintLiquidsCommand.new(editor, [
		{"cell": Vector2i(15, 18), "old_liquid": "", "new_liquid": "water"},
		{"cell": Vector2i(15, 19), "old_liquid": "", "new_liquid": "water"},
	])))
	assert(editor._liquid_map.size() == 2)
	assert(editor._history.undo())
	assert(editor._liquid_map.is_empty())

	# Populate rich level: tiles, water, moving platform, traps (1-click & 2-click), mechanics, card, decor, WIP sprite.
	assert(editor._history.perform(EditorCommands.PaintTilesCommand.new(editor, [
		{"cell": Vector2i(12, 15), "old_theme": "", "new_theme": "autumn"},
		{"cell": Vector2i(13, 15), "old_theme": "", "new_theme": "autumn"},
	])))
	assert(editor._history.perform(EditorCommands.PaintLiquidsCommand.new(editor, [
		{"cell": Vector2i(15, 18), "old_liquid": "", "new_liquid": "lava"},
	])))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "moving_platform",
		"a": Vector2(416, 480),
		"b": Vector2(672, 480),
		"width": 5,
		"travel_time": 2.0,
		"hold_time": 0.5,
		"theme": "autumn",
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "scene_asset",
		"asset_id": "spike",
		"pos": Vector2(560, 528),
		"rot_deg": 90,
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "scene_asset",
		"asset_id": "moving_shuriken_trap",
		"a": Vector2(320, 320),
		"b": Vector2(576, 320),
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "scene_asset",
		"asset_id": "arrow_shooter_trap",
		"pos": Vector2(720, 320),
		"rot_deg": 180,
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "scene_asset",
		"asset_id": "duration_boost",
		"pos": Vector2(480, 384),
		"rot_deg": 0,
	})))
	var first_decor_id: String = EditorCatalog.get_decorations()[0]["id"]
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "scene_asset",
		"asset_id": first_decor_id,
		"pos": Vector2(224, 576),
		"rot_deg": 0,
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "unimplemented",
		"wip_id": "wip_bomb",
		"pos": Vector2(640, 416),
		"rot_deg": 0,
	})))
	assert(editor._history.perform(EditorCommands.PlaceObjectCommand.new(editor, {
		"kind": "card",
		"animal": "FROG",
		"pos": Vector2(128, 512),
	})))
	assert(editor._objects.size() == 8)

	# Test Delete + Undo and Clear + Undo.
	var card_uid: int = editor._find_object_uid_at(Vector2(128, 512))
	assert(card_uid >= 0)
	assert(editor._history.perform(EditorCommands.DeleteObjectCommand.new(editor, card_uid)))
	assert(editor._objects.size() == 7)
	assert(editor._history.undo())
	assert(editor._objects.size() == 8)

	editor._on_clear_pressed()
	assert(editor._tile_map.is_empty())
	assert(editor._objects.is_empty())
	assert(editor._history.undo())
	assert(editor._objects.size() == 8)

	# 5. Test Save -> writes BOTH custom_levels/level_9999.json AND scenes/levels/level9999.tscn!
	var test_json := CustomLevelStore.make_path_for_number(TEST_LEVEL_NUM)
	var test_tscn := LevelSceneExporter.get_tscn_path(TEST_LEVEL_NUM)
	for p in [test_json, test_tscn]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

	var save1 := CustomLevelStore.save_level(TEST_LEVEL_NUM, editor.export_level_dict(), false)
	assert(save1["ok"])
	assert(FileAccess.file_exists(test_json))
	assert(FileAccess.file_exists(test_tscn))
	var save_dup := CustomLevelStore.save_level(TEST_LEVEL_NUM, editor.export_level_dict(), false)
	assert(not save_dup["ok"] and save_dup.get("exists", false))

	# Verify the exported .tscn loads cleanly and preserves MovingPlatform Point B, MovingShuriken PointB, Cards, WIP, etc.!
	var packed_exported := ResourceLoader.load(test_tscn, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	assert(packed_exported != null)
	var inst_level := packed_exported.instantiate() as Node2D
	assert(inst_level != null)
	assert(inst_level.has_node("SpawnPoint"))
	assert(inst_level.has_node("SpawnPoint/CameraPosition"))
	assert(inst_level.has_node("ExitPortal"))
	assert(inst_level.has_node("LevelKillzone"))
	assert(inst_level.has_node("Background/Parallax"))
	assert(inst_level.has_node("Water"))
	assert(inst_level.has_node("MovingPlatforms/MovingPlatform_1"))
	var exp_mp: Node2D = inst_level.get_node("MovingPlatforms/MovingPlatform_1")
	assert((exp_mp.get_node("Point B") as Node2D).position.distance_to(Vector2(128, 0)) < 1.0)
	assert(inst_level.has_node("Traps"))
	assert(inst_level.get_node("Traps").get_child_count() == 3)
	assert(inst_level.has_node("Mechanics"))
	assert(inst_level.has_node("Cards"))
	assert(inst_level.has_node("Decorations"))
	assert(inst_level.has_node("Unimplemented"))
	inst_level.free()

	# 6. Test Small map fixed camera + Play mode card pickup + moving platform + HUD clearance.
	editor.start_play_mode()
	await _frames(10)
	assert(editor._is_playing)
	assert(editor._player != null and editor._player.name == "Player")
	assert(editor._card_display.hasCard(Globals.animal_type.FROG))
	var found_moved_platform := false
	for uid in editor._objects.keys():
		if editor._objects[uid]["kind"] == "moving_platform":
			var mp: MovingPlatformEx = editor._objects[uid]["node"]
			assert(mp.get_node("Collision").position.length() > 1.0)
			found_moved_platform = true
	assert(found_moved_platform)
	var vp_h: float = editor.camera._get_viewport_size().y
	var small_bottom_screen_y: float = (640.0 - editor.camera.global_position.y) * editor.camera.zoom.y + vp_h * 0.5
	assert(small_bottom_screen_y <= vp_h - EditorCamera2D.HUD_BOTTOM_SCREEN_PX + 2.0)

	# 7. Test Big map Obscura 2D PushBox follow camera + bottom HUD clearance.
	editor.stop_play_mode()
	await _frames(2)
	editor._on_size_selected("big")
	assert(editor.map_size_id == "big")
	editor.start_play_mode()
	await _frames(3)
	var cam_before_x: float = editor.camera.global_position.x
	editor._player.global_position = Vector2(2200.0, 1280.0)
	editor._player.velocity = Vector2(400.0, 200.0)
	await _frames(10)
	assert(editor.camera.global_position.x > cam_before_x + 400.0)
	var big_bottom_screen_y: float = (EditorCatalog.get_map_pixel_size("big").y - editor.camera.global_position.y) * editor.camera.zoom.y + vp_h * 0.5
	assert(big_bottom_screen_y <= vp_h - EditorCamera2D.HUD_BOTTOM_SCREEN_PX + 2.0)

	# Clean up temporary test files.
	for p in [test_json, test_tscn]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	editor.stop_play_mode()
	var music := root.get_node_or_null("MusicManager")
	if music and music.has_method("stop"):
		music.stop()
	editor.queue_free()
	await _frames(4)
	print("PASS: Level Editor (.tscn export to scenes/levels/, 6 burger menus, all traps/mechanics/decor/WIP/liquids, Obscura 2D camera, Command Pattern Undo)")
	quit()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
