extends Node2D

# trailer music and shot timings
const MUSIC_PATH := "res://audio/music/trailer/cruel_angels_thesis_tv.mp3"
const TITLES_END := 8.3
const SUMMON_START := TITLES_END
const SUMMON_END := 15.3
const WALK_START := 16.0
const WALK_END := 23.25
const SHOWCASE_START := 23.25
const SHOWCASE_CUTS: Array[float] = [6.5, 9.0, 13.5, 17.0, 23.5, 31.0, 36.5, 44.0]
# mini levels in playback order
const MINI_LEVELS: Array[PackedScene] = [
	preload("res://scenes/trailer/mini_levels/frog_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/cat_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/bunny_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/hedgehog_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/mouse_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/snail_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/bat_showcase.tscn"),
	preload("res://scenes/trailer/mini_levels/spider_showcase.tscn"),
]
# timings for the ending shots
const SHOWCASE_END := SHOWCASE_START + 44.0
const WIZARD_ZOOM_CUTS: Array[float] = [67.54, 67.88, 68.23]
const WIZARD_SHOT_END := 68.46
const LEVELS_TITLE_END := 69.46
const PLAY_NOW_START := 82.0
const FINAL_LINEUP_START := 84.0
const FINAL_LINEUP := preload("res://scenes/trailer/shots/final_lineup.tscn")
const WIZARD_TEXTURE := preload("res://assets/characters/wizard/wizard_sheet_24x40.png")

# adjust the timing if the music and visuals are out of sync
@export_range(-0.5, 0.5, 0.005) var sync_offset_seconds := 0.0
@export var use_fixed_step_clock := false

@onready var music: AudioStreamPlayer = $Music
@onready var background: ColorRect = $Backgrounds/BaseColor
@onready var opening_titles: Node2D = $Typography/OpeningTitles
@onready var opening_animation: AnimationPlayer = $Typography/OpeningTitles/AnimationPlayer

@onready var master_animation: AnimationPlayer = $AnimationPlayer

var _song_time := 0.0
var _visual_time := 0.0
var _timeline_ready := false
var _music_finished := false
var _output_latency := 0.0
var _summon_started := false
var _walk_started := false
var _mini_index := -1
var _mini_level: Node2D
var _prepared_frog: Node2D
var _wizard_shot: Node2D
var _wizard_sprite: Sprite2D
var _levels_title: Label
var _final_lineup: Node2D

@onready var summoning_shot: Node2D = $Characters/SummoningShot
@onready var summon_animation: AnimationPlayer = $Characters/SummoningShot/AnimationPlayer

@onready var card_walk_shot: Node2D = $Characters/CardWalkShot
@onready var walk_animation: AnimationPlayer = $Characters/CardWalkShot/AnimationPlayer
@onready var walk_background: LevelBackground = $Characters/CardWalkShot/GrasslandBackground/Viewport/Background/Parallax

@onready var mini_container: SubViewportContainer = $Characters/MiniLevels
@onready var mini_viewport: SubViewport = $Characters/MiniLevels/Viewport

var _settings: CanvasLayer
var _settings_was_visible := false
var _game_music: AudioStreamPlayer
var _paused_game_music := false


