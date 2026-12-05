class_name ShurikenTrap
extends TrapArea

## How fast the spin animation plays (1 = normal).
@export var spin_speed := 1.0:
	set(value):
		spin_speed = value
		if is_node_ready():
			$Sprite.speed_scale = spin_speed


func _ready() -> void:
	super()
	$Sprite.speed_scale = spin_speed
	$Sprite.play("spin")
