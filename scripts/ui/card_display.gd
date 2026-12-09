class_name CardDisplay
extends Control

@export var cardSpacing := 210
@export var maxCardsBeforeShrinking := 1

signal useAbility(animal : Globals.animal_type)
var canUseCheck : Callable
var cards : Array[Card]
var abilityUsable : Array[bool]
# The card scene for each animal (they're in scenes/cards/ui/)
var cardScenes = {
	Globals.animal_type.FROG: preload("res://scenes/cards/ui/frog_ui_card.tscn"),
	Globals.animal_type.CAT: preload("res://scenes/cards/ui/cat_ui_card.tscn"),
	Globals.animal_type.HEDGEHOG: preload("res://scenes/cards/ui/hedgehog_ui_card.tscn"),
	Globals.animal_type.BUNNY: preload("res://scenes/cards/ui/bunny_ui_card.tscn"),
	Globals.animal_type.SNAIL: preload("res://scenes/cards/ui/snail_ui_card.tscn"),
	Globals.animal_type.MOUSE: preload("res://scenes/cards/ui/mouse_ui_card.tscn"),
	Globals.animal_type.AXOLOTL: preload("res://scenes/cards/ui/axolotl_ui_card.tscn"),
	Globals.animal_type.BAT: preload("res://scenes/cards/ui/bat_ui_card.tscn"),
	Globals.animal_type.SPIDER: preload("res://scenes/cards/ui/spider_ui_card.tscn"),
}

func adjustCardPositions() -> void:
	var card_scale := getScale()
	for i in cards.size():
		cards[i].setXPos(cardSpacing * i * card_scale)
		cards[i].externScale = card_scale

# Gets the adjusted scale, for when the number of cards exceeds cardsBeforeShrinking
func getScale() -> float:
	if cards.size() <= maxCardsBeforeShrinking:
		return 1
	return float(maxCardsBeforeShrinking) / cards.size()
	

func addCard(type : Globals.animal_type) -> void:
	# Check if card of type already exists
	for i in cards.size():
		if cards[i].animal == type:
			cards[i].increment()
			return
	
	# Create a new card
	var instance := cardScenes[type].instantiate() as Card
	var x := cardSpacing * cards.size()
	instance.initialize(type, x)
	cards.push_back(instance)
	add_child(instance)
	
	# Connect signals
	instance.removeCard.connect(removeCard)
	instance.useCard.connect(useCard)

	# Adjust positions
	adjustCardPositions()

func clearHand() -> void:
	# Free the cards
	for c in cards:
		c.queue_free()
	
	# Empty the array
	cards.clear()

func removeCard(cardInstance : Card):
	cards.erase(cardInstance)
	cardInstance.queue_free()
	adjustCardPositions()

func hasCard(animal : Globals.animal_type) -> bool:
	for c in cards:
		if c.animal == animal and c.quantity > 0:
			return true
	return false

func useCardByHotkey(animal : Globals.animal_type) -> void:
	for c in cards:
		if c.animal == animal and c.quantity > 0:
			c.signalCardPressed()
			return

func canUse(animal : Globals.animal_type) -> bool:
	return not canUseCheck.is_valid() or canUseCheck.call(animal)

func useCard(animal : Globals.animal_type):
	useAbility.emit(animal)

func setAbilityUsability(type : Globals.animal_type, val : bool):
	abilityUsable[type] = val

func updateCardUsability(card : Card):
	var animal := card.animal
	var usable := abilityUsable[animal]
	card.setCanUse(usable)

func resetAbilityUsability():
	for i in abilityUsable.size():
		abilityUsable[i] = true

func _ready() -> void:
	abilityUsable.resize(Globals.animal_type.size())
	abilityUsable.fill(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	for c in cards:
		updateCardUsability(c)
	
func _draw() -> void:
	pass
