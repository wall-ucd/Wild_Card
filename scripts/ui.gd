extends Control

signal retryLevel
signal toMainMenu

var attempts : int = 1
var start_time: int = 0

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

func signalRetryLevel() -> void:
	retryLevel.emit()

func signalToMainMenu() -> void:
	toMainMenu.emit()

func _ready() -> void:
	$In_Game/Retry.pressed.connect(signalRetryLevel)
	$In_Game/Menu.pressed.connect(signalToMainMenu)
	start_time = Time.get_ticks_msec()

func _process(_delta: float) -> void:
	var elapsed_seconds: int = int((Time.get_ticks_msec() - start_time) / 1000.0)
	var hours: int = int(elapsed_seconds / 3600)
	var minutes: int = int((elapsed_seconds % 3600) / 60)
	var seconds: int = elapsed_seconds % 60

	$In_Game/Top_Text/Stopwatch.text = "Time: %02d:%02d:%02d" % [hours, minutes, seconds]
