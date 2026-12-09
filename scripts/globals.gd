class_name Globals
extends Node

var level = 0
var levelsBeaten = 4
@export var playerDieCount:int = 0
var hotkeyMode := false
var custom_level_path: String = ""
var custom_level_play_only: bool = false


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
