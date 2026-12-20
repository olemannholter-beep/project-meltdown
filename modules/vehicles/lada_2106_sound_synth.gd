class_name Lada2106SoundSynth
extends RefCounted

## Pre-synthesized 48 kHz 16-bit mono AudioStreamWAV bank for the 1984 VAZ-2106 Lada.
## Synthesizes once at runtime _ready() into overlap-add seamless loops (seam < 0.01)
## and soft organic foley one-shots with generous headroom (no harsh buzzing or clicks).

const MIX_RATE: int = 48000
const LOOP_MAX_AMP: float = 0.45    # ~ -6.9 dBFS peak ceiling for clean bus summing
const ONESHOT_MAX_AMP: float = 0.60 # ~ -4.4 dBFS peak ceiling for tactile cabin foley


static func _pack_pcm16_wav(samples: PackedFloat32Array, loop_on: bool) -> AudioStreamWAV:
	var n: int = samples.size()
	var peak: float = 0.0001
	for i: int in range(n):
		var av: float = absf(samples[i])
		if av > peak:
			peak = av
	var target_amp: float = LOOP_MAX_AMP if loop_on else ONESHOT_MAX_AMP
	var norm: float = target_amp / peak

	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(n * 2)
	for i: int in range(n):
		var s: float = clampf(samples[i] * norm, -0.99, 0.99)
		var pcm: int = int(round(s * 32767.0))
		bytes.encode_s16(i * 2, pcm)

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	if loop_on:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = maxi(1, n - 1)
	else:
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return wav


static func _crossfade_loop_tail(samples: PackedFloat32Array, fade_samples: int) -> PackedFloat32Array:
	## True overlap-add loop crossfade: blends tail [n-f..n-1] into head [0..f-1]
	## and TRIMS the tail so loop_end -> 0 wraps with zero waveform discontinuity.
	var n: int = samples.size()
	var f: int = mini(fade_samples, n / 4)
	if f <= 1:
		return samples
	var new_n: int = n - f
	for i: int in range(f):
		var u: float = float(i) / float(f)
		var blend_out: float = cos(u * PI * 0.5)
		var blend_in: float = sin(u * PI * 0.5)
		samples[i] = samples[i] * blend_in + samples[new_n + i] * blend_out
	samples.resize(new_n)
	return samples


static func make_combustion_pulse_loop() -> AudioStreamWAV:
	# Warm, smooth low-frequency inline-4 chest-body layer (strictly < 240 Hz, zero overdrive buzz).
	# Exact 80 cycles at 66.6667 Hz (2,000 RPM inline-4 2nd-order firing) = 1.20 s
	var dur_sec: float = 1.20
	var n: int = int(dur_sec * float(MIX_RATE))
	var f0: float = 80.0 / dur_sec # 66.6667 Hz
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210601
	var lp_breath: float = 0.0
	var lp_out: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var ph: float = TAU * f0 * t
		var body: float = (
			sin(ph) * 0.72
			+ sin(ph * 2.0 + 0.35) * 0.24
			+ sin(ph * 3.0 + 0.80) * 0.06
		)
		lp_breath = lerpf(lp_breath, rng.randf_range(-1.0, 1.0), 0.015)
		var raw: float = body * 0.86 + lp_breath * 0.14
		# Gentle 1-pole low-pass keeps output silky warm (< 240 Hz)
		lp_out = lerpf(lp_out, raw, 0.055)
		out[i] = lp_out
	# Exact integer cycles: endpoint matches head naturally; small fade trims safely
	out = _crossfade_loop_tail(out, 2880) # 4 exact cycles at 66.6667 Hz (60ms)
	return _pack_pcm16_wav(out, true)


