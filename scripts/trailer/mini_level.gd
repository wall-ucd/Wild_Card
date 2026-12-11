extends Node2D

@onready var player: Player = $Player
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var pickup_manager: card_pickup_manager = $Player/CardsToPickupManager

var _cards: Dictionary = {}
var _previous_hotkeys := true
var _previous_cheats := false
var _previous_death_count := 0
var _previous_time_scale := 1.0
var _settings: CanvasLayer
var _settings_was_visible := false
var _initialized := false
var _shift_was_down := false


func _ready() -> void:
	_previous_hotkeys = GlobalVariables.hotkeyMode
	_previous_cheats = GlobalVariables.cheats
	_previous_death_count = GlobalVariables.playerDieCount
	_previous_time_scale = Engine.time_scale
	Engine.time_scale = 1.0
	GlobalVariables.cheats = false
	player.HOTKEYS_FREE = false
	player.ABILITY_DEBUG = false
	player.hasCardCheck = _has_card
	pickup_manager.card_pickup.connect(_on_card_picked)
	player.hotkeyUseCard.connect(_on_use_card)
	player.died_and_respawned.connect(_respawn)
	player.set_hotkey_mode(false)
	_shift_was_down = Input.is_physical_key_pressed(KEY_SHIFT)
	player.teleport_to_spawn(spawn_point.global_position)
	player.set_idle_animation()

	_settings = get_node_or_null("/root/SettingsOverlay") as CanvasLayer
	if is_instance_valid(_settings):
		_settings_was_visible = _settings.visible
		_settings.hide()
	_initialized = true


func _on_card_picked(animal: int) -> void:
	_cards[animal] = int(_cards.get(animal, 0)) + 1


func _has_card(animal: int) -> bool:
	return int(_cards.get(animal, 0)) > 0


func _on_use_card(animal: Globals.animal_type) -> void:
	if not _has_card(animal) or not player.can_use_ability(animal):
		return
	if animal == Globals.animal_type.BUNNY and player.is_on_floor():
		return
	_cards[animal] = int(_cards[animal]) - 1
	player.use_ability(animal)


func _physics_process(_delta: float) -> void:
	if GlobalVariables.hotkeyMode:
		player.set_hotkey_mode(false)
	var shift_down := Input.is_physical_key_pressed(KEY_SHIFT)
	var shift_pressed := shift_down and not _shift_was_down
	_shift_was_down = shift_down
	if shift_pressed:
		for animal in _cards.keys():
			if not _has_card(animal) or not player.can_use_ability(animal):
				continue
			if animal == Globals.animal_type.BUNNY and player.is_on_floor():
				continue
			_on_use_card(animal)
			break

	if not player.dying and Input.is_action_just_pressed("retry"):
		_respawn()


func _respawn() -> void:
	_cards.clear()
	player.on_death()
	player.teleport_to_spawn(spawn_point.global_position)


func _exit_tree() -> void:
	if not _initialized:
		return
	Engine.time_scale = _previous_time_scale
	GlobalVariables.hotkeyMode = _previous_hotkeys
	GlobalVariables.cheats = _previous_cheats
	GlobalVariables.playerDieCount = _previous_death_count
	if is_instance_valid(_settings):
		_settings.visible = _settings_was_visible
