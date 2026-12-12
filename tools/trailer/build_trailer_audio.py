"""Generate the 51.80s 48 kHz 16-bit stereo soundtrack for Sector 84 Trailer V4.

Synced directly to the 10-shot V4 fadeblack timeline:
   0.00 -  6.80s : Shot 1  - Siberian Taiga Overhead Lada Drive
   6.00 - 11.80s : Shot 2  - Forest Firebreak Exit & Plant Reveal
  10.95 - 17.15s : Shot 3  - Outside Compound Aerial Sweep
  16.30 - 21.10s : Shot 4  - Floor 1 Lobby Ceremonial Glide
  20.30 - 25.50s : Shot 5  - Turbine Hall Aerial Drone
  24.65 - 30.85s : Shot 6  - North Hallway Floor-to-Corridor Rise (brownout dip)
  30.05 - 34.85s : Shot 7  - Control Room A Pan
  34.05 - 39.65s : Shot 8  - Reactor Hall Elena Prowl & Crane Reveal
  38.90 - 43.70s : Shot 9  - K.O.M.R.A.D.-84 Mainframe Push-In
  43.00 - 51.80s : Shot 10 - Redline Blackout Climax & Live Title Reveal (slam @ 45.95s)
"""

from __future__ import annotations

import array
import math
import random
import wave
from pathlib import Path

SR: int = 48000
DURATION_SEC: float = 51.80
SLAM_SEC: float = 45.95
N_SAMPLES: int = int(round(DURATION_SEC * SR))

ROOT_DIR: Path = Path(__file__).resolve().parents[2]
OUT_WAV: Path = ROOT_DIR / ".qa_shots" / "trailer_build" / "trailer_master_audio.wav"


def read_wav_mono(rel_path: str) -> list[float]:
    path: Path = ROOT_DIR / rel_path
    if not path.exists():
        return []
    with wave.open(str(path), "rb") as w:
        ch: int = w.getnchannels()
        sw: int = w.getsampwidth()
        rate: int = w.getframerate()
        nframes: int = w.getnframes()
        raw: bytes = w.readframes(nframes)
    if sw != 2:
        return []
    pcm = array.array("h")
    pcm.frombytes(raw)
    if ch == 1:
        samples = [s / 32768.0 for s in pcm]
    else:
        samples = [
            sum(pcm[i + c] for c in range(ch)) / (ch * 32768.0)
            for i in range(0, len(pcm), ch)
        ]
    if rate == SR or len(samples) == 0:
        return samples
    out_len: int = int(round(len(samples) * SR / rate))
    resampled: list[float] = [0.0] * out_len
    ratio: float = (len(samples) - 1) / max(out_len - 1, 1)
    for i in range(out_len):
        pos = i * ratio
        idx = int(pos)
        frac = pos - idx
        s0 = samples[idx]
        s1 = samples[min(idx + 1, len(samples) - 1)]
        resampled[i] = s0 + (s1 - s0) * frac
    return resampled


def smoothstep(e0: float, e1: float, x: float) -> float:
    if e0 == e1:
        return 0.0 if x < e0 else 1.0
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3.0 - 2.0 * t)


def mix_oneshot(
    left: list[float],
    right: list[float],
    src: list[float],
    start_sec: float,
    gain: float,
    pan: float = 0.0,
    fade_in_sec: float = 0.01,
    fade_out_sec: float = 0.04,
) -> None:
    if not src:
        return
    start_idx = int(round(start_sec * SR))
    lg = gain * math.cos((pan + 1.0) * 0.25 * math.pi)
    rg = gain * math.sin((pan + 1.0) * 0.25 * math.pi)
    fi_n = max(1, int(round(fade_in_sec * SR)))
    fo_n = max(1, int(round(fade_out_sec * SR)))
    src_len = len(src)
    for k in range(src_len):
        idx = start_idx + k
        if idx < 0:
            continue
        if idx >= N_SAMPLES:
            break
        env = 1.0
        if k < fi_n:
            env *= k / fi_n
        if src_len - 1 - k < fo_n:
            env *= max(0.0, (src_len - 1 - k) / fo_n)
        v = src[k] * env
        left[idx] += v * lg
        right[idx] += v * rg


