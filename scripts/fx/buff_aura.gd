class_name BuffAura
extends Node2D

# How to use it:
#  - show()      plays the "start" animation, then loops "loop"
#  - playEnd()   plays the "end" animation, then hides it
#  - hide()      hides it straight away



func _ready() -> void:
	visibility_changed.connect(onVisibilityChanged)
	$Aura.animation_finished.connect(onAnimationFinished)
	if visible:
		$Aura.play("start")


func onVisibilityChanged() -> void:
	if visible:
		$Aura.play("start")


func playEnd() -> void:
	if visible:
		$Aura.play("end")


func onAnimationFinished() -> void:
	if $Aura.animation == "start":
		$Aura.play("loop")
	elif $Aura.animation == "end":
		hide()
