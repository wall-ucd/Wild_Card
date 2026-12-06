extends Node2D

const levels = [
	"res://scenes/levels/intro_level.tscn",
	"res://scenes/levels/tutorial_level.tscn",
	"res://scenes/levels/level1.tscn",
	"res://scenes/levels/level2.tscn",
	"res://scenes/levels/level3.tscn",
	"res://scenes/levels/level4.tscn",
	"res://scenes/levels/level5.tscn",
	
	#Temp level placement for my (Michael) levels. feel free to move this is just so it can be played
	"res://scenes/levels/MichaelLevel1.tscn",
	"res://scenes/levels/trap_test_level.tscn",
	
	# Sean's levels. To move later
	"res://scenes/levels/level_sean1.tscn",
]

@export_file("*.tscn") var starting_level := "res://scenes/levels/tutorial_level.tscn"
var fallback_level := "res://scenes/levels/test_level.tscn"

var current_level: Node2D

const PORTAL_SCENE := preload("res://scenes/portal.tscn")
# SpawnPoint is where the player's origin stands; the portal's origin (the bottom of its arch) sits on the floor below.
const SPAWN_PORTAL_OFFSET := Vector2(0, 36)

func _ready() -> void:
	load_level(levels[GlobalVariables.level])

func load_level(scene_path: String) -> void:
	var target := scene_path if ResourceLoader.exists(scene_path) else fallback_level
	var packed := load(target) as PackedScene
	if packed == null:
		push_error("Cannot load level: " + target)
		return
	var next_level := packed.instantiate() as Node2D
	if next_level == null or not next_level.has_node("SpawnPoint"):
		if next_level: next_level.free()
		push_error("Level needs a Node2D root and SpawnPoint: " + target)
		return
	# Remove the previous scene before activating the next scene's physics/background.
	for old_level in $LevelContainer.get_children():
		$LevelContainer.remove_child(old_level)
		old_level.queue_free()
	current_level = next_level
	$SignalManager.onLevelChange()
	$LevelContainer.add_child(current_level)
	for node in current_level.find_children("*", "Area2D", true, false):
		if node.has_signal("level_requested"):
			node.level_requested.connect(_on_level_requested)
	var spawn := current_level.get_node("SpawnPoint") as Marker2D
	$Player.teleport_to_spawn(spawn.global_position)
	var camera_position := spawn.get_node_or_null("CameraPosition") as Marker2D
	$Camera2D.global_position = camera_position.global_position if camera_position else spawn.global_position
	if current_level.has_method("play_level_intro"):
		current_level.play_level_intro($Player)
	else:
		_play_spawn_portal(spawn.global_position)


func _play_spawn_portal(spawn_position: Vector2) -> void:
	var portal := PORTAL_SCENE.instantiate() as Portal
	portal.is_exit = false
	portal.position = current_level.to_local(spawn_position + SPAWN_PORTAL_OFFSET)
	current_level.add_child(portal)
	portal.play_spawn_sequence($Player)

func _on_level_requested(scene_path: String) -> void:
	load_level.call_deferred(scene_path)
