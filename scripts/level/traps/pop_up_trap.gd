class_name PopUpTrap
extends TrapArea

enum Phase { DOWN, RISING, UP, RETRACTING }

## Seconds the trap stays down between pop ups.
@export var down_time := 2.0
## Seconds the trap stays fully up before it goes back down.
@export var up_time := 1.0
## Extra wait before the first pop up. Give traps next to each other different delays to make a wave.
@export var start_delay := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hitbox_up: CollisionShape2D = $HitboxUp
@onready var hitbox_down: CollisionShape2D = get_node_or_null("HitboxDown")

var phase := Phase.DOWN
var _timer := 0.0


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	sprite.animation_finished.connect(_on_animation_finished)
	_set_phase(Phase.DOWN)
	_timer = down_time + start_delay


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	match phase:
		Phase.DOWN:
			_timer -= delta
			if _timer <= 0.0:
				_set_phase(Phase.RISING)
		Phase.UP:
			_timer -= delta
			if _timer <= 0.0:
				_set_phase(Phase.RETRACTING)
	super(delta)


func _on_animation_finished() -> void:
	match phase:
		Phase.RISING:
			_set_phase(Phase.UP)
		Phase.RETRACTING:
			_set_phase(Phase.DOWN)


func _set_phase(new_phase: Phase) -> void:
	phase = new_phase
	match phase:
		Phase.DOWN:
			_timer = down_time
			sprite.play("down")
		Phase.RISING:
			sprite.play("rise")
		Phase.UP:
			_timer = up_time
			sprite.play("up")
		Phase.RETRACTING:
			sprite.play("retract")
	var up := phase != Phase.DOWN
	TrapArea.set_hitbox(hitbox_up, up)
	TrapArea.set_hitbox(hitbox_down, not up)


func is_up() -> bool:
	return phase != Phase.DOWN