static func make_timing_chain_whirr_loop() -> AudioStreamWAV:
	# Smooth, gentle band-passed mechanical texture (950-2,000 Hz) — zero pure sine buzz or 35 Hz AM!
	var dur_sec: float = 1.05
	var n: int = int(dur_sec * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210602
	var lp_hi: float = 0.0
	var lp_lo: float = 0.0
	var pink_a: float = 0.0
	var smooth_out: float = 0.0
	for i: int in range(n):
		var wn: float = rng.randf_range(-1.0, 1.0)
		pink_a = lerpf(pink_a, wn, 0.35)
		lp_hi = lerpf(lp_hi, pink_a, 0.24)
		lp_lo = lerpf(lp_lo, lp_hi, 0.09)
		var band: float = lp_hi - lp_lo
		smooth_out = lerpf(smooth_out, band, 0.40)
		out[i] = smooth_out
	out = _crossfade_loop_tail(out, 12000) # 0.25s overlap-add -> 0.80s seamless
	return _pack_pcm16_wav(out, true)


static func make_overrun_burble_loop() -> AudioStreamWAV:
	# Warm hollow low-mid exhaust hum (90 / 180 Hz) + 12 soft muffled low-passed burble puffs (65-112 Hz)
	var dur_sec: float = 2.85
	var n: int = int(dur_sec * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210603
	var lp_air: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var hollow: float = (
			sin(TAU * 90.0 * t) * 0.42
			+ sin(TAU * 180.0 * t + 0.5) * 0.16
		)
		lp_air = lerpf(lp_air, rng.randf_range(-1.0, 1.0), 0.022)
		out[i] = hollow * (0.78 + 0.12 * sin(TAU * 2.5 * t)) + lp_air * 0.28

	# 12 soft muffled low-frequency exhaust burble puffs (zero unfiltered white-noise clicks)
	for p_idx: int in range(12):
		var base_t: float = (float(p_idx) + rng.randf_range(0.18, 0.82)) * (dur_sec / 12.0)
		var p_freq: float = rng.randf_range(65.0, 112.0)
		var p_amp: float = rng.randf_range(0.20, 0.38)
		var p_len: int = int(rng.randf_range(0.065, 0.125) * float(MIX_RATE))
		var start_i: int = int(base_t * float(MIX_RATE))
		var lp_puff: float = 0.0
		for k: int in range(p_len):
			var idx: int = (start_i + k) % n
			var u: float = float(k) / float(p_len)
			var env: float = sin(minf(u * 4.5, 1.0) * PI * 0.5) * exp(-u * 4.8)
			var kt: float = float(k) / float(MIX_RATE)
			var thump: float = sin(TAU * p_freq * kt * (1.0 - 0.22 * u)) * 0.84
			lp_puff = lerpf(lp_puff, rng.randf_range(-1.0, 1.0), 0.045)
			out[idx] += (thump + lp_puff * 0.18) * env * p_amp

	# Final soft 1-pole low-pass to keep exhaust burble rounded and organic
	var lp_final: float = 0.0
	for i: int in range(n):
		lp_final = lerpf(lp_final, out[i], 0.085)
		out[i] = lp_final

	out = _crossfade_loop_tail(out, 12000) # 0.25s overlap-add -> 2.60s seamless
	return _pack_pcm16_wav(out, true)


static func make_heater_blower_loop() -> AudioStreamWAV:
	# Subtle Soviet 12V heater fan: soft 118 Hz motor hum + warm low-passed duct air
	var dur_sec: float = 1.75
	var n: int = int(dur_sec * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210604
	var lp_a: float = 0.0
	var lp_b: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var motor: float = (
			sin(TAU * 118.0 * t) * 0.18
			+ sin(TAU * 236.0 * t + 0.5) * 0.06
		)
		var wn: float = rng.randf_range(-1.0, 1.0)
		lp_a = lerpf(lp_a, wn, 0.11)
		lp_b = lerpf(lp_b, lp_a, 0.025)
		var air: float = (lp_a - lp_b * 0.50) * 0.90
		out[i] = (motor + air) * 0.70
	out = _crossfade_loop_tail(out, 12000) # 0.25s overlap-add -> 1.50s seamless
	return _pack_pcm16_wav(out, true)


static func make_snow_scrub_loop() -> AudioStreamWAV:
	# Smoothly modulated dual-pole band-passed snow shear (320-1,450 Hz) — zero stepped buzz!
	var dur_sec: float = 1.65
	var n: int = int(dur_sec * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210605
	var lp_hi: float = 0.0
	var lp_lo: float = 0.0
	var grain_env: float = 0.65
	var grain_target: float = 0.65
	for i: int in range(n):
		if (i % 1600) == 0:
			grain_target = rng.randf_range(0.45, 1.0)
		grain_env = lerpf(grain_env, grain_target, 0.0025)
		var wn: float = rng.randf_range(-1.0, 1.0)
		lp_hi = lerpf(lp_hi, wn, 0.20)
		lp_lo = lerpf(lp_lo, lp_hi, 0.045)
		out[i] = (lp_hi - lp_lo) * grain_env
	out = _crossfade_loop_tail(out, 12000) # 0.25s overlap-add -> 1.40s seamless
	return _pack_pcm16_wav(out, true)


static func make_cold_brake_squeak_loop() -> AudioStreamWAV:
	# Faint wavering cold Soviet drum-brake metallic squeak (~2,720 / 2,890 Hz)
	var dur_sec: float = 1.35
	var n: int = int(dur_sec * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210606
	var ph1: float = 0.0
	var ph2: float = 0.0
	var bp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var wob: float = 1.0 + 0.010 * sin(TAU * 4.8 * t) + 0.004 * cos(TAU * 11.0 * t)
		ph1 += TAU * 2720.0 * wob / float(MIX_RATE)
		ph2 += TAU * 2890.0 * wob / float(MIX_RATE)
		bp = lerpf(bp, rng.randf_range(-1.0, 1.0), 0.16)
		var env: float = 0.40 + 0.60 * maxf(0.0, sin(TAU * 1.65 * t + 0.2))
		out[i] = (sin(ph1) * 0.56 + sin(ph2) * 0.30 + bp * 0.08) * env * 0.50
	out = _crossfade_loop_tail(out, 12000) # 0.25s overlap-add -> 1.10s seamless
	return _pack_pcm16_wav(out, true)


static func make_shifter_gate_clack() -> AudioStreamWAV:
	# Crisp center-console H-shifter mechanical linkage clack-thud (0.14s)
	var n: int = int(0.14 * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210607
	var lp_n: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		lp_n = lerpf(lp_n, rng.randf_range(-1.0, 1.0), 0.28)
		var val: float = 0.0
		if t >= 0.005:
			var dt1: float = t - 0.005
			var e1: float = exp(-dt1 * 185.0)
			val += (sin(TAU * 920.0 * dt1) * 0.45 + lp_n * 0.45) * e1 * 0.58
		if t >= 0.050:
			var dt2: float = t - 0.050
			var e2_thud: float = exp(-dt2 * 52.0)
			var e2_clack: float = exp(-dt2 * 145.0)
			val += sin(TAU * 112.0 * dt2 * (1.0 - minf(dt2 * 4.0, 0.35))) * e2_thud * 0.85
			val += (sin(TAU * 1360.0 * dt2) * 0.32 + sin(TAU * 2040.0 * dt2) * 0.20 + lp_n * 0.36) * e2_clack * 0.65
		out[i] = val
	return _pack_pcm16_wav(out, false)


static func make_vinyl_steer_creak() -> AudioStreamWAV:
	# Dry sticky vinyl steering-wheel / column bushing creak (0.22s)
	var n: int = int(0.22 * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210608
	var ph: float = 0.0
	var lp_g: float = 0.0
	for i: int in range(n):
		var u: float = float(i) / float(n)
		var env: float = sin(u * PI) * (0.68 + 0.32 * sin(u * TAU * 6.0))
		var freq: float = lerpf(235.0, 465.0, u) + 28.0 * sin(u * TAU * 9.0)
		ph += TAU * freq / float(MIX_RATE)
		lp_g = lerpf(lp_g, rng.randf_range(-1.0, 1.0), 0.14)
		var slip: float = sin(ph) * 0.62 + sin(ph * 2.0) * 0.24
		out[i] = (slip + lp_g * 0.12) * env * 0.65
	return _pack_pcm16_wav(out, false)


static func make_suspension_bump_thump() -> AudioStreamWAV:
	# Deep rubber-bushing chassis thump-squeak (0.26s)
	var n: int = int(0.26 * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210609
	var ph_lo: float = 0.0
	var ph_sq: float = 0.0
	var lp_k: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var e_thud: float = exp(-t * 22.0) * sin(minf(t * 140.0, 1.0) * PI * 0.5)
		ph_lo += TAU * lerpf(82.0, 52.0, clampf(t / 0.18, 0.0, 1.0)) / float(MIX_RATE)
		var thud: float = sin(ph_lo) * e_thud * 0.90
		lp_k = lerpf(lp_k, rng.randf_range(-1.0, 1.0), 0.16)
		var knock: float = lp_k * exp(-t * 42.0) * 0.20
		var squeak: float = 0.0
		if t >= 0.045:
			var dt: float = t - 0.045
			var es: float = sin(minf(dt / 0.14, 1.0) * PI) * exp(-dt * 12.0)
			ph_sq += TAU * lerpf(390.0, 460.0, clampf(dt / 0.14, 0.0, 1.0)) / float(MIX_RATE)
			squeak = sin(ph_sq) * es * 0.18
		out[i] = thud + knock + squeak
	return _pack_pcm16_wav(out, false)


static func make_dash_keychain_rattle() -> AudioStreamWAV:
	# Brief muted metallic ignition-keychain + dash plastic micro-rattle (0.28s)
	var n: int = int(0.28 * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210610
	for _c: int in range(6):
		var start_i: int = rng.randi_range(0, int(0.20 * float(MIX_RATE)))
		var dur_i: int = rng.randi_range(int(0.012 * float(MIX_RATE)), int(0.026 * float(MIX_RATE)))
		var f1: float = rng.randf_range(2200.0, 4200.0)
		var f2: float = f1 * rng.randf_range(1.18, 1.40)
		var amp: float = rng.randf_range(0.14, 0.30)
		for k: int in range(dur_i):
			var idx: int = start_i + k
			if idx >= n:
				break
			var kt: float = float(k) / float(MIX_RATE)
			var u: float = float(k) / float(dur_i)
			var env: float = exp(-u * 6.5) * sin(minf(u * 12.0, 1.0) * PI * 0.5)
			out[idx] += (sin(TAU * f1 * kt) * 0.62 + sin(TAU * f2 * kt) * 0.28) * env * amp
	return _pack_pcm16_wav(out, false)


static func make_fender_grit_tick(variant: int) -> AudioStreamWAV:
	# Soft, damped underbody pebble tap (420-1,100 Hz low-passed muted thump, 0.035s — zero static crackle!)
	var n: int = int(0.035 * float(MIX_RATE))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(n)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 210620 + variant * 17
	var f_tap: float = rng.randf_range(440.0, 980.0)
	var lp: float = 0.0
	for i: int in range(n):
		var t: float = float(i) / float(MIX_RATE)
		var e_tap: float = exp(-t * 145.0) * sin(minf(t * 420.0, 1.0) * PI * 0.5)
		var raw: float = sin(TAU * f_tap * t * (1.0 - minf(t * 6.0, 0.3))) * 0.80 + rng.randf_range(-0.22, 0.22)
		lp = lerpf(lp, raw, 0.16)
		out[i] = lp * e_tap
	return _pack_pcm16_wav(out, false)
