extends Node2D
 
# Audio
var playback: AudioStreamGeneratorPlayback
var phase: float = 0.0
var button_active: bool = false  # true when Play button is toggled on
 
# Synth parameters
var frequency: float = 440.0
var slider_frequency: float = 440.0
var volume: float = 0.5
var wave_type: int = 0
var detune: float = 0.0
 
# Keyboard - maps key codes to frequencies (piano layout)
var note_map: Dictionary = {
	KEY_A: 261.63,   # C4
	KEY_W: 277.18,   # C#4
	KEY_S: 293.66,   # D4
	KEY_E: 311.13,   # D#4
	KEY_D: 329.63,   # E4
	KEY_F: 349.23,   # F4
	KEY_T: 369.99,   # F#4
	KEY_G: 392.00,   # G4
	KEY_Y: 415.30,   # G#4
	KEY_H: 440.00,   # A4
	KEY_U: 466.16,   # A#4
	KEY_J: 493.88,   # B4
	KEY_K: 523.25,   # C5
	KEY_O: 554.37,   # C#5
	KEY_L: 587.33,   # D5
	KEY_P: 622.25,   # D#5
}
 
var pressed_keys: Array = []
 
# Visualizer
var vis_bars: Array = []
var bar_count: int = 64
var sample_buffer: Array = []
var buffer_size: int = 128
 
func _ready():
	$WavePicker.add_item("Sine")
	$WavePicker.add_item("Square")
	$WavePicker.add_item("Triangle")
	$WavePicker.add_item("Sawtooth")
	$WavePicker.selected = 0
 
	$FreqSlider.value_changed.connect(_on_freq_changed)
	$VolSlider.value_changed.connect(_on_vol_changed)
	$DetuneSlider.value_changed.connect(_on_detune_changed)
	$WavePicker.item_selected.connect(_on_wave_changed)
	$PlayButton.pressed.connect(_on_play_pressed)
 
	_build_visualizer()
 
func _build_visualizer():
	var total_width = 952.0
	var bar_width = (total_width / bar_count) - 1.5
	for i in range(bar_count):
		var bar = ColorRect.new()
		bar.color = Color(0.3, 0.8, 1.0, 0.85)
		bar.size = Vector2(bar_width, 4.0)
		bar.position = Vector2(100.0 + i * (bar_width + 1.5), 108.0)
		add_child(bar)
		vis_bars.append(bar)
 
func _input(event):
	if event is InputEventKey and not event.echo:
		if event.keycode in note_map:
			if event.pressed:
				if not event.keycode in pressed_keys:
					pressed_keys.append(event.keycode)
				# Switch to this key's frequency
				frequency = note_map[event.keycode]
				$FreqLabel.text = "Frequency: " + str(int(frequency)) + " Hz"
				# Start audio if not already running
				if not $AudioStreamPlayer.playing:
					$AudioStreamPlayer.play()
					playback = $AudioStreamPlayer.get_stream_playback()
			else:
				pressed_keys.erase(event.keycode)
				if pressed_keys.size() > 0:
					# Fall back to the previously held key
					frequency = note_map[pressed_keys[-1]]
					$FreqLabel.text = "Frequency: " + str(int(frequency)) + " Hz"
				else:
					# No keys held — revert to slider frequency
					frequency = slider_frequency
					$FreqLabel.text = "Frequency: " + str(int(slider_frequency)) + " Hz"
					# Stop audio only if play button is also off
					if not button_active:
						$AudioStreamPlayer.stop()
						_reset_visualizer()
 
func _on_play_pressed():
	button_active = !button_active
	if button_active:
		frequency = slider_frequency
		$AudioStreamPlayer.play()
		playback = $AudioStreamPlayer.get_stream_playback()
		$PlayButton.text = "■  STOP"
	else:
		pressed_keys.clear()
		$AudioStreamPlayer.stop()
		$PlayButton.text = "▶  PLAY"
		frequency = slider_frequency
		_reset_visualizer()
 
func _on_freq_changed(value: float):
	slider_frequency = value
	if pressed_keys.size() == 0:
		frequency = value
	$FreqLabel.text = "Frequency: " + str(int(frequency)) + " Hz"
 
func _on_vol_changed(value: float):
	volume = value
	$VolLabel.text = "Volume: " + str(snappedf(value, 0.01))
 
func _on_detune_changed(value: float):
	detune = value
	$DetuneLabel.text = "Detune: " + str(snappedf(value, 0.1)) + " cents"
 
func _on_wave_changed(index: int):
	wave_type = index
 
func _process(_delta):
	if $AudioStreamPlayer.playing:
		if playback == null:
			playback = $AudioStreamPlayer.get_stream_playback()
		_fill_buffer()
		_update_visualizer()
 
func _fill_buffer():
	var detune_factor = pow(2.0, detune / 1200.0)
	var actual_freq = frequency * detune_factor
	var increment = actual_freq / AudioServer.get_mix_rate()
	var frames = playback.get_frames_available()
	for i in range(frames):
		var sample = _get_sample(phase)
		playback.push_frame(Vector2(sample, sample) * volume)
		phase = fmod(phase + increment, 1.0)
		sample_buffer.append(sample)
		if sample_buffer.size() > buffer_size:
			sample_buffer.pop_front()
 
func _get_sample(p: float) -> float:
	match wave_type:
		0: return sin(p * TAU)
		1: return 1.0 if p < 0.5 else -1.0
		2: return 1.0 - abs(p - 0.5) * 4.0
		3: return (p * 2.0) - 1.0
	return 0.0
 
func _update_visualizer():
	for i in range(bar_count):
		var sample_index = int((float(i) / bar_count) * sample_buffer.size())
		var raw = 0.0
		if sample_index < sample_buffer.size():
			raw = abs(sample_buffer[sample_index]) * volume
		var bar_height = clamp(raw * 80.0, 4.0, 80.0)
		var bar = vis_bars[i]
		bar.size.y = bar_height
		bar.position.y = 110.0 - bar_height
		var hue = fmod((frequency / 1200.0) + float(i) / bar_count * 0.3, 1.0)
		bar.color = Color.from_hsv(hue, 0.7, 1.0, 0.9)
 
func _reset_visualizer():
	for bar in vis_bars:
		bar.size.y = 4.0
		bar.position.y = 108.0
		bar.color = Color(0.3, 0.8, 1.0, 0.85)
