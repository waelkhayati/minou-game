extends Node
## Schedules the V0.13 chord layers and feedback voices independently of input scoring.

const SymphonyVoices = preload("res://scripts/symphony_voices.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")
const Constellations = preload("res://scripts/constellation_catalog.gd")
const LYRE_SOUNDSCAPE: int = 4
const NAMES: Array[String] = ["Celestial Drift", "Ocean of Stars", "Dreamscape", "Stellar Journey",
	Constellations.REWARDS[Constellations.Shape.LYRE]]
const ROOT_NOTES: Array[int] = [48, 45, 50, 48, 45]
const PACES: Array[float] = [1.0, 0.85, 0.75, 1.25, 0.64]
const CHORDS: Array = [
	[[0, 4, 7, 14], [9, 12, 16, 19], [5, 9, 12, 16], [7, 11, 14, 21]],
	[[0, 3, 7, 14], [8, 12, 15, 19], [3, 7, 10, 17], [10, 14, 17, 19]],
	[[0, 7, 14, 17], [5, 9, 12, 19], [7, 12, 14, 21], [2, 5, 9, 16]],
	[[0, 4, 7, 12], [5, 9, 12, 16], [9, 12, 16, 19], [7, 11, 14, 21]],
	[[0, 7, 12, 16], [5, 9, 12, 19], [2, 5, 9, 17], [7, 10, 14, 17]],
]
const LAYER_COMBOS: Array[int] = [0, 3, 5, 10, 15, 20]
const CAPTURE_DUCK: float = 0.72
const DUCK_RECOVERY_SECONDS: float = 0.7
const HAPTICS: Dictionary = {
	WaveJourney.Event.CAPTURE: [12],
	WaveJourney.Event.PERFECT: [12, 35, 12],
	WaveJourney.Event.MILESTONE: [12, 40, 18, 45, 24],
	WaveJourney.Event.MISS: [35],
	WaveJourney.Event.TIMEOUT: [18, 45, 10],
}


class Note:
	var instrument: SymphonyVoices.Instrument
	var pitch: int
	var gain: float
	var duration: float
	var attack: float
	var layer: int
	var starts: float


var haptics_enabled: bool
var soundscape: int

var _voices: SymphonyVoices = SymphonyVoices.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _pending: Array[Note]
var _gains: PackedFloat32Array = PackedFloat32Array([1, 0, 0, 0, 0, 0])
var _clock: float
var _chord_ends: float
var _piano_at: float
var _arp_at: float
var _duck: float = 1.0
var _chord_index: int
var _note_index: int
var _tier: int
var _playing: bool
var _suspended: bool = true
var _haptic_pattern: Array
var _pulse_index: int
var _pulse_at: float


func _ready() -> void:
	add_child(_voices)


static func ambient_pitch(pitch: int) -> int:
	return pitch - 12 if pitch > 84 else pitch


func set_volumes(music: float, sound_effects: float) -> void:
	_voices.set_volumes(music, sound_effects, _duck)


func begin(seed: int, lyre: bool = false) -> void:
	_rng.seed = seed ^ 0x5818e709
	var selected: int = LYRE_SOUNDSCAPE if lyre else _rng.randi_range(0, LYRE_SOUNDSCAPE - 1)
	if _playing and selected == soundscape:
		return
	_voices.fade_out_music()
	_pending.clear()
	soundscape = selected
	_chord_index = 0
	_note_index = 0
	resume(0)
	print("MINOU_SYMPHONY begin soundscape=%s" % NAMES[soundscape])


func suspend() -> void:
	_suspended = true
	_playing = false
	_pending.clear()
	_haptic_pattern = []
	_voices.silence()


func resume(streak: int) -> void:
	_suspended = false
	var continuing: bool = _playing
	_playing = true
	_tier = _tier_for(streak)
	_duck = 1.0
	if not continuing:
		for layer in range(_gains.size()):
			_gains[layer] = 1.0 if layer == 0 else 0.0
	_voices.unmute_mix()
	_schedule_chord()
	_piano_at = _clock + 1.0
	_arp_at = _clock + 2.0 / PACES[soundscape]
	_start_pending()


