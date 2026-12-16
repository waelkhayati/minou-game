extends Node
## One-time waveform generation and playback through Godot's audio mixer.

enum Instrument { PAD, PIANO, STRINGS, CHOIR }

const MIX_BUS: StringName = &"Minou Symphony"
const MUSIC_BUS: StringName = &"Minou Music"
const EFFECTS_BUS: StringName = &"Minou Effects"
const INSTRUMENT_BUSES: Array[StringName] = [&"Minou Pads", &"Minou Piano", &"Minou Strings", &"Minou Choir"]
const CUTOFFS: Array[float] = [2000.0, 2600.0, 1500.0, 1100.0]
const SAMPLE_RATE: int = 24000
const BASE_FREQUENCY: float = 250.0
const WAVE_GAIN: float = 0.8


class Voice:
	var player: AudioStreamPlayer
	var gain: float
	var duration: float
	var attack: float
	var age: float
	var layer: int
	var decays: bool
	var transition_end: float = INF


var _samples: Array[AudioStreamWAV]
var _voices: Array[Voice]
var _mix_index: int
var _music_index: int
var _effects_index: int
var _music_gain: float = 0.55


func _ready() -> void:
	_mix_index = _bus(MIX_BUS, &"Master", 0.65)
	_music_index = _bus(MUSIC_BUS, MIX_BUS, 0.55)
	_effects_index = _bus(EFFECTS_BUS, MIX_BUS, 0.65)
	if AudioServer.get_bus_effect_count(_effects_index) == 0:
		_add_filter(_effects_index, 2600.0)
	if AudioServer.get_bus_effect_count(_mix_index) == 0:
		AudioServer.add_bus_effect(_mix_index, _reverb())
		var compressor: AudioEffectCompressor = AudioEffectCompressor.new()
		compressor.threshold = -14.0
		compressor.ratio = 3.0
		AudioServer.add_bus_effect(_mix_index, compressor)
	for index in range(INSTRUMENT_BUSES.size()):
		var bus_index: int = _bus(INSTRUMENT_BUSES[index], MUSIC_BUS, 1.0)
		if AudioServer.get_bus_effect_count(bus_index) == 0:
			_add_filter(bus_index, CUTOFFS[index])
		_samples.append(_waveform(index as Instrument))


func play_note(instrument: Instrument, pitch: int, gain: float, duration: float,
		attack: float, layer: int) -> void:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = _samples[instrument]
	player.bus = EFFECTS_BUS if layer < 0 else INSTRUMENT_BUSES[instrument]
	player.pitch_scale = 440.0 * pow(2.0, (pitch - 69.0) / 12.0) / BASE_FREQUENCY
	player.volume_db = -80.0
	add_child(player)
	var voice: Voice = Voice.new()
	voice.player = player
	voice.gain = gain / WAVE_GAIN
	voice.duration = duration
	voice.attack = attack
	voice.layer = layer
	voice.decays = instrument == Instrument.PIANO
	_voices.append(voice)
	player.play()


func set_volumes(music: float, sound_effects: float, duck: float) -> void:
	_music_gain = music
	AudioServer.set_bus_mute(_music_index, music == 0.0)
	AudioServer.set_bus_mute(_effects_index, sound_effects == 0.0)
	AudioServer.set_bus_volume_db(_music_index, linear_to_db(maxf(0.0001, music * duck)))
	AudioServer.set_bus_volume_db(_effects_index, linear_to_db(maxf(0.0001, sound_effects)))


func update_mix(seconds: float, layer_gains: PackedFloat32Array, duck: float) -> void:
	AudioServer.set_bus_volume_db(_music_index, linear_to_db(maxf(0.0001, _music_gain * duck)))
	for index in range(_voices.size() - 1, -1, -1):
		var voice: Voice = _voices[index]
		voice.age += seconds
		if voice.age >= minf(voice.duration, voice.transition_end):
			voice.player.stop()
			voice.player.queue_free()
			_voices.remove_at(index)
			continue
		var attack: float = minf(1.0, voice.age / voice.attack)
		var release: float = minf(1.0, (voice.duration - voice.age) / 0.16)
		release = minf(release, (voice.transition_end - voice.age) / 1.5)
		var decay: float = exp(-2.7 * voice.age / voice.duration) if voice.decays else 1.0
		var layer_gain: float = 1.0 if voice.layer < 0 else layer_gains[voice.layer]
		voice.player.volume_db = linear_to_db(maxf(0.0001,
			voice.gain * attack * release * decay * layer_gain))


func fade_out_music() -> void:
	for voice in _voices:
		if voice.layer >= 0:
			voice.transition_end = minf(voice.transition_end, voice.age + 1.5)


func silence() -> void:
	AudioServer.set_bus_mute(_mix_index, true)
	for voice in _voices:
		voice.player.stop()
		voice.player.queue_free()
	_voices.clear()
	# Reset the shared reverb so the old chord cannot ring out on resume.
	AudioServer.remove_bus_effect(_mix_index, 0)
	AudioServer.add_bus_effect(_mix_index, _reverb(), 0)


func unmute_mix() -> void:
	AudioServer.set_bus_mute(_mix_index, false)


func _bus(bus_name: StringName, destination: StringName, gain: float) -> int:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, destination)
	AudioServer.set_bus_volume_db(index, linear_to_db(gain))
	return index


func _add_filter(index: int, cutoff: float) -> void:
	var filter: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
	filter.cutoff_hz = cutoff
	filter.resonance = 0.5
	AudioServer.add_bus_effect(index, filter)


func _reverb() -> AudioEffectReverb:
	var effect: AudioEffectReverb = AudioEffectReverb.new()
	effect.wet = 0.19
	effect.room_size = 0.72
	effect.damping = 0.64
	effect.predelay_feedback = 0.12
	return effect


func _waveform(instrument: Instrument) -> AudioStreamWAV:
	var cycles: int = 1000 if instrument == Instrument.PAD or instrument == Instrument.STRINGS else 1
	# 250 Hz at 24 kHz has exactly 96 samples per period. The detuned tones
	# return to matching phases after 1,000 periods.
	var frames: int = 96 * cycles
	var pcm: PackedByteArray
	pcm.resize(frames * 2)
	for index in range(frames):
		var cycles_elapsed: float = index / 96.0
		var phase: float = TAU * cycles_elapsed
		var value: float
		match instrument:
			Instrument.PAD:
				value = 0.5 * (sin(phase * 0.999) + sin(phase * 1.001))
			Instrument.PIANO:
				value = sin(phase) + 0.18 * sin(2.0 * phase) + 0.06 * sin(3.0 * phase)
			Instrument.STRINGS:
				value = 0.4 * (_triangle(cycles_elapsed * 0.998) + _triangle(cycles_elapsed * 1.002))
				value += 0.12 * sin(2.0 * phase)
			Instrument.CHOIR:
				value = 0.55 * sin(phase) + 0.2 * sin(2.0 * phase) + 0.08 * sin(3.0 * phase)
		pcm.encode_s16(index * 2, roundi(value * WAVE_GAIN * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = pcm
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream


func _triangle(cycles: float) -> float:
	return 1.0 - 4.0 * absf(fposmod(cycles + 0.25, 1.0) - 0.5)
