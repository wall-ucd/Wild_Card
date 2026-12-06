class_name JumpCommand
extends Command


func execute(character: Character) -> Status:
	if character.jumpEligible:
		character.velocity.y = character.jump_velocity
		character.jumping = true
		
		if character is Player:
			var player: Player = character
			if player.jumpBoost:
				player.jumpBoost = false
				player.jumpCount = player.JUMP_DURATION
				player.apply_buff_speeds()
	else:
		character.jumpStored = true
	return Status.DONE
