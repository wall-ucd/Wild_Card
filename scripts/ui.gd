extends Control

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
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_time = Time.get_ticks_msec()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var elapsed_seconds = int((Time.get_ticks_msec() - start_time) / 1000.0)

	var hours = elapsed_seconds / 3600
	var minutes = (elapsed_seconds % 3600) / 60
	var seconds = elapsed_seconds % 60

	$In_Game/Top_Text/Stopwatch.text = "Time: %02d:%02d:%02d" % [hours, minutes, seconds]
