class_name SlowDownSpeedUpCommand
extends Command

func execute(character: Character) -> Status:
	character.slowTime = true
	character.slowCount = character.SLOW_DURATION
	Engine.time_scale = 0.5
	character.apply_buff_speeds()
	return Status.DONE
