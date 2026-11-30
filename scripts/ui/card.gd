class_name Card
extends Control

signal useCard(animal : Globals.animal_type)
signal removeCard(cardInstance : Card)

const HOVER_SCALE_MIN : float = 2
const HOVER_SCALE_MAX : float = 2.25
const HOVER_SCALE_DELTA : float = 10
const DEFAULT_MODULATE : Color = Color(1,1,1,1)
const INVALID_MODULATE : Color = Color(0.75,0.4,0.4,1)

var animal : Globals.animal_type
var quantity : int = 1
var canUse : bool = true
var hoverScale = HOVER_SCALE_MIN

func setCanUse(newVal : bool):
	canUse = newVal
	if canUse:
		modulate = DEFAULT_MODULATE
	else:
		modulate = INVALID_MODULATE

func setXPos(newXPos : float) -> void:
	position.x = newXPos

func initialize(type : Globals.animal_type, xPos : float):
	animal = type
	setXPos(xPos)

func increment() -> void:
	# increment counter
	quantity += 1

	# update label text
	updateText()

# Return true if the card has been used up
func decrement() -> void:
	# decrement counter
	quantity -= 1
	
	# update label text
	updateText()
	
func updateText() -> void:
	$Front/CountBadge/CountLabel.text = str(quantity)

func signalCardPressed():
	# The card isn't used up if its ability can't be used right now (it's tinted red then,
	# e.g. the frog's high jump in mid-air): give it a little wiggle instead
	var display := get_parent() as CardDisplay
	if !canUse or (display and not display.canUse(animal)):
		shake()
		return
	
	# Emit signal
	useCard.emit(animal)
	
	# Remove one from card quantity
	decrement()
	if quantity == 0:
		removeCard.emit(self)

# Little side-to-side wiggle: "can't use that right now"
func shake() -> void:
	var tween := create_tween()
	for x in [4.0, -4.0, 3.0, -2.0, 0.0]:
		tween.tween_property($Front, "position:x", x, 0.04)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Button.pressed.connect(signalCardPressed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Handle Card Scaling
	if $Button.is_hovered():
		hoverScale = move_toward(hoverScale, HOVER_SCALE_MAX, delta * HOVER_SCALE_DELTA)
	else:
		hoverScale = move_toward(hoverScale, HOVER_SCALE_MIN, delta * HOVER_SCALE_DELTA)
	scale = hoverScale * Vector2(1,1)
