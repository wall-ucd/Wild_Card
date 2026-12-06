class_name DoubleJumpCommand
extends Command


func execute(character: Character) -> Status:
	if !character.gliding:
		character.velocity.y = character.DEFAULT_JUMP_VELOCITY
		character.jumping = true
	return Status.DONE