func advance(seconds: float, streak: int) -> void:
	if _suspended:
		return
	_clock += seconds
	if _playing:
		if _clock >= _chord_ends:
			_chord_index = (_chord_index + 1) % 4
			_tier = _tier_for(streak)
			_schedule_chord()
		else:
			var next_tier: int = _tier_for(streak)
			for layer in range(_tier + 1, next_tier + 1):
				_schedule_sustained_layer(layer, _chord_ends - _clock)
			_tier = next_tier
		if _clock >= _piano_at:
			_schedule_piano()
		if _clock >= _arp_at:
			_schedule_arp()
		for layer in range(1, _gains.size()):
			var target: float = 1.0 if layer <= _tier else 0.0
			var fade: float = 0.7 if target > _gains[layer] else 1.3
			_gains[layer] = move_toward(_gains[layer], target, seconds / fade)
	_duck = move_toward(_duck, 1.0, seconds * (1.0 - CAPTURE_DUCK) / DUCK_RECOVERY_SECONDS)
	_start_pending()
	_voices.update_mix(seconds, _gains, _duck)
	_step_haptics()


func feedback(event: WaveJourney.Event, precision: float) -> void:
	if _suspended:
		return
	var root_note: int = ROOT_NOTES[soundscape]
	var chord: Array = CHORDS[soundscape][_chord_index]
	match event:
		WaveJourney.Event.CAPTURE, WaveJourney.Event.PERFECT, WaveJourney.Event.MILESTONE:
			var pitch: int = root_note + int(chord[_note_index % chord.size()]) + 12
			_note_index += 1
			_effect(pitch, 0.22, 1.15)
			_effect(pitch + 12, 0.045 * precision, 1.15)
			if precision >= WaveJourney.PERFECT_PRECISION:
				_effect(root_note + int(chord[2]) + 24, 0.06, 1.15)
				_effect(pitch + 24, 0.025, 1.15)
			if event == WaveJourney.Event.MILESTONE:
				for index in range(chord.size()):
					_effect(root_note + int(chord[index]) + 12, 0.095, 1.0, index * 0.12)
			_duck = CAPTURE_DUCK
		WaveJourney.Event.MISS:
			_effect(root_note, 0.15, 0.42)
			_effect(root_note - 5, 0.13, 0.55, 0.12)
		WaveJourney.Event.TIMEOUT:
			_effect(root_note + 12, 0.13, 0.35)
			_effect(root_note, 0.13, 0.58, 0.16)
	_queue_haptics(HAPTICS.get(event, []))
	_start_pending()


func finish(has_art: bool) -> void:
	if _suspended or not _playing:
		return
	var root_note: int = ROOT_NOTES[soundscape]
	var chord: Array = CHORDS[soundscape][_chord_index]
	for index in range(chord.size()):
		_effect(root_note + int(chord[chord.size() - 1 - index]), 0.11, 0.85, index * 0.14)
		if has_art:
			_effect(root_note + int(chord[index]) + 12, 0.08, 1.15, 0.8 + index * 0.14)
	_queue_haptics([30, 65, 20, 65, 10])
	_start_pending()


func _tier_for(streak: int) -> int:
	for layer in range(LAYER_COMBOS.size() - 1, 0, -1):
		if streak >= LAYER_COMBOS[layer]:
			return layer
	return 0


func _schedule_chord() -> void:
	var duration: float = _rng.randf_range(6.0, 9.0) / PACES[soundscape]
	_chord_ends = _clock + duration
	for layer in range(_tier + 1):
		_schedule_sustained_layer(layer, duration)


func _schedule_sustained_layer(layer: int, duration: float) -> void:
	var root_note: int = ROOT_NOTES[soundscape]
	var chord: Array = CHORDS[soundscape][_chord_index]
	match layer:
		0:
			for index in range(chord.size()):
				_music(SymphonyVoices.Instrument.PAD, root_note + int(chord[index]),
					0.07 / (1.0 + index * 0.3), duration + 2.0, 1.5, layer, index * 0.3)
		2:
			for offset: int in chord:
				_music(SymphonyVoices.Instrument.STRINGS, root_note + offset + 12, 0.045, duration + 1.0, 1.5, layer)
		3:
			_music(SymphonyVoices.Instrument.PAD, root_note + int(chord[0]) - 12, 0.065, duration, 0.5, layer)
		4:
			for offset: int in chord:
				_music(SymphonyVoices.Instrument.CHOIR, root_note + offset + 12, 0.026, duration, 1.5, layer)
		5:
			_music(SymphonyVoices.Instrument.STRINGS, root_note + int(chord[0]) + 24, 0.035, duration, 1.5, layer)
			_music(SymphonyVoices.Instrument.CHOIR, root_note + int(chord[2]) + 24, 0.028, duration, 1.5, layer)


