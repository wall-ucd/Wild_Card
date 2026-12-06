class_name EditorCommands
extends RefCounted

# Concrete EditorCommand implementations for Undo support across all editor actions.


class PaintTilesCommand extends EditorCommand:
	# Records an entire brush stroke (one or more cells) so one Undo reverts the whole stroke.
	# Each change entry: {"cell": Vector2i, "old_theme": String, "new_theme": String}
	var _editor: Node
	var _changes: Array[Dictionary]

	func _init(editor: Node, changes: Array[Dictionary]) -> void:
		_editor = editor
		_changes = changes

	func execute() -> bool:
		if _changes.is_empty():
			return false
		for entry in _changes:
			_editor.apply_tile_cell(entry["cell"], entry["new_theme"])
		_editor.refresh_autotiles_for_entries(_changes)
		return true

	func undo() -> void:
		for i in range(_changes.size() - 1, -1, -1):
			var entry := _changes[i]
			_editor.apply_tile_cell(entry["cell"], entry["old_theme"])
		_editor.refresh_autotiles_for_entries(_changes)


class PaintLiquidsCommand extends EditorCommand:
	# Records an entire liquid brush stroke (water / lava / oil) so one Undo reverts it.
	# Each entry: {"cell": Vector2i, "old_liquid": String, "new_liquid": String}
	var _editor: Node
	var _changes: Array[Dictionary]

	func _init(editor: Node, changes: Array[Dictionary]) -> void:
		_editor = editor
		_changes = changes

	func execute() -> bool:
		if _changes.is_empty():
			return false
		for entry in _changes:
			_editor.apply_liquid_cell(entry["cell"], entry["new_liquid"])
		_editor.refresh_liquid_cells(_changes)
		return true

	func undo() -> void:
		for i in range(_changes.size() - 1, -1, -1):
			var entry := _changes[i]
			_editor.apply_liquid_cell(entry["cell"], entry["old_liquid"])
		_editor.refresh_liquid_cells(_changes)


class PlaceObjectCommand extends EditorCommand:
	var _editor: Node
	var _obj_data: Dictionary
	var _uid: int = -1

	func _init(editor: Node, obj_data: Dictionary) -> void:
		_editor = editor
		_obj_data = obj_data.duplicate(true)

	func execute() -> bool:
		_uid = _editor.add_object_from_data(_obj_data)
		return _uid >= 0

	func undo() -> void:
		if _uid >= 0:
			_editor.remove_object_by_uid(_uid)


class DeleteObjectCommand extends EditorCommand:
	var _editor: Node
	var _uid: int
	var _saved_data: Dictionary = {}

	func _init(editor: Node, uid: int) -> void:
		_editor = editor
		_uid = uid

	func execute() -> bool:
		_saved_data = _editor.get_object_data_by_uid(_uid)
		if _saved_data.is_empty():
			return false
		return _editor.remove_object_by_uid(_uid)

	func undo() -> void:
		if not _saved_data.is_empty():
			_editor.add_object_from_data(_saved_data, _uid)


class MoveMarkerCommand extends EditorCommand:
	var _editor: Node
	var _marker_kind: String
	var _old_pos: Vector2
	var _new_pos: Vector2

	func _init(editor: Node, marker_kind: String, old_pos: Vector2, new_pos: Vector2) -> void:
		_editor = editor
		_marker_kind = marker_kind
		_old_pos = old_pos
		_new_pos = new_pos

	func execute() -> bool:
		if _old_pos.is_equal_approx(_new_pos):
			return false
		_editor.set_marker_position(_marker_kind, _new_pos)
		return true

	func undo() -> void:
		_editor.set_marker_position(_marker_kind, _old_pos)


class SnapshotCommand extends EditorCommand:
	# Used by Clear Map and Map Resize so both can be undone cleanly in one step.
	var _editor: Node
	var _before: Dictionary
	var _after: Dictionary

	func _init(editor: Node, before_state: Dictionary, after_state: Dictionary) -> void:
		_editor = editor
		_before = before_state.duplicate(true)
		_after = after_state.duplicate(true)

	func execute() -> bool:
		_editor.apply_level_dict(_after, false)
		return true

	func undo() -> void:
		_editor.apply_level_dict(_before, false)


class ChangeThemeCommand extends EditorCommand:
	var _editor: Node
	var _old_theme: String
	var _new_theme: String

	func _init(editor: Node, old_theme: String, new_theme: String) -> void:
		_editor = editor
		_old_theme = old_theme
		_new_theme = new_theme

	func execute() -> bool:
		if _old_theme == _new_theme:
			return false
		_editor.apply_theme(_new_theme)
		return true

	func undo() -> void:
		_editor.apply_theme(_old_theme)
