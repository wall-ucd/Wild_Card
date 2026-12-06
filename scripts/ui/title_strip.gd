class_name TitleStrip
extends SubViewportContainer
# one season's strip of the title background
# draws the same world as the others but with this season's tiles

# background for this season
@export_file("*_scenery.tscn") var scenery := "res://assets/environments/seasonal/grassland/grassland_scenery.tscn"
# tiles for this season
@export var tileset: TileSet = preload("res://assets/environments/seasonal/grassland/grassland_tileset.tres")
# trees, bushes etc to put on the ground
@export var decorations: Array[PackedScene] = []
# chance of a decoration on each tile
@export_range(0.0, 1.0, 0.01) var decoration_chance := 0.16
# how many rows of ground
@export_range(1, 8) var ground_rows := 3

const ZOOM := 2.0
# where each tile is on the tile sheet
const TILES := {
	"top": Vector2i(4, 1), "fill": Vector2i(4, 2),
	"left_top": Vector2i(3, 1), "left": Vector2i(3, 2),
	"right_top": Vector2i(5, 1), "right": Vector2i(5, 2),
	"island_left": Vector2i(9, 3), "island_mid": Vector2i(10, 3),
	"island_right": Vector2i(13, 3), "island_single": Vector2i(15, 3),
}
# no decorations on these columns
const KEEP_CLEAR := [10, 11, 16, 17]

var _show: TitleShow
var _view: SubViewport
var _camera: Camera2D
var _tiles: TileMapLayer
var _props := {}
var _from := 0
var _to := -1
var _animals := {}  # slot -> animal name -> node


func setup(show: TitleShow) -> void:
	_show = show
	stretch = true
	stretch_shrink = 1
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view = SubViewport.new()
	_view.disable_3d = true
	_view.snap_2d_transforms_to_pixel = true
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_view.handle_input_locally = false
	add_child(_view)

	var back := CanvasLayer.new()
	back.layer = -10
	_view.add_child(back)
	var background := LevelBackground.new()
	background.scenery = scenery
	back.add_child(background)

	_tiles = TileMapLayer.new()
	_tiles.tile_set = tileset
	_view.add_child(_tiles)

	for slot in TitleShow.SLOTS:
		_animals[slot] = {}
		for animal in TitleShow.ANIMALS:
			var node := (load(TitleShow.ANIMALS[animal]) as PackedScene).instantiate() as Node2D
			node.scale = Vector2(0.5, 0.5)  # animals are made for 2x levels
			node.visible = false
			node.set_meta("segment", -999999)
			if node is Area2D:
				node.monitoring = false
				node.monitorable = false
			_view.add_child(node)
			_animals[slot][animal] = node

	_camera = Camera2D.new()
	_camera.zoom = Vector2(ZOOM, ZOOM)
	_view.add_child(_camera)
	_camera.make_current()


# move the camera to where the world has scrolled
func scroll_to(screen_left: float) -> void:
	if _camera == null:
		return
	var width := _view.size.x / ZOOM
	var height := _view.size.y / ZOOM
	_camera.position = Vector2(screen_left + position.x / ZOOM + width / 2.0, ground_rows * TitleShow.TILE - height / 2.0)
	_fill(_camera.position.x - width / 2.0, _camera.position.x + width / 2.0)


func show_animal(slot: int, animal: String, segment: int, at: Vector2, velocity: Vector2, pose: Dictionary, delta: float) -> void:
	var node: Node2D = _animals[slot][animal]
	if node.get_meta("segment", -999999) != segment:
		# new segment so restart the animation
		node.set_meta("segment", segment)
		node.set_meta("dashing", false)
		if "firstUpdate" in node:
			node.firstUpdate = true
			node.handFrames = []
	node.visible = pose.visible
	if not pose.visible:
		return
	node.position = at
	if node.has_method("faceLeft"):
		node.faceLeft(pose.left)
	if pose.dash and not node.get_meta("dashing", false):
		node.playAbility()
	node.set_meta("dashing", pose.dash)
	if pose.has("frame"):
		# show a set frame instead of the normal animation
		var player := node.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if player and player.is_playing():
			player.stop()
		if "currentAnim" in node:
			node.currentAnim = ""
			node.handFrames = []
		(node.get_node("Sprite2D") as Sprite2D).frame = pose.frame
	elif node.has_method("updateAnimation"):
		node.updateAnimation(velocity, pose["floor"], delta)


func hide_slot(slot: int) -> void:
	for node in _animals[slot].values():
		node.visible = false


func _fill(left: float, right: float) -> void:
	var tile := TitleShow.TILE
	var first := int(floor(left / tile)) - 2
	var last := int(ceil(right / tile)) + 2
	for column in range(first, last + 1):
		if column >= _from and column <= _to:
			continue
		var local := posmod(column, TitleShow.SEGMENT_TILES)
		for row in range(-10, ground_rows + 1):
			var kind := TitleShow.tile_at(local, row)
			if kind != "":
				_tiles.set_cell(Vector2i(column, row), 0, TILES[kind])
		_decorate(column, local)
	for column in range(_from, _to + 1):
		if column < first or column > last:
			for row in range(-10, ground_rows + 1):
				_tiles.erase_cell(Vector2i(column, row))
			if _props.has(column):
				_props[column].queue_free()
				_props.erase(column)
	_from = first
	_to = last


func _decorate(column: int, local: int) -> void:
	if decorations.is_empty() or local in KEEP_CLEAR or TitleShow.tile_at(local, 0) != "top":
		return
	# same random pick in every strip so it looks like one world
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["title", local])
	if rng.randf() >= decoration_chance:
		return
	var prop := decorations[rng.randi() % decorations.size()].instantiate() as Node2D
	prop.scale = Vector2.ONE
	prop.position = Vector2(column * TitleShow.TILE + TitleShow.TILE / 2.0, 0)
	prop.z_index = -1
	_view.add_child(prop)
	_props[column] = prop
