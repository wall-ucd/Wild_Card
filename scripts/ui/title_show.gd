class_name TitleShow
extends Control
# title screen background: 4 strips side by side, one for each season
# they all show the same world scrolling, so things change season when they cross a line
# the world repeats every segment and the animals do the same things each time

# how fast the world scrolls
@export var scroll_speed := 14.0
# where the show starts (in seconds)
@export var start_time := -12.0

const TILE := 16
const SEGMENT_TILES := 36
const SEGMENT := SEGMENT_TILES * TILE
# how many sets of animals each strip has
const SLOTS := 3
# extra time to keep drawing animals near the edges
const MARGIN := 12.0

# where the pit is (in tile columns)
const PIT := Vector2i(12, 15)
# floating islands: [first column, last column, row]
const ISLANDS := [[14, 19, -4], [25, 28, -7], [31, 33, -4]]

const ANIMALS := {
	"frog": "res://scenes/animals/frog.tscn",
	"snail": "res://scenes/animals/snail.tscn",
	"hedgehog": "res://scenes/animals/hedgehog.tscn",
	"cat": "res://scenes/animals/cat.tscn",
	"bunny": "res://scenes/animals/bunny.tscn",
	"mouse": "res://scenes/animals/mouse.tscn",
	"bat": "res://scenes/animals/bat.tscn",
	"bat_back": "res://scenes/animals/bat.tscn",
}

var time := 0.0
var _strips: Array = []


func _ready() -> void:
	time = start_time
	for child in get_children():
		if child is TitleStrip:
			_strips.append(child)
			child.setup(self)


func period() -> float:
	return SEGMENT / scroll_speed


# x of the left edge of the screen
func view_left() -> float:
	return -scroll_speed * time


func _process(delta: float) -> void:
	time += delta
	var left := view_left()
	for strip in _strips:
		strip.scroll_to(left)
	var t := period()
	var first := int(ceil((-t - MARGIN - time) / t))
	var last := int(floor((t + MARGIN - time) / t))
	var used := {}
	for k in range(first, last + 1):
		var slot := posmod(k, SLOTS)
		used[slot] = true
		var tau := time + k * t
		for animal in ANIMALS:
			var now := pose(animal, tau)
			var before := pose(animal, tau - 0.02)
			var velocity: Vector2 = (now.pos - before.pos) / 0.02
			var at: Vector2 = now.pos + Vector2(k * SEGMENT, 0)
			for strip in _strips:
				strip.show_animal(slot, animal, k, at, velocity, now, delta)
	for slot in SLOTS:
		if not used.has(slot):
			for strip in _strips:
				strip.hide_slot(slot)


# what tile goes at this column and row ("" = nothing)
static func tile_at(column: int, row: int) -> String:
	for island in ISLANDS:
		if row == island[2] and column >= island[0] and column <= island[1]:
			if island[0] == island[1]:
				return "island_single"
			if column == island[0]:
				return "island_left"
			if column == island[1]:
				return "island_right"
			return "island_mid"
	if row < 0 or (column >= PIT.x and column <= PIT.y):
		return ""
	var edge := ""
	if column == PIT.x - 1:
		edge = "right"
	elif column == PIT.y + 1:
		edge = "left"
	if row == 0:
		return edge + "_top" if edge != "" else "top"
	return edge if edge != "" else "fill"


# where an animal is at this time
# tau is the time in the segment (0 = the segment fills the screen)
func pose(animal: String, tau: float) -> Dictionary:
	match animal:
		"frog":
			# hops at the pit, jumps onto the island and rides it
			if tau < -9.0:
				var p := fposmod(tau, 2.5)
				if p < 0.35:
					return _air(_arc(Vector2(150, 0), Vector2(150, 0), 10, p / 0.35))
				return _ground(Vector2(150, 0))
			if tau < -8.5:
				return _air(_arc(Vector2(150, 0), Vector2(176, 0), 14, (tau + 9.0) / 0.5))
			if tau < -5.0:
				return _ground(Vector2(176, 0))
			if tau < -4.1:
				return _air(_arc(Vector2(176, 0), Vector2(262, -64), 46, (tau + 5.0) / 0.9))
			if tau < 6.0:
				return _ground(Vector2(262, -64))
			if tau < 6.4:
				return _air(_arc(Vector2(262, -64), Vector2(290, -64), 12, (tau - 6.0) / 0.4))
			return _ground(Vector2(290, -64))
		"snail":
			# crawls slowly
			return _ground(Vector2(minf(10.0 + 3.0 * maxf(tau + 1.0, 0.0), 120.0), 0))
		"hedgehog":
			# dashes
			if tau < -22.0:
				return _ground(Vector2(470, 0))
			if tau < -21.3:
				var d := _ground(Vector2(lerpf(470, 548, ease((tau + 22.0) / 0.7, 0.5)), 0))
				d.dash = true
				return d
			return _ground(Vector2(548, 0))
		"cat":
			# walks back and forth until the mouse jumps down, then chases it
			if tau < HOP_START:
				return _pacing(tau, CAT_PACE_LEFT, CAT_PACE_RIGHT, 0.0, 1.8, 0.4)
			var s := tau - CHASE_START
			var d := _ground(Vector2(_cat_x(s), 0))
			d.left = _cat_x(s) < _cat_x(s - 0.02)
			return d
		"bunny":
			# walks then double jumps onto the high island
			if tau < -20.0:
				return _ground(Vector2(330, 0))
			if tau < -16.0:
				return _ground(Vector2(lerpf(330, 380, (tau + 20.0) / 4.0), 0))
			if tau < -2.0:
				return _ground(Vector2(380, 0))
			if tau < -1.5:
				return _air(_arc(Vector2(380, 0), Vector2(398, -72), 10, (tau + 2.0) / 0.5))
			if tau < -0.7:
				return _air(_arc(Vector2(398, -72), Vector2(430, -112), 36, (tau + 1.5) / 0.8))
			return _ground(Vector2(430, -112))
		"mouse":
			# walks on the small island, jumps down and gets chased
			if tau < HOP_START:
				return _pacing(tau, 506.0, 534.0, -64.0, 3.0, 1.0)
			if tau < CHASE_START:
				var from: Vector2 = _pacing(HOP_START, 506.0, 534.0, -64.0, 3.0, 1.0).pos
				return _air(_arc(from, Vector2(CHASE_FROM, 0), 10, (tau - HOP_START) / (CHASE_START - HOP_START)))
			var s := tau - CHASE_START
			var d := _ground(Vector2(_mouse_x(s), 0))
			d.left = _mouse_x(s) < _mouse_x(s - 0.02)
			return d
		"bat":
			# flies left to right
			return _flying(tau, -4.0, 10.0, -30.0, 606.0, -190.0)
		"bat_back":
			# another one flies back the other way
			return _flying(tau, 15.0, 10.0, 606.0, -30.0, -150.0)
	return _ground(Vector2.ZERO)


