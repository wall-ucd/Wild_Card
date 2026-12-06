class_name CustomLevelStore
extends RefCounted

# Saves and loads numbered custom levels:
# 1) Real Godot .tscn straight into res://scenes/levels/level<N>.tscn (for teammates & PRs)
# 2) Editable JSON into res://custom_levels/level_<N>.json (so the in-game Level Editor can reload it)

const REPO_DIR := "res://custom_levels"
const USER_DIR := "user://custom_levels"
const FILE_PREFIX := "level_"
const FILE_EXT := ".json"


static func validate_level_number(raw_text: String) -> Dictionary:
	var trimmed := raw_text.strip_edges()
	if trimmed.is_empty():
		return {"ok": false, "error": "Enter a level number (e.g. 17)."}
	if not trimmed.is_valid_int():
		return {"ok": false, "error": "Level name must be a number only (e.g. 17)."}
	for i in trimmed.length():
		var code := trimmed.unicode_at(i)
		if code < 48 or code > 57:
			return {"ok": false, "error": "Level name must be digits only (e.g. 17)."}
	var num := int(trimmed)
	if num <= 0:
		return {"ok": false, "error": "Level number must be 1 or greater."}
	return {"ok": true, "number": num}


static func get_save_dir() -> String:
	var abs_repo := ProjectSettings.globalize_path(REPO_DIR)
	if not abs_repo.is_empty() and DirAccess.make_dir_recursive_absolute(abs_repo) == OK:
		var probe := abs_repo.path_join(".write_probe")
		var f := FileAccess.open(probe, FileAccess.WRITE)
		if f != null:
			f.close()
			DirAccess.remove_absolute(probe)
			return REPO_DIR
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(USER_DIR))
	return USER_DIR


static func make_path_for_number(level_number: int, base_dir: String = "") -> String:
	var dir := base_dir if not base_dir.is_empty() else get_save_dir()
	return dir.path_join("%s%d%s" % [FILE_PREFIX, level_number, FILE_EXT])


static func level_exists(level_number: int) -> bool:
	var tscn_path := LevelSceneExporter.get_tscn_path(level_number)
	if FileAccess.file_exists(tscn_path):
		return true
	for entry in list_levels():
		if int(entry["number"]) == level_number:
			return true
	return false


static func save_level(level_number: int, data: Dictionary, allow_overwrite: bool = false) -> Dictionary:
	if level_number <= 0:
		return {"ok": false, "error": "Level number must be 1 or greater."}
	var save_dir := get_save_dir()
	var json_path := make_path_for_number(level_number, save_dir)
	var tscn_path := LevelSceneExporter.get_tscn_path(level_number)
	var exists_already := FileAccess.file_exists(json_path) or FileAccess.file_exists(tscn_path)
	if not allow_overwrite and exists_already:
		return {
			"ok": false,
			"exists": true,
			"path": json_path,
			"tscn_path": tscn_path,
			"error": "Level %d already exists (%s). Pick a new number or click Save again to overwrite." % [level_number, tscn_path],
		}

	var payload := data.duplicate(true)
	payload["version"] = 2
	payload["number"] = level_number
	var json_text := JSON.stringify(payload, "\t")
	var file := FileAccess.open(json_path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Could not write JSON file: " + json_path}
	file.store_string(json_text + "\n")
	file.close()

	# Also export directly to res://scenes/levels/level<N>.tscn when repo is writable.
	var exported_tscn := ""
	if save_dir == REPO_DIR:
		var exp_res := LevelSceneExporter.export_to_tscn(level_number, payload)
		if not exp_res["ok"]:
			return {"ok": false, "error": exp_res["error"], "path": json_path}
		exported_tscn = exp_res["tscn_path"]

	return {
		"ok": true,
		"path": json_path,
		"tscn_path": exported_tscn,
		"number": level_number,
	}


static func load_level(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


static func list_levels() -> Array[Dictionary]:
	var by_number: Dictionary = {}
	for dir_path in [REPO_DIR, USER_DIR]:
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.begins_with(FILE_PREFIX) and fname.ends_with(FILE_EXT):
				var num_str := fname.substr(FILE_PREFIX.length(), fname.length() - FILE_PREFIX.length() - FILE_EXT.length())
				var check := validate_level_number(num_str)
				if check["ok"]:
					var num: int = check["number"]
					if not by_number.has(num):
						by_number[num] = {
							"number": num,
							"path": dir_path.path_join(fname),
							"file_name": fname,
						}
			fname = dir.get_next()
		dir.list_dir_end()

	var numbers := by_number.keys()
	numbers.sort()
	var result: Array[Dictionary] = []
	for num in numbers:
		result.append(by_number[num])
	return result


static func next_available_number() -> int:
	var highest := 0
	for entry in list_levels():
		highest = maxi(highest, int(entry["number"]))
	# Also scan res://scenes/levels/level<N>.tscn so new levels default to e.g. 17 instead of 1!
	var dir := DirAccess.open(LevelSceneExporter.LEVELS_DIR)
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir() and fname.begins_with("level") and fname.ends_with(".tscn"):
				var mid := fname.substr(5, fname.length() - 10)
				var check := validate_level_number(mid)
				if check["ok"]:
					highest = maxi(highest, int(check["number"]))
			fname = dir.get_next()
		dir.list_dir_end()
	return highest + 1
