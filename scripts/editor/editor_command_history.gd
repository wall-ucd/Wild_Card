class_name EditorCommandHistory
extends RefCounted

# Undo stack managing EditorCommand instances (recycled Command Pattern).

signal history_changed

const MAX_HISTORY := 100

var _undo_stack: Array[EditorCommand] = []


func perform(cmd: EditorCommand) -> bool:
	if cmd == null:
		return false
	if not cmd.execute():
		return false
	_undo_stack.append(cmd)
	if _undo_stack.size() > MAX_HISTORY:
		_undo_stack.pop_front()
	history_changed.emit()
	return true


func undo() -> bool:
	if _undo_stack.is_empty():
		return false
	var cmd: EditorCommand = _undo_stack.pop_back()
	cmd.undo()
	history_changed.emit()
	return true


func can_undo() -> bool:
	return not _undo_stack.is_empty()


func size() -> int:
	return _undo_stack.size()


func clear() -> void:
	_undo_stack.clear()
	history_changed.emit()