# a bat flying across the screen
func _flying(tau: float, start: float, length: float, from_u: float, to_u: float, height: float) -> Dictionary:
	var s := (tau - start) / length
	var d := _air(Vector2.ZERO)
	if s < 0.0 or s > 1.0:
		d.visible = false
		return d
	var u := lerpf(from_u, to_u, s)
	# change screen x to segment x
	d.pos = Vector2(u - scroll_speed * tau, height + 10.0 * sin(tau * 2.4))
	d.left = to_u < from_u
	return d


# settings for the cat and mouse chase
const HOP_START := -0.5
const CHASE_START := 0.0
const CHASE_LEFT := 330.0
const CHASE_RIGHT := 510.0
const CHASE_FROM := 480.0
const MOUSE_SPEED := 90.0
# how far behind the mouse the cat is
const CAT_LAG := 0.8
# where the cat walks while it waits
const CAT_PACE_LEFT := 280.0
const CAT_PACE_RIGHT := 350.0


# mouse running back and forth
static func _mouse_x(s: float) -> float:
	var span := CHASE_RIGHT - CHASE_LEFT
	var d := fposmod(CHASE_FROM - CHASE_LEFT + MOUSE_SPEED * maxf(s, 0.0), span * 2.0)
	return CHASE_LEFT + (d if d <= span else span * 2.0 - d)


# cat jumps at the mouse, then follows it a bit behind
func _cat_x(s: float) -> float:
	var pounce := CAT_LAG + (CHASE_START - HOP_START)
	var since_hop := s + (CHASE_START - HOP_START)
	if since_hop < pounce:
		var from: float = _pacing(HOP_START, CAT_PACE_LEFT, CAT_PACE_RIGHT, 0.0, 1.8, 0.4).pos.x
		return lerpf(from, CHASE_FROM, maxf(since_hop, 0.0) / pounce)
	return _mouse_x(s - CAT_LAG)


# walk back and forth, stopping at each end
func _pacing(tau: float, left: float, right: float, y: float, walk: float, pause: float) -> Dictionary:
	var p := fposmod(tau, 2.0 * (walk + pause))
	var x := right
	var facing_left := false
	if p < walk:
		x = lerpf(left, right, p / walk)
	elif p < walk + pause:
		x = right
	elif p < 2.0 * walk + pause:
		x = lerpf(right, left, (p - walk - pause) / walk)
		facing_left = true
	else:
		x = left
		facing_left = true
	var d := _ground(Vector2(x, y))
	d.left = facing_left
	return d


func _ground(at: Vector2) -> Dictionary:
	return {"pos": at, "floor": true, "visible": true, "left": false, "dash": false}


func _air(at: Vector2) -> Dictionary:
	return {"pos": at, "floor": false, "visible": true, "left": false, "dash": false}


# jump from a to b (s goes from 0 to 1)
static func _arc(a: Vector2, b: Vector2, height: float, s: float) -> Vector2:
	s = clampf(s, 0.0, 1.0)
	var top := minf(a.y, b.y) - height
	var x := lerpf(a.x, b.x, s)
	# curve that goes up to top and back down
	var y := (1.0 - s) * (1.0 - s) * a.y + 2.0 * (1.0 - s) * s * (2.0 * top - (a.y + b.y) / 2.0) + s * s * b.y
	return Vector2(x, y)
