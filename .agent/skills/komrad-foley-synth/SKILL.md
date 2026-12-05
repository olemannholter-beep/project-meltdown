---
name: komrad-foley-synth
description: >-
  Combines the meltdown-foley MCP server (Freesound CC0 + FFmpeg + SciPy 48kHz mono WAV) with
  Godot 4.7 AudioStreamPlayer3D, AudioStreamPolyphonic, and AudioStreamGenerator for tactile
  spatial control-room sound design in Sector 84.
---

# Komrad Foley Engineer — `meltdown-foley` MCP & Godot 4.7 Spatial Audio

> **Physical Sound Mandate:** Every switch clank, relay spark, dot-matrix screech, stamp thud, Geiger tick, and 50 Hz transformer hum is anchored to its 3D station hardware via `AudioStreamPlayer3D` and mastered cleanly to **48 kHz 16-bit mono WAV** (never muddy stereo room tails on point SFX).

---

## 1. `meltdown-foley` MCP Pipeline (`tools/foley_forge_mcp/server.py`)

`meltdown-foley` writes directly under `res://assets/audio/` (`SFX_ROOT = REPO_ROOT / "assets" / "audio"`). Keep all assets inside the caller's authorized domain subfolder (`reactor/`, `terminal/`, `inspector/`, or `music/`):

1. **`search_freesound_cc0(query, max_duration=10.0)`** — Searches Freesound APIv2 strictly filtered to `Creative Commons 0`.
2. **`fetch_and_master_sfx(sound_id, out_rel_path, pitch_semitones=0.0, trim_silence=True, lowpass_hz=0, highpass_hz=0, drive_gain_db=0.0, max_len_sec=0.0, variations=1, ...)`** — Downloads the CC0 HQ OGG preview, runs FFmpeg EQ/compression/limiting, outputs 1–N pitch/EQ variations as 48 kHz 16-bit mono `.wav`, and injects RIFF `smpl` seamless loop chunks when `out_rel_path` ends with `_loop.wav`.
3. **`synth_industrial_layer(preset, out_rel_path, variations=3)`** — Synthesizes physical SciPy + FFmpeg industrial layers directly into `assets/audio/`:
   - Key Sector 84 presets: `50hz_transformer_hum`, `warm_50hz_core_hum`, `arc_weld_zap`, `live_shock_zap`, `crt_flyback_whine`, `geiger_gm_bakelite`, `geiger_gm_burst`, `sub_chest_thud_80hz`, `sub_punch`, `multimeter_beep_clean`, `multimeter_buzz_short`.

---

## 2. Godot 4.7 Spatial Audio & Bus Architecture

- **Audio Buses (`default_bus_layout.tres`):** `Master` → `BunkerReverb` (tight concrete bunker `AudioEffectReverb`), `ReactorMachinery`, `TerminalCRT`, `InspectorDesk`, `Alarms`.
- **3D Spatialization (`AudioStreamPlayer3D`):**
  - Mount each `AudioStreamPlayer3D` as a child of its physical `Marker3D` anchor (`ShiftClutchAnchor`, `PravdaPrinterAnchor`, `CrtChassisAnchor`, `StampRackAnchor`).
  - Use `attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE`, `unit_size = 1.2`, `max_distance = 12.0`.
- **Rapid-Fire Layering (`AudioStreamPolyphonic`):**
  - Use `AudioStreamPolyphonic` (`polyphony = 16`) on `AudioStreamPlayer3D` for high-rate events (Geiger ticks, dot-matrix pin bursts, `spaker` drag detents) so overlapping transients never cut each other off.

---

## 3. Five Sector 84 Multi-Layered Sound Recipes

### A. `[SHIFT]` Bakelite Clutch Clanks + Relay Arc Sparks
- **Layers:** `sub_punch` (mechanical Bakelite stop thud) + CC0 heavy knife-switch clack (`reactor/clutch_clank_v01..03.wav`) + `arc_weld_zap` (`reactor/clutch_arc_v01..03.wav`) when `shift_clutch_engaged` flips `true`.
- During pointer drag of any `spaker` lever, trigger a subtle notched detent tick every `5 MW` step via `AudioStreamPolyphonic`.

