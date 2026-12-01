class_name SpeedBoostCommand
extends Command


func execute(character: Character) -> Status:
	character.speedBoost = true
	character.speedCount = character.SPEED_DURATION
	character.apply_buff_speeds()
	
	return Status.DONE
