class_name JumpBoostCommand
extends Command

func execute(character: Character) -> Status:
	character.jumpBoost = true
	character.jumpCount = character.JUMP_DURATION
	character.apply_buff_speeds()
	
	return Status.DONE
