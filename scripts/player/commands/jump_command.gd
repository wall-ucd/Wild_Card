class_name JumpCommand
extends Command


func execute(character: Character) -> Status:
	if character.jumpEligible:
		character.velocity.y = character.jump_velocity
		character.jumping = true
	else:
		character.jumpStored = true
	return Status.DONE
