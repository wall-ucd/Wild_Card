class_name EffectDisplay
extends Control

const BAR_X_POS = 100
const BAR_Y_POS = 860 # above the (taller) cards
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
		# lasting buffs get a ring that empties as the buff runs out
		Globals.animal_type.CAT:
			color = Color(0xFFFF50FF)
			updateCallable = func(): return (player.speedCount / player.SPEED_DURATION)
		Globals.animal_type.MOUSE:
			color = Color(0xFF80B0FF)
			updateCallable = func(): return (player.shrunkCount / player.SHRINK_DURATION)
		Globals.animal_type.SNAIL:
			color = Color(0xB080FFFF)
			updateCallable = func(): return (player.speedCount / player.SPEED_DURATION)
		Globals.animal_type.BAT:
			color = Color(0x8000A0FF)
			updateCallable = func(): return (player.glideCount / player.GLIDE_DURATION)
		_:
			return # instant abilities (frog, bunny, hedgehog, spider, axolotl) have no ring
	# end switch
# end function
	
	var newEffect = effectBar.instantiate()
	var newEffectY = BAR_Y_POS - (BAR_Y_DELTA * effects.size())
	newEffect.init(Vector2(BAR_X_POS, newEffectY), animal, color, updateCallable)
	effects.push_back(newEffect)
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