def mix_loop(
    left: list[float],
    right: list[float],
    src: list[float],
    start_sec: float,
    end_sec: float,
    gain: float,
    pan: float = 0.0,
    fade_in_sec: float = 0.40,
    fade_out_sec: float = 0.45,
    extra_env_fn=None,
) -> None:
    if not src:
        return
    s_idx = max(0, int(round(start_sec * SR)))
    e_idx = min(N_SAMPLES, int(round(end_sec * SR)))
    if e_idx <= s_idx:
        return
    src_len = len(src)
    lg = gain * math.cos((pan + 1.0) * 0.25 * math.pi)
    rg = gain * math.sin((pan + 1.0) * 0.25 * math.pi)
    for idx in range(s_idx, e_idx):
        t = idx / SR
        env = 1.0
        if fade_in_sec > 0.0:
            env *= smoothstep(start_sec, start_sec + fade_in_sec, t)
        if fade_out_sec > 0.0:
            env *= 1.0 - smoothstep(end_sec - fade_out_sec, end_sec, t)
        if extra_env_fn is not None:
            env *= extra_env_fn(t)
        v = src[(idx - s_idx) % src_len] * env
        left[idx] += v * lg
        right[idx] += v * rg


def build_audio() -> None:
    left: list[float] = [0.0] * N_SAMPLES
    right: list[float] = [0.0] * N_SAMPLES
    rng = random.Random(19840426)

    # ------------------------------------------------------------------
    # 1. Dark Analog Sub-Bass Drone (D1 = 36.71 Hz) across entire 51.80s
    # ------------------------------------------------------------------
    lp_state_l = 0.0
    lp_state_r = 0.0
    for i in range(N_SAMPLES):
        t = i / SR
        master_env = smoothstep(0.0, 1.40, t) * (1.0 - smoothstep(DURATION_SEC - 1.30, DURATION_SEC, t))
        hallway_dip = 1.0 - 0.35 * smoothstep(24.15, 24.65, t) * (1.0 - smoothstep(24.80, 25.45, t))
        post_slam_duck = 1.0 - 0.74 * smoothstep(SLAM_SEC - 0.02, SLAM_SEC + 0.10, t)
        swell = 0.58 + 0.42 * math.sin(2.0 * math.pi * 0.11 * t - 0.4)
        escalate = 0.52 + 0.74 * smoothstep(14.0, SLAM_SEC - 0.15, t)

        d_l = (
            0.55 * math.sin(2.0 * math.pi * 36.71 * t)
            + 0.30 * math.sin(2.0 * math.pi * 36.96 * t + 0.4)
            + 0.20 * math.sin(2.0 * math.pi * 55.00 * t)
            + 0.16 * math.sin(2.0 * math.pi * 73.42 * t + 0.7 * math.sin(2.0 * math.pi * 0.18 * t))
        )
        d_r = (
            0.55 * math.sin(2.0 * math.pi * 36.71 * t + 0.25)
            + 0.30 * math.sin(2.0 * math.pi * 36.47 * t + 1.1)
            + 0.20 * math.sin(2.0 * math.pi * 55.05 * t)
            + 0.16 * math.sin(2.0 * math.pi * 73.42 * t - 0.7 * math.sin(2.0 * math.pi * 0.18 * t))
        )

        dissonance_env = smoothstep(24.65, SLAM_SEC - 0.30, t) * (1.0 - smoothstep(SLAM_SEC - 0.02, SLAM_SEC + 0.20, t))
        dis_l = 0.18 * math.sin(2.0 * math.pi * 77.78 * t) + 0.10 * math.sin(2.0 * math.pi * 103.83 * t)
        dis_r = 0.18 * math.sin(2.0 * math.pi * 77.95 * t + 0.6) + 0.10 * math.sin(2.0 * math.pi * 104.10 * t)

        raw_l = d_l + dissonance_env * dis_l
        raw_r = d_r + dissonance_env * dis_r
        alpha = 0.035 + 0.095 * smoothstep(22.0, SLAM_SEC, t)
        lp_state_l += alpha * (raw_l - lp_state_l)
        lp_state_r += alpha * (raw_r - lp_state_r)

        g = 0.25 * master_env * hallway_dip * post_slam_duck * swell * escalate
        left[i] += lp_state_l * g
        right[i] += lp_state_r * g

    # ------------------------------------------------------------------
    # 2. Lada VAZ-2106 Inline-4 Cruising Hum & Gravel Whisper (0.30 -> 13.50s)
    # ------------------------------------------------------------------
    lada_s = int(round(0.30 * SR))
    lada_e = int(round(13.50 * SR))
    lada_lp = 0.0
    lada_gravel_lp = 0.0
    engine_phase = 0.0
    for idx in range(lada_s, lada_e):
        t = idx / SR
        env = smoothstep(0.30, 1.35, t) * (1.0 - smoothstep(10.80, 13.50, t))
        base_hz = 86.0 + 18.0 * smoothstep(1.0, 9.5, t) + 3.5 * math.sin(2.0 * math.pi * 0.45 * t)
        engine_phase += 2.0 * math.pi * base_hz / SR
        eng = (
            0.55 * math.sin(engine_phase)
            + 0.28 * math.sin(engine_phase * 2.0 + 0.3)
            + 0.14 * math.sin(engine_phase * 0.5)
        )
        lada_lp += 0.025 * (eng - lada_lp)
        gravel_raw = rng.uniform(-1.0, 1.0)
        lada_gravel_lp += 0.09 * (gravel_raw - lada_gravel_lp)
        sig = (lada_lp * 0.11 + lada_gravel_lp * 0.045) * env
        pan = -0.25 + 0.50 * smoothstep(0.30, 11.80, t)
        left[idx] += sig * math.cos((pan + 1.0) * 0.25 * math.pi)
        right[idx] += sig * math.sin((pan + 1.0) * 0.25 * math.pi)

    # ------------------------------------------------------------------
    # 3. Accelerating Heartbeat Sub-Pulse (17.50s -> 45.92s)
    # ------------------------------------------------------------------
    pulse_times: list[float] = []
    cur_t = 17.50
    while cur_t < SLAM_SEC - 0.10:
        pulse_times.append(cur_t)
        if cur_t < 24.65:
            interval = 60.0 / 54.0
        elif cur_t < 30.85:
            u = (cur_t - 24.65) / 6.20
            interval = 60.0 / (58.0 + 16.0 * u)
        elif cur_t < 34.85:
            u = (cur_t - 30.85) / 4.00
            interval = 60.0 / (74.0 + 12.0 * u)
        elif cur_t < 39.65:
            u = (cur_t - 34.85) / 4.80
            interval = 60.0 / (86.0 + 16.0 * u)
        else:
            u = (cur_t - 39.65) / max(0.1, (SLAM_SEC - 39.65))
            interval = 60.0 / (102.0 + 24.0 * u)
        cur_t += interval

    for pt in pulse_times:
        amp = 0.15 + 0.29 * smoothstep(17.5, SLAM_SEC - 0.2, pt)
        for sub_off, sub_amp in ((0.0, amp), (0.19, amp * 0.60)):
            t0 = pt + sub_off
            if t0 >= SLAM_SEC - 0.02:
                continue
            dur = 0.24
            s_i = int(round(t0 * SR))
            e_i = min(N_SAMPLES, s_i + int(round(dur * SR)))
            phase = 0.0
            for idx in range(s_i, e_i):
                dt = (idx - s_i) / SR
                freq = 64.0 * math.exp(-dt * 7.5) + 28.0
                phase += 2.0 * math.pi * freq / SR
                env = math.sin(math.pi * min(1.0, dt / 0.018)) if dt < 0.009 else math.exp(-dt * 15.0)
                thump = math.sin(phase) * env * sub_amp
                left[idx] += thump
                right[idx] += thump

    # ------------------------------------------------------------------
    # 4. Eerie Bowed-Metal Hallway Rise Swell (24.65s -> 30.85s)
    # ------------------------------------------------------------------
    hw_s = int(round(24.65 * SR))
    hw_e = int(round(30.85 * SR))
    bw_lp_l = 0.0
    bw_lp_r = 0.0
    for idx in range(hw_s, hw_e):
        t = idx / SR
        u = (t - 24.65) / 6.20
        env = smoothstep(0.05, 0.72, u) * (1.0 - smoothstep(0.90, 1.0, u))
        dip = 1.0 - 0.25 * math.sin(max(0.0, min(1.0, (u - 0.50) / 0.32)) * math.pi)
        w1 = math.sin(2.0 * math.pi * (146.83 + 1.8 * u) * t)
        w2 = math.sin(2.0 * math.pi * (155.56 - 0.9 * u) * t + 0.8)
        w3 = math.sin(2.0 * math.pi * 207.65 * t + 1.4)
        w4 = math.sin(2.0 * math.pi * 293.66 * t + 0.3 * math.sin(2.0 * math.pi * 2.2 * t))
        raw_l = 0.35 * w1 + 0.30 * w2 + 0.22 * w3 + 0.13 * w4
        raw_r = 0.30 * w1 + 0.35 * w2 + 0.20 * w3 + 0.15 * w4
        cutoff = 0.02 + 0.18 * (u * u)
        bw_lp_l += cutoff * (raw_l - bw_lp_l)
        bw_lp_r += cutoff * (raw_r - bw_lp_r)
        g = 0.21 * env * dip
        left[idx] += bw_lp_l * g
        right[idx] += bw_lp_r * g

    # ------------------------------------------------------------------
    # 5. Shepard-Style Tension Riser into Climax Slam (38.50s -> 45.93s)
    # ------------------------------------------------------------------
    ris_s = int(round(38.50 * SR))
    ris_e = int(round((SLAM_SEC - 0.02) * SR))
    phases = [0.0, 0.0, 0.0, 0.0]
    for idx in range(ris_s, ris_e):
        t = idx / SR
        u = (t - 38.50) / max(0.1, (SLAM_SEC - 38.50))
        env = smoothstep(0.0, 0.22, u) * (0.30 + 0.70 * (u * u))
        acc_l = 0.0
        acc_r = 0.0
        for oct_i in range(4):
            pos = (u * 1.75 + oct_i * 0.25) % 1.0
            freq = 65.0 * (2.0 ** (pos * 3.2))
            phases[oct_i] += 2.0 * math.pi * freq / SR
            bell = math.sin(math.pi * pos) ** 1.4
            tone = math.sin(phases[oct_i]) * bell
            pan_w = 0.5 + 0.3 * math.sin(oct_i * 1.7 + u * 4.0)
            acc_l += tone * pan_w
            acc_r += tone * (1.0 - pan_w)
        noise = rng.uniform(-1.0, 1.0) * (0.045 * (u ** 2.2))
        left[idx] += acc_l * 0.14 * env + noise
        right[idx] += acc_r * 0.14 * env - noise

    # ------------------------------------------------------------------
    # 6. Authentic Sector 84 Exterior & Interior Foley
    # ------------------------------------------------------------------
    s_wind = read_wav_mono("assets/audio/exterior/exterior_siberian_wind_loop.wav")
    s_cool = read_wav_mono("assets/audio/exterior/exterior_cooling_tower_roar_loop.wav")
    s_330kv = read_wav_mono("assets/audio/exterior/exterior_switchyard_330kv_hum_loop.wav")

    s_hum = read_wav_mono("assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav")
    s_turb = read_wav_mono("assets/audio/turbine_hall/k500_turbine_roar_50hz_loop.wav")
    s_steam = read_wav_mono("assets/audio/turbine_hall/steam_relief_hiss_loop.wav")
    s_room = read_wav_mono("assets/audio/reactor_hall/reactor_hall_room_tone_loop.wav")
    s_core = read_wav_mono("assets/audio/reactor_hall/rbmk_core_coolant_drone_loop.wav")
    s_geiger_idle = read_wav_mono("assets/audio/reactor_hall/dosimeter_geiger_idle_loop.wav")
    s_clack1 = read_wav_mono("assets/audio/reactor/rzm_contactor_clack_v01.wav")
    s_clack2 = read_wav_mono("assets/audio/reactor/rzm_contactor_clack_v02.wav")
    s_unlatch = read_wav_mono("assets/audio/doors/blast_bolt_unlatch_v01.wav")
    s_hiss = read_wav_mono("assets/audio/doors/blast_seal_hiss_v01.wav")
    s_bell = read_wav_mono("assets/audio/reactor/rzm_travel_bell_v1.wav")
    s_buzz = read_wav_mono("assets/audio/reactor/booth_interlock_buzz_v01.wav")
    s_arc1 = read_wav_mono("assets/audio/turbine_hall/hv_arc_crackle_v01.wav")
    s_arc2 = read_wav_mono("assets/audio/turbine_hall/hv_arc_crackle_v02.wav")
    s_slam = read_wav_mono("assets/audio/doors/blast_door_slam_v01.wav")
    geigers = [
        read_wav_mono("assets/audio/reactor/geiger_click_v01.wav"),
        read_wav_mono("assets/audio/reactor/geiger_click_v02.wav"),
        read_wav_mono("assets/audio/reactor/geiger_click_v03.wav"),
        read_wav_mono("assets/audio/reactor/geiger_click_v04.wav"),
    ]

    # Shots 1-3 (0.00-17.15s): Siberian wind, cooling towers & 330kV hum
    mix_loop(left, right, s_wind, 0.00, 17.15, 0.24, pan=-0.10, fade_in_sec=1.00, fade_out_sec=0.80)
    mix_loop(left, right, s_cool, 7.20, 17.15, 0.20, pan=0.28, fade_in_sec=1.60, fade_out_sec=0.80)
    mix_loop(left, right, s_330kv, 10.60, 17.15, 0.14, pan=-0.28, fade_in_sec=1.00, fade_out_sec=0.75)

    # Shot 4 (16.30-21.10s): Floor 1 Lobby hum & sparse Geiger clicks
    mix_loop(left, right, s_room, 16.30, 21.10, 0.14, pan=0.0, fade_in_sec=0.70, fade_out_sec=0.50)
    mix_loop(left, right, s_hum, 16.30, 21.10, 0.07, pan=-0.15, fade_in_sec=0.80, fade_out_sec=0.50)
    mix_oneshot(left, right, geigers[0], 17.20, 0.14, pan=0.20)
    mix_oneshot(left, right, geigers[1], 18.60, 0.15, pan=-0.20)
    mix_oneshot(left, right, geigers[2], 19.80, 0.13, pan=0.15)

    # Shot 5 (20.30-25.50s): Turbine Hall roar & steam hiss
    mix_loop(left, right, s_turb, 20.30, 25.50, 0.22, pan=0.0, fade_in_sec=0.55, fade_out_sec=0.60)
    mix_loop(left, right, s_steam, 20.30, 25.50, 0.13, pan=0.22, fade_in_sec=0.60, fade_out_sec=0.55)

    # Shot 6 (24.65-30.85s): North Hallway Rise w/ brownout dip
    mix_oneshot(left, right, s_unlatch, 24.75, 0.32, pan=-0.15)
    mix_oneshot(left, right, s_hiss, 24.95, 0.24, pan=0.15)

    def hallway_hum_env(t: float) -> float:
        u = (t - 24.65) / 6.20
        if 0.50 <= u <= 0.82:
            dip_t = math.sin(((u - 0.50) / 0.32) * math.pi)
            return 1.0 - 0.55 * dip_t + 0.12 * math.sin(t * 95.0) * dip_t
        return 1.0

    mix_loop(
        left,
        right,
        s_hum,
        24.65,
        30.85,
        0.19,
        pan=0.05,
        fade_in_sec=0.50,
        fade_out_sec=0.50,
        extra_env_fn=hallway_hum_env,
    )
    mix_loop(left, right, s_room, 24.65, 30.85, 0.18, pan=-0.05, fade_in_sec=0.50, fade_out_sec=0.50)

    # Shot 7 (30.05-34.85s): Control Room A room tone + relay clacks
    mix_loop(left, right, s_room, 30.05, 34.85, 0.22, pan=0.0, fade_in_sec=0.50, fade_out_sec=0.50)
    mix_oneshot(left, right, s_clack1, 31.40, 0.22, pan=-0.35)
    mix_oneshot(left, right, s_clack2, 33.40, 0.24, pan=0.30)

    # Shot 8 (34.05-39.65s): Reactor Hall Elena Prowl
    mix_loop(left, right, s_core, 34.05, 39.65, 0.26, pan=0.0, fade_in_sec=0.50, fade_out_sec=0.50)
    mix_loop(left, right, s_geiger_idle, 34.65, 39.65, 0.18, pan=0.25, fade_in_sec=0.60, fade_out_sec=0.45)
    mix_oneshot(left, right, s_bell, 35.10, 0.22, pan=-0.28)
    for k, gt in enumerate([35.5, 36.2, 36.9, 37.5, 38.1, 38.6, 39.0, 39.4]):
        mix_oneshot(left, right, geigers[k % 4], gt, 0.16 + 0.02 * k, pan=(k % 3 - 1) * 0.25)

    # Shot 9 (38.90-43.70s): K.O.M.R.A.D.-84 Mainframe
    mix_loop(left, right, s_room, 38.90, 43.70, 0.20, pan=0.0, fade_in_sec=0.35, fade_out_sec=0.40)
    mix_oneshot(left, right, s_buzz, 39.30, 0.22, pan=0.0)
    mix_oneshot(left, right, s_clack1, 41.20, 0.24, pan=-0.20)
    for k in range(13):
        gt = 39.50 + k * 0.29
        mix_oneshot(left, right, geigers[k % 4], gt, 0.18 + 0.012 * k, pan=math.sin(k) * 0.35)

    # Shot 10 (43.00-51.80s): Redline Blackout -> Climax Slam @ 45.95s -> live title tail
    mix_loop(left, right, s_turb, 43.00, SLAM_SEC, 0.32, pan=0.0, fade_in_sec=0.35, fade_out_sec=0.06)
    mix_oneshot(left, right, s_arc1, 43.35, 0.34, pan=0.35)
    mix_oneshot(left, right, s_arc2, 44.75, 0.38, pan=-0.30)

    mix_loop(left, right, s_steam, SLAM_SEC + 0.35, DURATION_SEC - 0.20, 0.075, pan=0.10, fade_in_sec=0.60, fade_out_sec=1.30)

    # ------------------------------------------------------------------
    # 7. Climax Blast-Door Slam & Sub Boom @ 45.95s + Lone Geiger @ 50.55s
    # ------------------------------------------------------------------
    mix_oneshot(left, right, s_slam, SLAM_SEC, 0.78, pan=0.0, fade_in_sec=0.002, fade_out_sec=0.14)
    boom_s = int(round(SLAM_SEC * SR))
    boom_e = min(N_SAMPLES, boom_s + int(round(2.6 * SR)))
    boom_phase = 0.0
    for idx in range(boom_s, boom_e):
        dt = (idx - boom_s) / SR
        freq = 72.0 * math.exp(-dt * 4.0) + 32.0
        boom_phase += 2.0 * math.pi * freq / SR
        env = min(1.0, dt / 0.006) * math.exp(-dt * 2.0)
        boom = math.sin(boom_phase) * env * 0.62
        left[idx] += boom
        right[idx] += boom

    mix_oneshot(left, right, geigers[2], DURATION_SEC - 1.25, 0.22, pan=0.12)

    # ------------------------------------------------------------------
    # 8. Analog Soft-Clip Glue & Normalize to -1.0 dBFS
    # ------------------------------------------------------------------
    peak = 1e-6
    for i in range(N_SAMPLES):
        l_v = math.tanh(left[i] * 1.15)
        r_v = math.tanh(right[i] * 1.15)
        left[i] = l_v
        right[i] = r_v
        peak = max(peak, abs(l_v), abs(r_v))

    target_peak = 10.0 ** (-1.0 / 20.0)
    scale = target_peak / peak

    interleaved = array.array("h")
    for i in range(N_SAMPLES):
        l_i = max(-32767, min(32767, int(round(left[i] * scale * 32767.0))))
        r_i = max(-32767, min(32767, int(round(right[i] * scale * 32767.0))))
        interleaved.append(l_i)
        interleaved.append(r_i)

    OUT_WAV.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT_WAV), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(interleaved.tobytes())
    print(f"[TRAILER-AUDIO-V4] Wrote {OUT_WAV} ({DURATION_SEC:.2f}s, 48kHz stereo, peak=-1.0dBFS)")


if __name__ == "__main__":
    build_audio()
