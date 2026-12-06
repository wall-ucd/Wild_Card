@tool
class_name MovingPlatformEx
extends Node2D

enum Action {
	FORWARD,
	BACKWARD,
	HOLDING_A,
	HOLDING_B
}

@export_range(1, 100) var width : int = 5:
	set(val):
		width = val
		generate()

@export var travelTime : float = 1:
	set(val):
		travelTime = val
		set_physics_process(true)
		
@export var holdTime : float = 1:
	set(val):
		holdTime = val
		set_physics_process(true)

@export var startAction : Action = Action.FORWARD:
	set(val):
		startAction = val
		resetState()
		
@export var startActionTimer : float = 0:
	set(val):
		startActionTimer = val
		resetState()

@export_file("*.png") var atlasTexture : String = "res://assets/environments/seasonal/grassland/tiles/terrain_16x16.png":
	set(val):
		atlasTexture = val
		generate()

var currentAction
var actionTimer

func resetState() -> void:
	currentAction = startAction
	actionTimer = startActionTimer

func generate() -> void:
	generateSprites()
	generateCollision()
# end function

func generateSprites() -> void:
	# Free existing sprites, if applicable
	for child in $Sprite.get_children():
		child.free()
	# end for
	
	var startX : int = -8 * (width - 1)
	
	# Add sprites
	for i in width:
		# Load texture
		var atlas := AtlasTexture.new()
		atlas.atlas = load(atlasTexture)
		
		# Determine Sprite
		var tilePos : Vector2
		if width == 1:
			tilePos = Vector2(15,3)
		elif i == 0:
			tilePos = Vector2(9,3)
		elif i == (width - 1):
			tilePos = Vector2(13,3)
		else:
			tilePos = Vector2(10,3)
		atlas.region = Rect2(tilePos.x * 16, tilePos.y * 16, 16, 16)

		var sprite := Sprite2D.new()
		sprite.position.x = startX + 16 * i
		sprite.texture = atlas

		$Sprite.add_child(sprite)
	# end for
# end function

func generateCollision() -> void:
	var newHitbox = RectangleShape2D.new()
	newHitbox.size = Vector2(width * 16, 16)
	$Collision/Hitbox.shape = newHitbox
	$Collision/Hitbox.position = Vector2(0, 0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resetState()
	generate()


func _physics_process(delta: float) -> void:
	# Error Handling
	if is_zero_approx(travelTime) && is_zero_approx(holdTime):
		print("Error: travelTime and holdTime are both approximately 0")
		set_physics_process(false)
		
	var remainingDelta := delta
	
	var pointsDiff : Vector2 = $"Point B".position - $"Point A".position
	
	while remainingDelta > 0:
		# Subtract from timer
		var deltaUsed : float = min(actionTimer, remainingDelta)
		actionTimer -= deltaUsed
		remainingDelta -= deltaUsed
		
		if is_zero_approx(actionTimer):
			match currentAction:
				Action.FORWARD:
					currentAction = Action.HOLDING_B
					actionTimer = holdTime
				Action.BACKWARD:
					currentAction = Action.HOLDING_A
					actionTimer = holdTime
				Action.HOLDING_A:
					currentAction = Action.FORWARD
					actionTimer = travelTime
				Action.HOLDING_B:
					currentAction = Action.BACKWARD
					actionTimer = travelTime
			# end match
		# end if
	# end while
	
	# Update depending on current action
	var newPos : Vector2
	match currentAction:
		Action.FORWARD:
			newPos = $"Point A".position + pointsDiff * (travelTime - actionTimer) / travelTime
		Action.BACKWARD:
			newPos = $"Point B".position - pointsDiff * (travelTime - actionTimer) / travelTime
		Action.HOLDING_A:
			newPos = $"Point A".position
		Action.HOLDING_B:
			newPos = $"Point B".position
	# end match
	$Collision.position = newPos
	$Sprite.position = newPos
# end func
