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
	%Player.on_death()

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

func goToMainMenu() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Player
	%Player/CardsToPickupManager.card_pickup.connect(onCardPickup)
	%Player.died_and_respawned.connect(onDeath)
	%Player.setAbilityUsability.connect(setAbilityUsability)
	%Player.addEffect.connect(addEffect)
	%Player.removeEffect.connect(removeEffect)
	%Player.hotkeyUseCard.connect(%UI/CardDisplay.useCardByHotkey)
	%Player.hotkeyModeChanged.connect(%UI.setHotkeyMode)
	%Player.hasCardCheck = %UI/CardDisplay.hasCard
	%UI.setHotkeyMode(GlobalVariables.hotkeyMode, false)
	
	# UI
	%UI/CardDisplay.useAbility.connect(useAbility)
	%UI.toMainMenu.connect(goToMainMenu)
	%UI.retryLevel.connect(onDeath)
	%UI/CardDisplay.canUseCheck = %Player.can_use_ability
