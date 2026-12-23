extends Node
## Presentation-only playback of the original SipDiary cues.

const Cues = preload("res://scripts/sip_audio_cues.gd")
const MUSIC = preload("res://assets/audio/rooftop-evening.mp3")
const RECORDINGS = {
	"ice": preload("res://assets/audio/put-ice-cubes-in-glass.mp3"),
	"stir": preload("res://assets/audio/stir_4s.mp3"),
	"payment": preload("res://assets/audio/money_counter.mp3"),
	"thriving": preload("res://assets/audio/tada.mp3"),
	"bankrupt": preload("res://assets/audio/bankrupt.mp3")
}
const INTERACTION_CUES = {
	"received": "dialogue", "glass": "glass", "water_glass_taken": "glass",
	"iced": "ice", "stirred": "stir", "lifted": "stir", "placed": "placed",
	"shaker_emptied": "discarded", "shaking": "measure", "shaken": "garnish",
	"discarded": "discarded", "water_discarded": "discarded",
	"poured": "pour", "water_filled": "pour", "delivered": "payment"
}

var music_enabled := true
var effects_enabled := true
var suspended := false
var music := AudioStreamPlayer.new()
var effects: Dictionary = {}

func _ready():
	var loop: AudioStreamMP3 = MUSIC.duplicate()
	loop.loop = true
	music.stream = loop
	music.volume_db = linear_to_db(0.18)
	add_child(music)
	var streams := RECORDINGS.merged(Cues.make_streams())
	for cue in streams:
		var player := AudioStreamPlayer.new()
		player.stream = streams[cue]
		player.max_polyphony = 2
		# The synth samples already include the source's master attenuation.
		if RECORDINGS.has(cue):
			player.volume_db = linear_to_db(0.4 * (0.7 if cue == "stir" else 0.85))
		add_child(player)
		effects[cue] = player
	_update_music()

func toggle_music():
	music_enabled = not music_enabled
	_update_music()

func toggle_effects():
	effects_enabled = not effects_enabled
	if not effects_enabled:
		stop_effects()

func set_suspended(value: bool):
	suspended = value
	_update_music()
	if suspended:
		stop_effects()

func _update_music():
	if music_enabled and not suspended and not music.playing:
		music.play()
	music.stream_paused = suspended or not music_enabled

func stop_effects():
	for player in effects.values():
		player.stop()

func play_event(event: Dictionary, result: String, pilot: bool):
	if suspended or not effects_enabled:
		return
	var cue: String = ""
	match event.type:
		"interaction":
			cue = INTERACTION_CUES.get(event.action, "")
			if event.action == "measured" and not pilot:
				cue = "measure"
			elif event.action == "garnished":
				cue = "garnish"
		"ingredient_added":
			if event.stage == 3:
				cue = "measure"
		"conversation_started", "conversation_turn":
			cue = "dialogue"
		"pos_opened", "pos_closed":
			cue = "paper"
		"shift_settled":
			match result:
				"Bankrupt": cue = "bankrupt"
				"Successful week": cue = "thriving"
				"Week completed below target": cue = "below_target"
				_: cue = "receipt"
	if not cue.is_empty():
		effects[cue].play()
