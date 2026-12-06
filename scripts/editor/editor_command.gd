@abstract class_name EditorCommand
extends RefCounted

# Base Command for the Level Editor undo stack (recycled from the ECS 179 ElkSong Command Pattern).

@abstract func execute() -> bool
@abstract func undo() -> void