func _ready() -> void:
	set_process(false)
	# hide the settings menu and pause the game music
	_settings = get_node_or_null("/root/SettingsOverlay") as CanvasLayer
	if is_instance_valid(_settings):
		_settings_was_visible = _settings.visible
		_settings.hide()

	var manager = get_node_or_null("/root/MusicManager")
	if is_instance_valid(manager):
		_game_music = manager.get("music_player") as AudioStreamPlayer
		if is_instance_valid(_game_music):
			if _game_music.playing and not _game_music.stream_paused:
				_game_music.stream_paused = true
				_paused_game_music = true

	# set up the wizard shot, titles and final scene
	_prepare_wizard_shot()
	_levels_title = opening_titles.get_node("CardTwo/Heading").duplicate() as Label
	_levels_title.name = "LevelsTitle"
	_levels_title.text = "Over 10 levels"
	_levels_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_levels_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_levels_title.size = Vector2(1280, 720)
	_levels_title.hide()
	$Typography.add_child(_levels_title)
	_final_lineup = FINAL_LINEUP.instantiate() as Node2D
	_final_lineup.hide()
	_final_lineup.process_mode = Node.PROCESS_MODE_DISABLED
	$Characters.add_child(_final_lineup)
	_resize_background()
	get_viewport().size_changed.connect(_resize_background)

	if music.stream == null:
		music.stream = load(MUSIC_PATH) as AudioStream

	# let the trailer control when animations advance
	_start_manual_animation(opening_animation, &"opening")
	_start_manual_animation(master_animation, &"sequence")
	summon_animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	summon_animation.stop()
	walk_animation.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	walk_animation.stop()
	walk_background.set_process(false)
	card_walk_shot.hide()
	mini_container.hide()

	# load the first mini level early to avoid input delay
	_prepared_frog = MINI_LEVELS[0].instantiate() as Node2D
	_prepared_frog.process_mode = Node.PROCESS_MODE_DISABLED
	mini_viewport.add_child(_prepared_frog)
	mini_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	# play the music once without looping
	if music.stream is AudioStreamMP3:
		var stream := music.stream.duplicate() as AudioStreamMP3
		stream.loop = false
		music.stream = stream
	_output_latency = AudioServer.get_output_latency()
	music.finished.connect(_on_music_finished)
	music.play()

	_timeline_ready = true
	set_process(true)


func _start_manual_animation(player: AnimationPlayer, animation: StringName) -> void:
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.stop()
	player.play(animation)
	player.advance(0.0)


func _process(delta: float) -> void:
	if not _timeline_ready:
		return

	# use the music position to keep the trailer in sync
	if use_fixed_step_clock:
		_song_time += delta / maxf(Engine.time_scale, 0.001)
	elif _music_finished:
		_song_time = maxf(_song_time, music.stream.get_length())
	elif music.playing:
		var audible_time := music.get_playback_position()
		audible_time += AudioServer.get_time_since_last_mix()
		audible_time -= _output_latency
		_song_time = maxf(_song_time, audible_time)

	# keep the timeline moving forward
	var target := maxf(_visual_time, _song_time + sync_offset_seconds)
	var elapsed := target - _visual_time
	if elapsed <= 0.0:
		return

	if opening_animation.is_playing():
		opening_animation.advance(elapsed)

	if master_animation.is_playing():
		master_animation.advance(elapsed)

	opening_titles.visible = target < TITLES_END

	# play the summoning shot
	if target >= SUMMON_START and not _summon_started:
		_summon_started = true
		_start_manual_animation(summon_animation, &"summon")
	var summon_elapsed := clampf(target, SUMMON_START, SUMMON_END) - clampf(_visual_time, SUMMON_START, SUMMON_END)
	if _summon_started and summon_elapsed > 0.0:
		var summon_length := summon_animation.get_animation(&"summon").length
		summon_animation.advance(summon_elapsed * summon_length / (SUMMON_END - SUMMON_START))

	# play the card walk and move the background
	if target >= WALK_START and not _walk_started:
		_walk_started = true
		_start_manual_animation(walk_animation, &"shot")
	var walk_elapsed := clampf(target, WALK_START, WALK_END) - clampf(_visual_time, WALK_START, WALK_END)
	if _walk_started and walk_elapsed > 0.0:
		walk_animation.advance(walk_elapsed)
		walk_background.scrollLayers(walk_elapsed)
		walk_background.animateLayers(walk_elapsed)
	card_walk_shot.visible = target >= WALK_START and target < WALK_END

	# switch between the mini levels and ending shots
	_update_mini_levels(target)
	_update_wizard_shot(target)
	var play_now := target >= PLAY_NOW_START and target < FINAL_LINEUP_START
	_levels_title.text = "PLAY NOW" if play_now else "Over 10 levels"
	_levels_title.visible = play_now or (target >= WIZARD_SHOT_END and target < LEVELS_TITLE_END)
	if target >= FINAL_LINEUP_START and not _final_lineup.visible:
		_final_lineup.show()
		_final_lineup.process_mode = Node.PROCESS_MODE_INHERIT
	if _music_finished:
		_final_lineup.process_mode = Node.PROCESS_MODE_DISABLED
	_visual_time = target


