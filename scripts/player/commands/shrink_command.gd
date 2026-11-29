class_name ShrinkCommand
extends Command


func execute(character: Character) -> Status:
	character.shrunk = true
	character.scale = Vector2(0.5, 0.5)
	
	return Status.DONE
