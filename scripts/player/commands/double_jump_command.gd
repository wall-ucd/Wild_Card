class_name DoubleJumpCommand
extends Command


# jumps even while gliding, the glide comes back once the jump peaks
func execute(character: Character) -> Status:
	character.velocity.y = character.DEFAULT_JUMP_VELOCITY
	character.jumping = true
	return Status.DONE
