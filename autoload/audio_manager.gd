extends Node
## Tạo hiệu ứng âm thanh hoạt hình dễ thương bằng code (không cần file .wav bên ngoài).

var _players: Dictionary = {}
var _streams: Dictionary = {}


func _ready() -> void:
	_streams["click"] = _make_tone(640.0, 0.06, 0.22, 820.0)
	_streams["pop"] = _make_tone(480.0, 0.08, 0.25, 760.0)
	_streams["correct"] = _make_chord([523.25, 659.25, 783.99], 0.28, 0.22)
	_streams["wrong"] = _make_tone(260.0, 0.20, 0.24, 180.0)
	_streams["fanfare"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.11, 0.24)
	_streams["unlock"] = _make_arpeggio([440.0, 554.37, 659.25, 880.0], 0.09, 0.22)

	for key in _streams.keys():
		var p := AudioStreamPlayer.new()
		p.stream = _streams[key]
		add_child(p)
		_players[key] = p


func play_sfx(name: String) -> void:
	if SaveManager.is_muted():
		return
	if not _players.has(name):
		return
	var vol := SaveManager.get_sfx_volume()
	if vol <= 0.01:
		return
	var p: AudioStreamPlayer = _players[name]
	p.volume_db = linear_to_db(vol)
	p.play()


func _make_tone(freq_start: float, duration: float, amplitude: float, freq_end: float = -1.0) -> AudioStreamWAV:
	var mix_rate := 22050
	var samples := int(mix_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	var target_freq := freq_start if freq_end < 0.0 else freq_end
	var phase := 0.0
	for i in samples:
		var t := float(i) / float(samples)
		var f := lerpf(freq_start, target_freq, t)
		var env := sin(t * PI)
		var val := sin(phase) * amplitude * env
		phase += TAU * f / float(mix_rate)
		var s := int(clampf(val, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, s)
	return _wrap_wav(data, mix_rate)


func _make_chord(freqs: Array, duration: float, amplitude: float) -> AudioStreamWAV:
	var mix_rate := 22050
	var samples := int(mix_rate * duration)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / float(samples)
		var env := pow(1.0 - t, 0.85) * minf(t * 20.0, 1.0)
		var val := 0.0
		for f in freqs:
			val += sin(TAU * float(f) * float(i) / float(mix_rate))
		val = (val / float(max(freqs.size(), 1))) * amplitude * env
		var s := int(clampf(val, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, s)
	return _wrap_wav(data, mix_rate)


func _make_arpeggio(freqs: Array, note_dur: float, amplitude: float) -> AudioStreamWAV:
	var mix_rate := 22050
	var per_note := int(mix_rate * note_dur)
	var total := per_note * freqs.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	for idx in freqs.size():
		var f := float(freqs[idx])
		for i in per_note:
			var t := float(i) / float(per_note)
			var env := (1.0 - t * 0.65) * minf(t * 25.0, 1.0)
			var val := sin(TAU * f * float(i) / float(mix_rate)) * amplitude * env
			var out_i := idx * per_note + i
			var s := int(clampf(val, -1.0, 1.0) * 32767.0)
			data.encode_s16(out_i * 2, s)
	return _wrap_wav(data, mix_rate)


func _wrap_wav(pcm: PackedByteArray, mix_rate: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.data = pcm
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	return wav
