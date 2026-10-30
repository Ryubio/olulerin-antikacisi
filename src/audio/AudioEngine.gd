extends Node
## 100% Procedural 8-bit Synthesizer and Audio Engine for "Ölülerin Antikacısı"
## Generates all sound effects and dynamic spooky chiptune music purely in code.

const SAMPLE_RATE: int = 22050

var _sfx_players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _is_audio_unlocked: bool = false
var _sounds: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Setup audio players pool with comfortable startup volume (-70% reduction)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = -12.0
		add_child(p)
		_sfx_players.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Music"
	_bgm_player.volume_db = -16.0
	add_child(_bgm_player)

	_generate_all_sfx()
	_start_procedural_chiptune_bgm()

func _input(event: InputEvent) -> void:
	if not _is_audio_unlocked and (event is InputEventMouseButton or event is InputEventKey):
		_is_audio_unlocked = true
		if _bgm_player and not _bgm_player.playing:
			_bgm_player.play()

func play_sfx(sound_name: String) -> void:
	if not _sounds.has(sound_name):
		return
	var stream: AudioStreamWAV = _sounds[sound_name]
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.play()
			return
	# If all busy, steal first
	_sfx_players[0].stream = stream
	_sfx_players[0].play()

# ----------------- SYNTHESIS ENGINE -----------------

func _generate_all_sfx() -> void:
	_sounds["coin_jingle"] = _synth_tones([987.77, 1318.51], [0.08, 0.15], "square")
	_sounds["register_ding"] = _synth_tones([1760.0, 2093.0], [0.1, 0.35], "sine")
	_sounds["skeleton_bone_rattle"] = _synth_percussion_burst(5, 0.03)
	_sounds["ghost_murmur"] = _synth_wobble(180.0, 240.0, 0.6)
	_sounds["zombie_groan"] = _synth_slide(160.0, 75.0, 0.7, "saw")
	_sounds["desk_slam"] = _synth_slam(65.0, 0.3)
	_sounds["success_stinger"] = _synth_tones([523.25, 659.25, 783.99, 1046.50], [0.08, 0.08, 0.08, 0.3], "square")
	_sounds["fail_stinger"] = _synth_tones([300.0, 280.0, 260.0, 240.0], [0.1, 0.1, 0.1, 0.35], "saw")
	_sounds["button_blip"] = _synth_tones([880.0], [0.04], "sine")
	_sounds["restoration_scrub"] = _synth_noise(0.2)
	_sounds["restoration_polish"] = _synth_slide(400.0, 800.0, 0.25, "sine")
	_sounds["curse_purify"] = _synth_tones([440.0, 554.37, 659.25, 880.0], [0.12, 0.12, 0.12, 0.45], "sine")