func _update_mini_levels(target: float) -> void:
	# hide the mini levels when the showcase is over or has not started
	if target < SHOWCASE_START or target >= SHOWCASE_END:
		if _mini_index != -1:
			_remove_mini_level()
			_mini_index = -1
		mini_container.hide()
		if target >= SHOWCASE_END and is_instance_valid(_prepared_frog):
			mini_viewport.remove_child(_prepared_frog)
			_prepared_frog.queue_free()
			_prepared_frog = null
			mini_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
		return
	# find the current mini level using the cut times
	var local_time := target - SHOWCASE_START
	var index := 0
	while index < MINI_LEVELS.size() - 1 and local_time >= SHOWCASE_CUTS[index]:
		index += 1
	if index == _mini_index:
		return
	_remove_mini_level()
	_mini_index = index
	if index == 0 and is_instance_valid(_prepared_frog):
		_mini_level = _prepared_frog
		_prepared_frog = null
		_mini_level.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		if is_instance_valid(_prepared_frog):
			mini_viewport.remove_child(_prepared_frog)
			_prepared_frog.queue_free()
			_prepared_frog = null
		_mini_level = MINI_LEVELS[index].instantiate() as Node2D
		mini_viewport.add_child(_mini_level)
	mini_container.show()
	mini_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE


func _prepare_wizard_shot() -> void:
	# create the wizard using the original sprite sheet
	_wizard_shot = Node2D.new()
	_wizard_shot.name = "WizardZoomShot"
	_wizard_shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wizard_shot.hide()
	$Characters.add_child(_wizard_shot)
	_wizard_sprite = Sprite2D.new()
	_wizard_sprite.texture = WIZARD_TEXTURE
	_wizard_sprite.hframes = 6
	_wizard_sprite.vframes = 4
	_wizard_sprite.frame = 0
	_wizard_shot.add_child(_wizard_sprite)


func _update_wizard_shot(target: float) -> void:
	_wizard_shot.visible = target >= SHOWCASE_END and target < WIZARD_SHOT_END
	if not _wizard_shot.visible:
		return
	var index := 0
	while index < WIZARD_ZOOM_CUTS.size() and target >= WIZARD_ZOOM_CUTS[index]:
		index += 1
	# zoom closer to the wizard on each trumpet note
	var zooms: Array[float] = [18.0, 28.0, 44.0, 80.0]
	var focus: Array[Vector2] = [Vector2(12, 19), Vector2(12, 17), Vector2(12, 14), Vector2(11.5, 14)]
	_wizard_sprite.scale = Vector2.ONE * zooms[index]
	_wizard_sprite.position = Vector2(640, 360) - (focus[index] - Vector2(12, 20)) * zooms[index]


func _remove_mini_level() -> void:
	# remove the previous mini level
	if is_instance_valid(_mini_level):
		mini_viewport.remove_child(_mini_level)
		_mini_level.queue_free()
		_mini_level = null


func _on_music_finished() -> void:
	_music_finished = true


func _resize_background() -> void:
	# keep the shots centered when the window changes size
	var viewport_size := get_viewport().get_visible_rect().size
	background.size = viewport_size

	var fit := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	opening_titles.scale = Vector2.ONE * fit
	opening_titles.position = (viewport_size - Vector2(1280, 720) * fit) / 2.0
	summoning_shot.scale = Vector2.ONE * fit
	summoning_shot.position = opening_titles.position
	card_walk_shot.scale = Vector2.ONE * fit
	card_walk_shot.position = opening_titles.position

	mini_container.scale = Vector2.ONE * fit
	mini_container.position = opening_titles.position
	_wizard_shot.scale = Vector2.ONE * fit
	_wizard_shot.position = opening_titles.position
	_levels_title.scale = opening_titles.scale
	_levels_title.position = opening_titles.position
	_final_lineup.scale = opening_titles.scale
	_final_lineup.position = opening_titles.position


func _exit_tree() -> void:
	# restore the settings menu and game music when leaving the trailer
	if is_instance_valid(_settings):
		_settings.visible = _settings_was_visible

	if _paused_game_music and is_instance_valid(_game_music):
		_game_music.stream_paused = false
