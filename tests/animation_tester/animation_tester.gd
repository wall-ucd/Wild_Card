extends Node2D
# animation tester
# pick an asset in the first dropdown and an animation in the second one
# open this scene and press F6 to run it

# every asset we can test
# "anims" is the animation name -> the node that plays it
const ASSETS = {
	"Player": {
		"scene": "res://scenes/player.tscn",
		"anims": {
			"idle": "AnimationPlayer",
			"walk": "AnimationPlayer",
			"jump": "AnimationPlayer",
			"land": "AnimationPlayer",
			"death": "AnimationPlayer",
		},
	},
	"Frog": {
		"scene": "res://scenes/animals/frog.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer", "jump": "AnimationPlayer"},
	},
	"Bunny": {
		"scene": "res://scenes/animals/bunny.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer", "jump": "AnimationPlayer"},
	},
	"Cat": {
		"scene": "res://scenes/animals/cat.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer"},
	},
	"Hedgehog": {
		"scene": "res://scenes/animals/hedgehog.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer", "dash": "AnimationPlayer"},
	},
	"Mouse": {
		"scene": "res://scenes/animals/mouse.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer"},
	},
	"Snail": {
		"scene": "res://scenes/animals/snail.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer"},
	},
	"Spider": {
		"scene": "res://scenes/animals/spider.tscn",
		"anims": {"idle": "AnimationPlayer", "walk": "AnimationPlayer"},
	},
	"Bat": {
		"scene": "res://scenes/animals/bat.tscn",
		"anims": {"flying": "AnimationPlayer"},
	},
	"Axolotl": {
		"scene": "res://scenes/animals/axolotl.tscn",
		"anims": {"idle": "AnimationPlayer", "swim_e": "AnimationPlayer", "swim_w": "AnimationPlayer"},
	},
	"Card": {
		"scene": "res://scenes/cards/level/frog_level_card.tscn",
		"anims": {"idle": "Card/Front/IdleAnimation", "pickup": "AnimationPlayer"},
	},
	"Spike Trap": {
		"scene": "res://scenes/traps/spike_trap.tscn",
		"anims": {"down": "Sprite", "rise": "Sprite", "up": "Sprite", "retract": "Sprite"},
	},
	"Spear Trap": {
		"scene": "res://scenes/traps/spear_trap.tscn",
		"anims": {"down": "Sprite", "rise": "Sprite", "up": "Sprite", "retract": "Sprite"},
	},
	"Shuriken Trap": {
		"scene": "res://scenes/traps/shuriken_trap.tscn",
		"anims": {"spin": "Sprite"},
	},
	"Moving Shuriken Trap": {
		"scene": "res://scenes/traps/moving_shuriken_trap.tscn",
		"anims": {"spin": "Saw/Sprite"},
	},
	"Spike Runner Trap": {
		"scene": "res://scenes/traps/spike_runner_trap.tscn",
		"anims": {"run": "Cart/Sprite"},
	},
	"Arrow Shooter Trap": {
		"scene": "res://scenes/traps/arrow_shooter_trap.tscn",
		"anims": {"idle": "Sprite", "fire": "Sprite"},
	},
}

@onready var asset_menu: OptionButton = $UI/Bar/AssetMenu
@onready var anim_menu: OptionButton = $UI/Bar/AnimMenu
@onready var holder: Node2D = $Holder

var current_asset: Node = null
var current_player: Node = null
var current_anim := ""


func _ready() -> void:
	for asset_name in ASSETS:
		asset_menu.add_item(asset_name)
	asset_menu.item_selected.connect(_on_asset_selected)
	anim_menu.item_selected.connect(_on_anim_selected)
	_on_asset_selected(0)


func _on_asset_selected(index: int) -> void:
	var asset_name := asset_menu.get_item_text(index)
	var info: Dictionary = ASSETS[asset_name]

	# remove the old asset
	if current_asset != null:
		current_asset.queue_free()

	# add the new asset
	current_asset = load(info["scene"]).instantiate()
	turn_off_scripts(current_asset)
	holder.add_child(current_asset)

	# fill the animation dropdown
	anim_menu.clear()
	for anim_name in info["anims"]:
		anim_menu.add_item(anim_name)
	_on_anim_selected(0)


func _on_anim_selected(index: int) -> void:
	var asset_name := asset_menu.get_item_text(asset_menu.selected)
	current_anim = anim_menu.get_item_text(index)
	var path: String = ASSETS[asset_name]["anims"][current_anim]
	current_player = current_asset.get_node(path)
	play_again()


# plays the animation, and starts it again when it ends so you can keep watching
func play_again() -> void:
	if current_player is AnimationPlayer:
		current_player.stop()
		current_player.play(current_anim)
		if not current_player.animation_finished.is_connected(_on_finished):
			current_player.animation_finished.connect(_on_finished)
	elif current_player is AnimatedSprite2D:
		current_player.stop()
		current_player.play(current_anim)
		if not current_player.animation_finished.is_connected(_on_finished):
			current_player.animation_finished.connect(_on_finished)


func _on_finished(_anim_name = "") -> void:
	# wait a bit so you can see the last frame
	await get_tree().create_timer(0.5).timeout
	# the asset might have been changed while we waited
	if is_instance_valid(current_player):
		play_again()


# takes the scripts off so the asset doesn't move around or look for the level
func turn_off_scripts(node: Node) -> void:
	node.set_script(null)
	if node is AnimationTree:
		node.active = false
	for child in node.get_children():
		turn_off_scripts(child)