func _schedule_piano() -> void:
	var pace: float = PACES[soundscape]
	var chord: Array = CHORDS[soundscape][_chord_index]
	var note: int = ROOT_NOTES[soundscape] + int(chord[_rng.randi_range(0, chord.size() - 1)]) + 24
	if _tier >= 1:
		_music(SymphonyVoices.Instrument.PIANO, note, 0.085, 2.2, 0.012, 1)
		if _rng.randf() < 0.60:
			_music(SymphonyVoices.Instrument.PIANO, note + 12, 0.055, 2.2, 0.012, 1)
	else:
		_music(SymphonyVoices.Instrument.PIANO, note, 0.038, 2.8, 0.04, 0)
	_piano_at = _clock + _rng.randf_range(1.4, 3.4) / (pace * (1.0 + _tier * 0.1))


func _schedule_arp() -> void:
	_arp_at = _clock + _rng.randf_range(2.0, 3.6) / PACES[soundscape]
	if _tier < 3:
		return
	var root_note: int = ROOT_NOTES[soundscape]
	var chord: Array = CHORDS[soundscape][_chord_index]
	var remaining: Array = chord.duplicate()
	for step in range(chord.size()):
		var index: int = _rng.randi_range(0, remaining.size() - 1)
		_music(SymphonyVoices.Instrument.PIANO, root_note + int(remaining.pop_at(index)) + 12,
			0.042, 1.6, 0.04, 3, step * 0.24)
	if _tier == 5:
		_music(SymphonyVoices.Instrument.PIANO, root_note + int(chord[3]) + 24, 0.07, 2.2, 0.012, 5)
		_music(SymphonyVoices.Instrument.PIANO, root_note + int(chord[1]) + 24, 0.045, 2.2, 0.012, 5, 0.24)


func _music(instrument: SymphonyVoices.Instrument, pitch: int, gain: float, duration: float,
		attack: float, layer: int, delay: float = 0.0) -> void:
	var soft_gain: float = gain * 0.72 if soundscape == LYRE_SOUNDSCAPE else gain
	_note(instrument, ambient_pitch(pitch), soft_gain, duration, attack, layer, delay)


func _effect(pitch: int, gain: float, duration: float, delay: float = 0.0) -> void:
	_note(SymphonyVoices.Instrument.PIANO, pitch, gain, duration, 0.025, -1, delay)


func _note(instrument: SymphonyVoices.Instrument, pitch: int, gain: float, duration: float,
		attack: float, layer: int, delay: float) -> void:
	var note: Note = Note.new()
	note.instrument = instrument
	note.pitch = pitch
	note.gain = gain
	note.duration = duration
	note.attack = attack
	note.layer = layer
	note.starts = _clock + delay
	_pending.append(note)


func _start_pending() -> void:
	for index in range(_pending.size() - 1, -1, -1):
		var note: Note = _pending[index]
		if note.starts <= _clock:
			_pending.remove_at(index)
			if note.layer <= _tier:
				_voices.play_note(note.instrument, note.pitch, note.gain, note.duration, note.attack, note.layer)


func _queue_haptics(pattern: Array) -> void:
	if not haptics_enabled or not OS.has_feature("android") or pattern.is_empty():
		return
	_haptic_pattern = pattern
	_pulse_index = 0
	_pulse_at = _clock
	_step_haptics()


func _step_haptics() -> void:
	if not haptics_enabled or _pulse_index >= _haptic_pattern.size() or _clock < _pulse_at:
		return
	var duration: int = _haptic_pattern[_pulse_index]
	Input.vibrate_handheld(duration)
	_pulse_index += 2
	if _pulse_index < _haptic_pattern.size():
		_pulse_at = _clock + (duration + int(_haptic_pattern[_pulse_index - 1])) / 1000.0
