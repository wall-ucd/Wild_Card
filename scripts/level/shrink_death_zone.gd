extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(collisionObject) -> void:
	if collisionObject.has_method("enter_shrink_zone"):
		collisionObject.enter_shrink_zone()
		
func _on_body_exited(collisionObject) -> void:
	if collisionObject.has_method("exit_shrink_zone"):
		collisionObject.exit_shrink_zone()
