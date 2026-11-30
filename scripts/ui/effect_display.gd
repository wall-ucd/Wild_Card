class_name EffectDisplay
extends Control

const BAR_X_POS = 100
const BAR_Y_POS = 900
const BAR_Y_DELTA = 200
var effects : Array[EffectBar]
var effectBar := preload("res://scenes/ui/effect_bar.tscn")

func clearEffects() -> void:
	# Free the cards
	for e in effects:
		e.queue_free()
	
	# Empty the array
	effects.clear()

func addEffect(animal : Globals.animal_type) -> void:
	var updateCallable : Callable
	var color : Color
	var player = %Player
	
	match animal:
		Globals.animal_type.FROG:
			color = Color(0x00FF80FF)
			updateCallable = func(): return (player.jumpCount / player.JUMP_DURATION)
		Globals.animal_type.CAT:
			color = Color(0xFFFF50FF)
			updateCallable = func(): return (player.speedCount / player.SPEED_DURATION)
		Globals.animal_type.HEDGEHOG:
			color = Color(0xA04000FF)
			updateCallable = func(): return (player.dashCount / player.DASH_DURATION)
		Globals.animal_type.BUNNY:
			return
		Globals.animal_type.SNAIL:
			return
		Globals.animal_type.MOUSE:
			return
		Globals.animal_type.AXOLOTL:
			return
		Globals.animal_type.BAT:
			color = Color(0x8000A0FF)
			updateCallable = func(): return (player.glideCount / player.GLIDE_DURATION)
	# end switch
# end function
	
	var newEffect = effectBar.instantiate()
	var newEffectY = BAR_Y_POS - (BAR_Y_DELTA * effects.size())
	newEffect.init(Vector2(BAR_X_POS, newEffectY), animal, color, updateCallable)
	effects.push_back(newEffect)
	print("num effects: ", effects.size())
	add_child(newEffect)

func removeEffect(animal : Globals.animal_type):
	for e in effects.size():
		if effects[e].animal == animal:
			effects[e].queue_free()
			effects.remove_at(e)
			break
		# end if
	# end for
	updateBarPositions()
# end function

func updateBarPositions() -> void:
	for i in effects.size():
		var effectY := BAR_Y_POS - (BAR_Y_DELTA * i)
		effects[i].position.y = effectY
	# end for
# end function

func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
