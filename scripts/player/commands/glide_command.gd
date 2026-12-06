class_name GlideCommand
extends Command


func execute(character: Character) -> Status:
	if !character.is_on_floor():
		character.gliding = true
		character.velocity.y = 0
		# use normal gravity so the glide is always the same
		@warning_ignore("integer_division")
		character.gravity = character.DEFAULT_GRAVITY / 12
	
	return Status.DONE
