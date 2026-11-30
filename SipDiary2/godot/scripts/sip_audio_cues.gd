extends RefCounted
## Short versions of the Web Audio tones and filtered noise in InteractionAudio.ts.

const RATE := 22050
const MASTER_GAIN := 0.4

static func make_streams() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1740
	return {
		"dialogue": _stream([_tone(480, 0.045, 0.045, 600)]),
		"glass": _stream(_clink(1450, 0.18)),
		"placed": _stream(_clink(900, 0.06)),
		"measure": _stream([_rustle(rng, 0.32, 0.13, 850)] + _clink(1500, 0.07)),
		"pour": _stream([_rustle(rng, 0.25, 0.10, 750)]),
		"garnish": _stream([_rustle(rng, 0.08, 0.10, 2200), _tone(640, 0.11, 0.11, 860, 0.02)]),
		"discarded": _stream([_rustle(rng, 0.5, 0.15, 850), _tone(260, 0.12, 0.08, 120), _tone(190, 0.18, 0.06, 85, 0.12)]),
		"paper": _stream([_rustle(rng, 0.085, 0.07, 950)]),
		"receipt": _receipt(rng),
		"below_target": _stream([_tone(261.63, 0.35, 0.09), _tone(329.63, 0.4, 0.08, 0, 0.28), _tone(392, 0.7, 0.09, 0, 0.58)])
	}

static func _clink(pitch: float, volume: float) -> Array:
	return [_tone(pitch, 0.13, volume, pitch * 0.97), _tone(pitch * 1.47, 0.09, volume * 0.32, 0, 0.009)]

static func _receipt(rng: RandomNumberGenerator) -> AudioStreamWAV:
	var voices := [_rustle(rng, 0.25, 0.13, 1700), _tone(1800, 0.55, 0.025, 2400, 0.28)]
	for i in range(5):
		var pitch := 155.0 + i * 34.0
		voices.append(_tone(pitch, 1.2, 0.04, pitch * 1.25, i * 0.065, 0.1))
		voices.append(_rustle(rng, 0.065, 0.11, 1600 + (i % 2) * 800, 0.16 + i * 0.19))
	return _stream(voices)

static func _tone(pitch: float, duration: float, volume: float, end_pitch: float = 0, delay: float = 0, attack: float = 0.006) -> Dictionary:
	var samples := PackedFloat32Array()
	samples.resize(roundi(duration * RATE))
	var phase := 0.0
	if end_pitch == 0:
		end_pitch = pitch
	var step := pow(end_pitch / pitch, 1.0 / samples.size())
	for i in range(samples.size()):
		var time := float(i) / RATE
		samples[i] = sin(phase) * _envelope(time, duration, attack, volume)
		phase += TAU * pitch / RATE
		pitch *= step
	return {"offset": roundi(delay * RATE), "samples": samples}

static func _rustle(rng: RandomNumberGenerator, duration: float, volume: float, pitch: float, delay: float = 0) -> Dictionary:
	var samples := PackedFloat32Array()
	samples.resize(roundi(duration * RATE))
	# Band-pass biquad with the original Web Audio Q.
	var omega := TAU * pitch / RATE
	var alpha := sin(omega) / 1.4
	var input_gain := alpha / (1.0 + alpha)
	var feedback := 2.0 * cos(omega) / (1.0 + alpha)
	var decay := (1.0 - alpha) / (1.0 + alpha)
	var older_input := 0.0
	var old_input := 0.0
	var older_output := 0.0
	var old_output := 0.0
	for i in range(samples.size()):
		var noise := rng.randf_range(-1.0, 1.0)
		var output := input_gain * (noise - older_input) + feedback * old_output - decay * older_output
		samples[i] = output * _envelope(float(i) / RATE, duration, 0.008, volume)
		older_input = old_input
		old_input = noise
		older_output = old_output
		old_output = output
	return {"offset": roundi(delay * RATE), "samples": samples}

static func _envelope(time: float, duration: float, attack: float, volume: float) -> float:
	if time < attack:
		return 0.0001 * pow(volume / 0.0001, time / attack)
	return volume * pow(0.0001 / volume, (time - attack) / (duration - attack))

static func _stream(voices: Array) -> AudioStreamWAV:
	var length := 0
	for voice in voices:
		length = maxi(length, voice.offset + voice.samples.size())
	var mixed := PackedFloat32Array()
	mixed.resize(length)
	for voice in voices:
		for i in range(voice.samples.size()):
			mixed[voice.offset + i] += voice.samples[i]
	var data := PackedByteArray()
	data.resize(length * 2)
	for i in range(length):
		data.encode_s16(i * 2, roundi(clampf(mixed[i] * MASTER_GAIN, -1, 1) * 32767))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
