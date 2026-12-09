class_name Card
extends Control

signal useCard(animal : Globals.animal_type)
signal removeCard(cardInstance : Card)

const HOVER_SCALE_MIN : float = 2
const HOVER_SCALE_MAX : float = 2.25
const HOVER_SCALE_DELTA : float = 10
const DEFAULT_MODULATE : Color = Color(1,1,1,1)
const INVALID_MODULATE : Color = Color(0.75,0.4,0.4,1)

const HOVER_COOLDOWN_MS = 200
static var last_card_click_time: int = -1000

var animal : Globals.animal_type
var quantity : int = 1
var canUse : bool = true
var hoverScale: float = HOVER_SCALE_MIN
var externScale: float = 1.0
var _shake_tween: Tween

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

# Decrement the card count and update the displayed badge.
func decrement() -> void:
	# decrement counter
	quantity -= 1
	
	# update label text
	updateText()
	
func updateText() -> void:
	$Front/CountBadge/CountLabel.text = str(quantity)

func signalCardPressed() -> void:
	last_card_click_time = Time.get_ticks_msec()
	$HoverSound.stop()

	var display := get_parent() as CardDisplay
	if !canUse or (display != null and not display.canUse(animal)):
		shake()
		return
	playClickSound()
	
	# Emit signal
	useCard.emit(animal)
	
	# Remove one from card quantity
	decrement()
	if quantity == 0:
		removeCard.emit(self)

func shake() -> void:
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	_shake_tween = create_tween()
	for x in [4.0, -4.0, 3.0, -2.0, 0.0]:
		_shake_tween.tween_property($Front, "position:x", x, 0.04)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Button.focus_mode = Control.FOCUS_NONE
	$Button.pressed.connect(signalCardPressed)
	$Button.mouse_entered.connect(playHoverSound)


func playHoverSound() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	if Time.get_ticks_msec() - last_card_click_time < HOVER_COOLDOWN_MS:
		return
	$HoverSound.play()


func playClickSound() -> void:
	if $ClickSound.stream == null:
		return
	# Play outside the card so consuming its last copy does not cut off audio.
	var sound := AudioStreamPlayer.new()
	sound.stream = $ClickSound.stream
	sound.bus = $ClickSound.bus
	sound.volume_db = $ClickSound.volume_db
	sound.pitch_scale = $ClickSound.pitch_scale
	get_parent().add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Handle Card Scaling
	if $Button.is_hovered():
		hoverScale = move_toward(hoverScale, HOVER_SCALE_MAX, delta * HOVER_SCALE_DELTA)
	else:
		hoverScale = move_toward(hoverScale, HOVER_SCALE_MIN, delta * HOVER_SCALE_DELTA)
	scale = hoverScale * externScale * Vector2.ONE
