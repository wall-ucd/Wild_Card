extends Control

signal retryLevel
signal toMainMenu

var attempts : int = 1
var start_time: int = 0
# time played (stops when paused)
var elapsed := 0.0

func clearHand() -> void:
	$CardDisplay.clearHand()

func addCard(type : Globals.animal_type) -> void:
	$CardDisplay.addCard(type)
	
func setAbilityUsability(type : Globals.animal_type, val : bool):
	$CardDisplay.setAbilityUsability(type, val)

func resetAbilityUsability():
	$CardDisplay.resetAbilityUsability()

func addEffect(type : Globals.animal_type) -> void:
	$EffectDisplay.addEffect(type)

func removeEffect(type : Globals.animal_type) -> void:
	$EffectDisplay.removeEffect(type)

func clearEffects() -> void:
	$EffectDisplay.clearEffects()

func incrementAttempts() -> void:
	attempts += 1
	$In_Game/Top_Text/Attempts_Counter.text = "Attempts: " + str(attempts)

var _hotkeyLabel : Label
var _hotkeyTween : Tween

func setHotkeyMode(on : bool, announce : bool = true) -> void:
	if _hotkeyLabel == null:
		var counter := $In_Game/Top_Text/Attempts_Counter as Label
		_hotkeyLabel = counter.duplicate() as Label
		_hotkeyLabel.name = "Hotkey_Mode"
		# under the attempts counter
		_hotkeyLabel.add_theme_font_size_override("font_size", 30)
		_hotkeyLabel.add_theme_constant_override("shadow_offset_x", 2)
		_hotkeyLabel.add_theme_constant_override("shadow_offset_y", 2)
		_hotkeyLabel.offset_top = 184.0
		_hotkeyLabel.offset_bottom = 214.0
		counter.get_parent().add_child(_hotkeyLabel)
	if _hotkeyTween:
		_hotkeyTween.kill()
	_hotkeyLabel.modulate.a = 1.0
	if on:
		_hotkeyLabel.text = "Ability hotkeys: ON (H)"
		_hotkeyLabel.visible = true
	elif announce:
		_hotkeyLabel.text = "Ability hotkeys: OFF (H)"
		_hotkeyLabel.visible = true
		_hotkeyTween = create_tween()
		_hotkeyTween.tween_interval(1.2)
		_hotkeyTween.tween_property(_hotkeyLabel, "modulate:a", 0.0, 0.5)
		_hotkeyTween.tween_callback(_hotkeyLabel.hide)
	else:
		_hotkeyLabel.visible = false

func signalRetryLevel() -> void:
	retryLevel.emit()

func signalToMainMenu() -> void:
	toMainMenu.emit()

func _ready() -> void:
	$In_Game/Retry.focus_mode = Control.FOCUS_NONE
	$In_Game/Menu.focus_mode = Control.FOCUS_NONE

	$In_Game/Retry.pressed.connect(signalRetryLevel)
	$In_Game/Menu.pressed.connect(signalToMainMenu)
	start_time = Time.get_ticks_msec()
	# make the UI cover the whole screen, even if the window is a different shape
	get_viewport().size_changed.connect(_fit_to_screen)
	_fit_to_screen()

func _fit_to_screen() -> void:
	var cam := get_parent() as Camera2D
	if cam == null:
		return
	size = get_viewport_rect().size / cam.zoom
	position = -size / 2.0

func _process(delta: float) -> void:
	elapsed += delta
	var elapsed_seconds: int = int(elapsed)
	var hours: int = int(elapsed_seconds / 3600)
	var minutes: int = int((elapsed_seconds % 3600) / 60)
	var seconds: int = elapsed_seconds % 60

	$In_Game/Top_Text/Stopwatch.text = "Time: %02d:%02d:%02d" % [hours, minutes, seconds]
