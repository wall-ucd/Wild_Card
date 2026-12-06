class_name DialogueSpeaker
extends Resource
# who is talking: their portrait and voice
# make one .tres for each character (like wizard_speaker.tres)

# name of the character (not used yet)
@export var display_name := ""
# portrait animation (the frame cuts it off so only the head shows)
@export var portrait_frames: SpriteFrames
# which animation to play
@export var portrait_animation: StringName = &"idle"
# how big the portrait is
@export var portrait_scale := 2.0
# move this to pick which part of the sprite shows
@export var portrait_offset := Vector2.ZERO

@export_group("Voice")
# sound that plays at the start of each word
@export var voice: AudioStream
# how much the pitch changes each word
@export_range(0.0, 0.5, 0.01) var voice_pitch_variation := 0.07
# pitch of the voice (higher number = squeakier)
@export_range(0.25, 4.0, 0.01) var voice_pitch := 1.0
# volume of the voice
@export var voice_volume_db := -6.0
