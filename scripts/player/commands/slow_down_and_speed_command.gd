class_name SlowDownSpeedUpCommand
extends Command


func execute(character: Character) -> Status:
	character.speedBoost = true
	character.movement_speed = character.DEFAULT_MOVE_VELOCITY * 1.25
	Engine.time_scale = 0.5
	character.jumpBoost = true
	character.jump_velocity = character.jump_velocity * 1.2
	return Status.DONE
