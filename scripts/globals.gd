class_name Globals
extends Node

var level = 0
var levelsBeaten = 5
@export var playerDieCount:int = 0
# animal hotkeys (on by default)
var hotkeyMode := true
# cheats: number keys use abilities and hotkeys don't need cards
var cheats := false
# mute all sound
var muted := false


enum animal_type {
	FROG,
	CAT,
	HEDGEHOG,
	BUNNY,
	SNAIL,
	MOUSE,
	AXOLOTL,
	BAT,
	SPIDER
}
