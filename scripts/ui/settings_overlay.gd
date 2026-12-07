extends CanvasLayer
# settings gear (top right) and the settings menu
# it's an autoload so it shows on every screen
# opening the menu pauses the game in a level
# settings get saved to user://settings.cfg

const SAVE_PATH := "user://settings.cfg"

# text for the controls panel
const CONTROLS := [
	["MOVE", "A D / ARROWS"],
	["JUMP", "W / SPACE / UP"],
	["RETRY", "R"],
	["NEXT TEXT", "ENTER"],
	["SKIP INTRO", "ESC"],
	["HOTKEYS", "H (ON / OFF)"],
	["FROG", "HOLD S + JUMP"],
	["BUNNY", "JUMP IN AIR"],
	["BAT", "HOLD SPACE IN AIR"],
	["HEDGEHOG", "SHIFT"],
	["CAT / SNAIL", "1 / 2"],
	["SPIDER/MOUSE", "3 / 4"],
	["CHEATS", "0 - 7 ABILITIES"],
]

@onready var gear: TextureButton = $Gear
@onready var menu: Control = $Menu
@onready var panels: Control = $Menu/Panels
@onready var settings_panel: Control = $Menu/Panels/SettingsPanel
@onready var controls_panel: Control = $Menu/Panels/ControlsPanel
@onready var cheats_toggle: TextureButton = $Menu/Panels/SettingsPanel/Cheats/Toggle
@onready var hotkeys_toggle: TextureButton = $Menu/Panels/SettingsPanel/Hotkeys/Toggle
@onready var mute_toggle: TextureButton = $Menu/Panels/SettingsPanel/Mute/Toggle
@onready var fullscreen_toggle: TextureButton = $Menu/Panels/SettingsPanel/Fullscreen/Toggle
@onready var controls_button: TextureButton = $Menu/Panels/SettingsPanel/Controls/Open
@onready var controls_list: GridContainer = $Menu/Panels/ControlsPanel/List

var _paused_by_menu := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	menu.visible = false
	_load()
	_apply_mute()
	gear.pressed.connect(open)
	$Menu/Panels/SettingsPanel/Close.pressed.connect(close)
	$Menu/Panels/ControlsPanel/Close.pressed.connect(_show_controls.bind(false))
	controls_button.pressed.connect(func(): _show_controls(not controls_panel.visible))
	cheats_toggle.toggled.connect(_set_cheats)
	hotkeys_toggle.toggled.connect(_set_hotkeys)
	mute_toggle.toggled.connect(_set_muted)
	fullscreen_toggle.toggled.connect(_set_fullscreen)
	_fill_controls()
	get_viewport().size_changed.connect(_layout)


func is_open() -> bool:
	return menu.visible


func open() -> void:
	if menu.visible:
		return
	# hotkeys can be changed with H so check them again
	cheats_toggle.set_pressed_no_signal(GlobalVariables.cheats)
	hotkeys_toggle.set_pressed_no_signal(GlobalVariables.hotkeyMode)
	mute_toggle.set_pressed_no_signal(GlobalVariables.muted)
	# Esc in the browser can leave fullscreen so check it again too
	fullscreen_toggle.set_pressed_no_signal(_is_fullscreen())
	controls_panel.visible = false
	menu.visible = true
	gear.visible = false
	_layout()
	if _player() != null and not get_tree().paused:
		get_tree().paused = true
		_paused_by_menu = true


func close() -> void:
	menu.visible = false
	gear.visible = true
	if _paused_by_menu:
		get_tree().paused = false
		_paused_by_menu = false


func _show_controls(show: bool) -> void:
	controls_panel.visible = show
	_layout()


# center the panels
func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var width := settings_panel.size.x
	if controls_panel.visible:
		width = controls_panel.position.x + controls_panel.size.x
	panels.position = ((view - Vector2(width, settings_panel.size.y)) / 2.0).round()


func _set_cheats(on: bool) -> void:
	GlobalVariables.cheats = on
	_save()


func _set_hotkeys(on: bool) -> void:
	var p := _player()
	if p:
		p.set_hotkey_mode(on)  # also shows the hotkey message
	else:
		GlobalVariables.hotkeyMode = on
	_save()


func _set_muted(on: bool) -> void:
	GlobalVariables.muted = on
	_apply_mute()
	_save()


# fullscreen isn't saved because browsers only allow it after a click
func _set_fullscreen(on: bool) -> void:
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _is_fullscreen() -> bool:
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _apply_mute() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), GlobalVariables.muted)


func _player() -> Node:
	var scene := get_tree().current_scene
	return scene.get_node_or_null("Player") if scene else null


func _fill_controls() -> void:
	var template := controls_list.get_node("Template") as Label
	template.visible = false
	for pair in CONTROLS:
		for i in 2:
			var label := template.duplicate() as Label
			label.visible = true
			label.text = pair[i]
			controls_list.add_child(label)


func _save() -> void:
	var file := ConfigFile.new()
	file.set_value("settings", "cheats", GlobalVariables.cheats)
	file.set_value("settings", "hotkeys", GlobalVariables.hotkeyMode)
	file.set_value("settings", "muted", GlobalVariables.muted)
	file.save(SAVE_PATH)


func _load() -> void:
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return
	GlobalVariables.cheats = file.get_value("settings", "cheats", false)
	GlobalVariables.hotkeyMode = file.get_value("settings", "hotkeys", true)
	GlobalVariables.muted = file.get_value("settings", "muted", false)