func _create_wav(byte_data: PackedByteArray, loop: bool = false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = byte_data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = byte_data.size()
	return wav

func _synth_tones(freqs: Array[float], durations: Array[float], wave_type: String) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	for i in range(freqs.size()):
		var freq: float = freqs[i]
		var dur: float = durations[i]
		var total_samples: int = int(dur * float(SAMPLE_RATE))
		for s in range(total_samples):
			var t: float = float(s) / float(SAMPLE_RATE)
			var env: float = 1.0 - (float(s) / float(total_samples)) # Decay envelope
			var val: float = 0.0
			match wave_type:
				"square":
					val = 1.0 if sin(2.0 * PI * freq * t) >= 0.0 else -1.0
				"saw":
					val = (fmod(t * freq, 1.0) * 2.0) - 1.0
				_: # sine
					val = sin(2.0 * PI * freq * t)
			var byte_val: int = clampi(int(128.0 + (val * env * 35.0)), 0, 255)
			bytes.append(byte_val)
	return _create_wav(bytes)

func _synth_slam(freq: float, duration: float) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var total_samples: int = int(duration * float(SAMPLE_RATE))
	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var env: float = exp(-t * 12.0)
		var val: float = sin(2.0 * PI * freq * t) + ((randf() * 2.0 - 1.0) * 0.4)
		var byte_val: int = clampi(int(128.0 + (val * env * 36.0)), 0, 255)
		bytes.append(byte_val)
	return _create_wav(bytes)

func _synth_slide(start_f: float, end_f: float, duration: float, wave_type: String) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var total_samples: int = int(duration * float(SAMPLE_RATE))
	for s in range(total_samples):
		var progress: float = float(s) / float(total_samples)
		var f: float = lerpf(start_f, end_f, progress)
		var t: float = float(s) / float(SAMPLE_RATE)
		var env: float = sin(progress * PI)
		var val: float = (fmod(t * f, 1.0) * 2.0) - 1.0 if wave_type == "saw" else sin(2.0 * PI * f * t)
		var byte_val: int = clampi(int(128.0 + (val * env * 35.0)), 0, 255)
		bytes.append(byte_val)
	return _create_wav(bytes)

func _synth_wobble(f1: float, f2: float, duration: float) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var total_samples: int = int(duration * float(SAMPLE_RATE))
	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var lfo: float = sin(2.0 * PI * 6.0 * t)
		var cur_f: float = lerpf(f1, f2, (lfo + 1.0) * 0.5)
		var val: float = sin(2.0 * PI * cur_f * t)
		var env: float = sin(float(s) / float(total_samples) * PI)
		var byte_val: int = clampi(int(128.0 + (val * env * 28.0)), 0, 255)
		bytes.append(byte_val)
	return _create_wav(bytes)

func _synth_percussion_burst(clicks: int, spacing: float) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var click_samples: int = int(spacing * float(SAMPLE_RATE))
	for c in range(clicks):
		for s in range(click_samples):
			var env: float = exp(-float(s) / 50.0)
			var val: float = (randf() * 2.0 - 1.0) * env
			var byte_val: int = clampi(int(128.0 + (val * 35.0)), 0, 255)
			bytes.append(byte_val)
	return _create_wav(bytes)

func _synth_noise(duration: float) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var total: int = int(duration * float(SAMPLE_RATE))
	for s in range(total):
		var env: float = 1.0 - (float(s) / float(total))
		var val: float = (randf() * 2.0 - 1.0) * env
		bytes.append(clampi(int(128.0 + val * 25.0), 0, 255))
	return _create_wav(bytes)

# ----------------- PROCEDURAL CHIPTUNE BGM -----------------

func _start_procedural_chiptune_bgm() -> void:
	# Minor key spooky melody: D minor (D4, F4, G4, A4, C5, Bb4, A4)
	var notes: Array[float] = [293.66, 349.23, 392.00, 440.00, 523.25, 466.16, 440.00, 392.00]
	var beat_dur: float = 0.22
	var total_beats: int = notes.size() * 4
	var total_samples: int = int(float(total_beats) * beat_dur * float(SAMPLE_RATE))
	var bytes := PackedByteArray()

	for s in range(total_samples):
		var t: float = float(s) / float(SAMPLE_RATE)
		var beat_idx: int = int(t / beat_dur) % notes.size()
		var note_f: float = notes[beat_idx]

		# Lead Square
		var lead: float = 1.0 if sin(2.0 * PI * note_f * t) >= 0.0 else -1.0
		# Bass Triangle
		var bass_f: float = note_f * 0.5
		var bass: float = (abs(fmod(t * bass_f, 1.0) - 0.5) * 4.0) - 1.0
		# Hi-hat noise burst on each beat start
		var sub_beat: float = fmod(t, beat_dur)
		var noise: float = (randf() * 2.0 - 1.0) * exp(-sub_beat * 35.0) if sub_beat < 0.08 else 0.0

		var mixed: float = (lead * 0.16) + (bass * 0.25) + (noise * 0.08)
		# Master digital volume lowered by ~70% (25.0 vs 85.0)
		var byte_val: int = clampi(int(128.0 + mixed * 25.0), 0, 255)
		bytes.append(byte_val)

	var bgm_wav: AudioStreamWAV = _create_wav(bytes, true)
	_bgm_player.stream = bgm_wav
	_bgm_player.volume_db = -18.0
	_bgm_player.play()
