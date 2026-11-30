extends Node

func useAbility(type : Globals.animal_type):
	%Player.use_ability(type)

func onCardPickup(type : Globals.animal_type):
	%UI.addCard(type)

func onDeath():
	%UI.incrementAttempts()
	%UI.clearHand()
	%UI.resetAbilityUsability()
	clearEffects()

# A new level: clear the hand, card tints and buff rings, but don't count an attempt.
func onLevelChange():
	%UI.clearHand()
	%UI.resetAbilityUsability()
	clearEffects()

func setAbilityUsability(type : Globals.animal_type, val : bool) -> void:
	%UI.setAbilityUsability(type, val)

func addEffect(animal : Globals.animal_type) -> void:
	%UI.addEffect(animal)

func removeEffect(animal : Globals.animal_type) -> void:
	%UI.removeEffect(animal)

func clearEffects() -> void:
	%UI.clearEffects()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Player
	%Player/CardsToPickupManager.card_pickup.connect(onCardPickup)
	%Player.died_and_respawned.connect(onDeath)
	%Player.setAbilityUsability.connect(setAbilityUsability)
	%Player.addEffect.connect(addEffect)
	%Player.removeEffect.connect(removeEffect)
	
	# UI
	%UI/CardDisplay.useAbility.connect(useAbility)
	%UI/CardDisplay.canUseCheck = %Player.can_use_ability
