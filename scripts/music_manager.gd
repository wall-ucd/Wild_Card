
extends Node

const TITLE_MUSIC = "res://audio/music/background game song updated.mp3"
const PLAYLIST_FOLDER = "res://audio/music/idkwbifn"

var music_player: AudioStreamPlayer
var playlist: Array[String] = []
var song_index: int = 0
var last_song: String = ""
var playing_gameplay_music: bool = false


func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Background Music"
	add_child(music_player)

	music_player.finished.connect(_on_song_finished)


# play the title screen theme on repeat
func play_title_music() -> void:
	if not playing_gameplay_music and music_player.playing:
		return

	playing_gameplay_music = false
	music_player.stop()

	var song = load(TITLE_MUSIC) as AudioStreamMP3
	if song == null:
		push_error("Could not load title music.")
		return

	song.loop = true
	music_player.stream = song
	music_player.play()


# start a new shuffled gameplay playlist
func play_gameplay_music() -> void:
	if playing_gameplay_music and music_player.playing:
		return

	music_player.stop()
	playing_gameplay_music = true

	playlist.clear()
	song_index = 0
	last_song = ""

	# ResourceLoader.list_directory also works in exported builds, where the
	# folder only holds .import files and DirAccess finds no .mp3 files.
	var files = ResourceLoader.list_directory(PLAYLIST_FOLDER)

	for filename in files:
		if filename.get_extension().to_lower() == "mp3":
			var song_path = PLAYLIST_FOLDER.path_join(filename)

			if not playlist.has(song_path):
				playlist.append(song_path)

	if playlist.is_empty():
		push_error("No MP3 songs found in the playlist folder.")
		playing_gameplay_music = false
		return

	_shuffle_playlist()
	_play_next_song()


# shuffle all songs into a random order.
func _shuffle_playlist() -> void:
	playlist.shuffle()

	# prevent the previous cycle's last song from
	# immediately repeating at the start of the new cycle
	if playlist.size() > 1 and playlist[0] == last_song:
		var first = playlist[0]
		playlist[0] = playlist[1]
		playlist[1] = first

	song_index = 0


# play the next song in the playlist.
func _play_next_song() -> void:
	if playlist.is_empty():
		return

	if song_index >= playlist.size():
		_shuffle_playlist()

	var song_path = playlist[song_index]
	var song = load(song_path) as AudioStreamMP3

	if song == null:
		push_error("Could not load song: " + song_path)
		playing_gameplay_music = false
		return

	# individual songs must not loop.
	song.loop = false

	music_player.stream = song
	music_player.play()

	last_song = song_path
	song_index += 1


# Called automatically when a song finishes.
func _on_song_finished() -> void:
	if playing_gameplay_music:
		_play_next_song()
