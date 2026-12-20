"""Generate the clean 61.20s 48 kHz 16-bit stereo audio canvas for Sector 84 Trailer V6.

Contains ONLY:
  1. Subtle Lada VAZ-2106 inline-4 driving hum & faint snow/gravel whisper (0.20s -> 17.60s)
     with a soft cabin warmth during Shot 2 Dashboard POV and a gentle drive-by Doppler swell
     during Shot 3's 3D title drop, fading smoothly to silence before Shot 4.
  2. Distant Siberian wolf howl (`taiga_distant_wolf_howl_v1.wav`) during Shot 3's 3D title drop (start @ 13.50s).

Everything after 17.60s (Shots 4-11) is strict 0.0 digital silence so custom music can be layered in post.
"""

from __future__ import annotations

import array
import math
import random
import wave
from pathlib import Path

SR: int = 48000
DURATION_SEC: float = 61.20
N_SAMPLES: int = int(round(DURATION_SEC * SR))

ROOT_DIR: Path = Path(__file__).resolve().parents[2]
OUT_WAV: Path = ROOT_DIR / ".qa_shots" / "trailer_build" / "trailer_master_audio.wav"


def read_wav_mono(rel_path: str) -> list[float]:
    path: Path = ROOT_DIR / rel_path
    if not path.exists():
        raise FileNotFoundError(f"Missing audio file: {path}")
    with wave.open(str(path), "rb") as w:
        ch: int = w.getnchannels()
        sw: int = w.getsampwidth()
        rate: int = w.getframerate()
        nframes: int = w.getnframes()
        raw: bytes = w.readframes(nframes)
    if sw != 2:
        raise ValueError(f"Expected 16-bit PCM WAV, got {sw * 8}-bit: {path}")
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


def build_audio() -> None:
    left: list[float] = [0.0] * N_SAMPLES
    right: list[float] = [0.0] * N_SAMPLES
    rng = random.Random(19840426)

    # ------------------------------------------------------------------
    # 1. Slight Lada VAZ-2106 Driving Noise (Shots 1-3: 0.20s -> 17.60s)
    # ------------------------------------------------------------------
    lada_s = int(round(0.20 * SR))
    lada_e = int(round(17.60 * SR))
    lada_lp = 0.0
    lada_gravel_lp = 0.0
    engine_phase = 0.0
    for idx in range(lada_s, lada_e):
        t = idx / SR
        env = smoothstep(0.20, 1.35, t) * (1.0 - smoothstep(15.20, 17.60, t))
        # Subtle warm interior cabin weighting during Shot 2 Dashboard POV (4.75 -> 11.35s)
        cabin_w = smoothstep(4.75, 5.55, t) * (1.0 - smoothstep(10.50, 11.35, t))
        # Soft drive-by swell & gentle Doppler drop around 12.10s as Lada passes title drop in Shot 3
        passby_env = math.exp(-((t - 12.10) / 1.15) ** 2)
        doppler = (
            -9.5
            * math.tanh((t - 12.10) / 0.90)
            * smoothstep(10.60, 11.30, t)
            * (1.0 - smoothstep(14.00, 15.20, t))
        )
        base_hz = 86.0 + 10.0 * smoothstep(0.5, 11.5, t) + doppler + 2.5 * math.sin(2.0 * math.pi * 0.42 * t)
        engine_phase += 2.0 * math.pi * base_hz / SR
        eng = (
            0.56 * math.sin(engine_phase)
            + 0.26 * math.sin(engine_phase * 2.0 + 0.3)
            + 0.14 * math.sin(engine_phase * 0.5)
        )
        eng_cut = (0.020 - 0.006 * cabin_w) + 0.020 * passby_env
        lada_lp += eng_cut * (eng - lada_lp)
        gravel_raw = rng.uniform(-1.0, 1.0)
        gravel_cut = (0.065 - 0.020 * cabin_w) + 0.035 * passby_env
        lada_gravel_lp += gravel_cut * (gravel_raw - lada_gravel_lp)
        eng_gain = 0.075 + 0.020 * cabin_w + 0.065 * passby_env
        gravel_gain = 0.030 - 0.008 * cabin_w + 0.025 * passby_env
        sig = (lada_lp * eng_gain + lada_gravel_lp * gravel_gain) * env
        pan = -0.25 + 0.45 * smoothstep(11.10, 14.20, t)
        left[idx] += sig * math.cos((pan + 1.0) * 0.25 * math.pi)
        right[idx] += sig * math.sin((pan + 1.0) * 0.25 * math.pi)

    # ------------------------------------------------------------------
    # 2. Siberian Wolf Howl during Shot 3 Title Drop (start @ 13.50s)
    # ------------------------------------------------------------------
    s_wolf = read_wav_mono("assets/audio/exterior/taiga_distant_wolf_howl_v1.wav")
    mix_oneshot(left, right, s_wolf, 13.50, 0.52, pan=-0.25, fade_in_sec=0.25, fade_out_sec=0.65)

    # Strict digital zero after 17.60s (beyond wolf howl tail)
    peak = 1e-6
    for i in range(N_SAMPLES):
        peak = max(peak, abs(left[i]), abs(right[i]))

    # Keep spacious headroom (-4.5 dBFS peak) so the howl and subtle Lada sit cleanly under post music
    target_peak = 10.0 ** (-4.5 / 20.0)
    scale = target_peak / peak if peak > target_peak else 1.0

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
    print(f"[TRAILER-AUDIO-V6] Wrote {OUT_WAV} ({DURATION_SEC:.2f}s, 48kHz stereo, raw_peak={peak:.3f}, scale={scale:.3f})")


if __name__ == "__main__":
    build_audio()