### B. Pravda-84 Tractor-Feed Dot-Matrix Printer
- **Layers:** Rapid 9-pin impact printhead chatter (`inspector/pravda_pin_burst_v01..04.wav`) + carriage return servo + perforated tractor paper stepper click (`inspector/tractor_feed_step_v01..03.wav`).

### C. `[APPROVED]` / `[SHREDDED]` Rubber Ink Stamp Thuds
- **Layers:** `sub_chest_thud_80hz` (hollow wooden desk cavity thump) + crisp CC0 rubber-on-paper slap (`inspector/stamp_impact_v01..03.wav`) + pneumatic shredder whine when a directive hits the shredder throat.

### D. Geiger-Müller Radiation Clicks (`AudioStreamPolyphonic` + `GameState.core_temp`)
- Synthesize `geiger_gm_bakelite` (`reactor/geiger_tick_v01..06.wav`) and `geiger_gm_burst` (`reactor/geiger_burst_v01..03.wav`).
- Drive Poisson arrival rate in `_process(delta)` proportional to `(GameState.core_temp - Sector84Types.NOMINAL_TEMP_C)`:

```gdscript
class_name GeigerSpatialEmitter
extends AudioStreamPlayer3D

@export var tick_variants: Array[AudioStream] = []

var _poly_stream: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_poly_stream.polyphony = 16
	stream = _poly_stream
	bus = &"ReactorMachinery"
	attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	max_distance = 10.0
	play()


func _process(delta: float) -> void:
	if tick_variants.is_empty():
		return
	var heat_ratio: float = clampf(
		(GameState.core_temp - Sector84Types.NOMINAL_TEMP_C)
		/ (Sector84Types.MELTDOWN_TEMP_C - Sector84Types.NOMINAL_TEMP_C),
		0.0,
		1.0
	)
	var clicks_per_sec: float = lerpf(1.5, 36.0, heat_ratio * heat_ratio)
	if _rng.randf() < clicks_per_sec * delta:
		var playback: AudioStreamPlaybackPolyphonic = get_stream_playback() as AudioStreamPlaybackPolyphonic
		if playback != null:
			var clip: AudioStream = tick_variants[_rng.randi_range(0, tick_variants.size() - 1)]
			playback.play_stream(clip, 0.0, _rng.randf_range(-3.0, 0.0), _rng.randf_range(0.94, 1.08))
```

### E. 50 Hz Soviet Transformer Hum (Pitch & Filter Strain)
- Synthesize `warm_50hz_core_hum` as `reactor/transformer_hum_50hz_loop.wav` (automatic RIFF `smpl` seamless loop).
- Play continuously on `AudioStreamPlayer3D`; smoothly tween `pitch_scale` (`1.0 -> 1.38`) and bus `AudioEffectLowPassFilter.cutoff_hz` (`220 Hz -> 520 Hz`) whenever `GameState.shift_clutch_engaged` is `true` or `GameState.is_redline()` (`> 100 MW`).

### F. Procedural `AudioStreamGenerator` Fallback (Zero-Asset Emergency Tones)
- Reserve `AudioStreamGenerator` (`mix_rate = 48000.0`) strictly for live dynamic telemetry oscillators (such as K.O.M.R.A.D.-84 CRT carrier buzz or continuous klaxon sweep):

```gdscript
class_name KomradCarrierSynth
extends AudioStreamPlayer3D

var _phase: float = 0.0
var _carrier_hz: float = 880.0
var _playback: AudioStreamGeneratorPlayback = null


func _ready() -> void:
	var gen: AudioStreamGenerator = AudioStreamGenerator.new()
	gen.mix_rate = 48000.0
	gen.buffer_length = 0.08
	stream = gen
	play()
	_playback = get_stream_playback() as AudioStreamGeneratorPlayback


func _process(_delta: float) -> void:
	if _playback == null:
		return
	var frames: int = _playback.get_frames_available()
	var inc: float = _carrier_hz / 48000.0
	for _i: int in range(frames):
		var sample: float = sin(_phase * TAU) * 0.04
		_playback.push_frame(Vector2(sample, sample))
		_phase = fmod(_phase + inc, 1.0)
```
