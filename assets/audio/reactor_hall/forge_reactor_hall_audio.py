"""Meltdown is Propaganda v2 — Sector 84 Hallway & Central Reactor Hall Spatial Audio Forge.

Synthesizes and masters bone-dry 48 kHz 16-bit mono WAV loops into res://assets/audio/reactor_hall/
using tools/foley_forge_mcp/server.py.
"""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

import numpy as np
from scipy import signal

REPO_ROOT: Path = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO_ROOT / "tools" / "foley_forge_mcp"))

import server as foley  # noqa: E402

OUT_DIR: Path = REPO_ROOT / "assets" / "audio" / "reactor_hall"
SR: int = foley.TARGET_SAMPLE_RATE  # 48000 Hz


def _master_loop(raw_samples: np.ndarray, dst: Path, lowpass_hz: int = 0, highpass_hz: int = 0, drive_db: float = 0.0) -> dict:
    dst.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as td:
        raw_wav: Path = Path(td) / "raw.wav"
        foley._write_numpy_wav(raw_samples.astype(np.float32), raw_wav)
        dur, rms, frames = foley._render_ffmpeg_master(
            src_path=raw_wav,
            dst_path=dst,
            pitch_semitones=0.0,
            trim_silence=False,
            lowpass_hz=lowpass_hz,
            highpass_hz=highpass_hz,
            drive_gain_db=drive_db,
            max_len_sec=0.0,
            start_trim_sec=0.0,
            is_loop=True,
        )
    return {"path": str(dst.relative_to(REPO_ROOT)), "duration_sec": round(dur, 4), "rms": round(rms, 5), "frames": frames, "loop": True}


def synth_corridor_fluorescent_hum_50hz() -> np.ndarray:
    """50 Hz Soviet magnetic fluorescent ballast buzz + subtle irregular starter crackle."""
    rng = np.random.default_rng(84401)
    dur: float = 3.2
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    buzz: np.ndarray = (
        0.55 * np.sin(2.0 * np.pi * 100.0 * t)
        + 0.34 * np.sin(2.0 * np.pi * 200.0 * t + 0.5)
        + 0.18 * np.sin(2.0 * np.pi * 300.0 * t + 1.1)
        + 0.08 * np.sin(2.0 * np.pi * 50.0 * t)
    )
    flutter: np.ndarray = 0.84 + 0.14 * np.sin(2.0 * np.pi * 1.35 * t) * np.cos(2.0 * np.pi * 3.1 * t)
    hiss: np.ndarray = signal.sosfilt(
        signal.butter(3, [1400.0, 4800.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * 0.16
    return (buzz * flutter * 0.45 + hiss).astype(np.float32)


def synth_rbmk_core_coolant_drone() -> np.ndarray:
    """Deep muffled RBMK-1000 biological shield sub-bass circulation pump & graphite resonance."""
    rng = np.random.default_rng(84402)
    dur: float = 4.8
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    sub: np.ndarray = (
        0.58 * np.sin(2.0 * np.pi * 36.0 * t)
        + 0.42 * np.sin(2.0 * np.pi * 50.0 * t + 0.4)
        + 0.25 * np.sin(2.0 * np.pi * 72.0 * t + 1.0)
        + 0.14 * np.sin(2.0 * np.pi * 108.0 * t + 2.0)
    )
    white: np.ndarray = rng.normal(0.0, 1.0, n)
    coolant: np.ndarray = signal.sosfilt(signal.butter(4, [45.0, 220.0], btype="bandpass", fs=SR, output="sos"), white) * 2.2
    throb: np.ndarray = 0.90 + 0.10 * np.sin(2.0 * np.pi * 0.42 * t)
    return ((sub * 0.55 + coolant * 0.65) * throb).astype(np.float32)


def synth_dosimeter_geiger_idle() -> np.ndarray:
    """Sparse irregular background ДП-64 / РЗБ-04 Geiger-Muller tube clicks over subtle hum."""
    rng = np.random.default_rng(84403)
    dur: float = 4.0
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    out: np.ndarray = np.sin(2.0 * np.pi * 60.0 * t) * 0.018
    # Place ~22 sharp Poisson-like GM tube clicks across 4.0 seconds
    click_times: np.ndarray = np.sort(rng.uniform(0.08, dur - 0.10, size=22))
    c_len: int = int(SR * 0.008)
    ct: np.ndarray = np.arange(c_len, dtype=np.float64) / SR
    click_kern: np.ndarray = (
        np.sin(2.0 * np.pi * 3200.0 * ct) * 0.55 + np.sin(2.0 * np.pi * 6100.0 * ct) * 0.45
    ) * np.exp(-ct / 0.0012)
    for t0 in click_times:
        idx: int = int(t0 * SR)
        end_i: int = min(n, idx + c_len)
        amp: float = float(rng.uniform(0.55, 1.0))
        out[idx:end_i] += click_kern[: end_i - idx] * amp * 0.72
    return out.astype(np.float32)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifest: list[dict] = [
        _master_loop(synth_corridor_fluorescent_hum_50hz(), OUT_DIR / "corridor_fluorescent_hum_50hz.wav", lowpass_hz=5200, highpass_hz=40, drive_db=0.0),
        _master_loop(synth_rbmk_core_coolant_drone(), OUT_DIR / "rbmk_core_coolant_drone_loop.wav", lowpass_hz=680, highpass_hz=20, drive_db=1.0),
        _master_loop(synth_dosimeter_geiger_idle(), OUT_DIR / "dosimeter_geiger_idle_loop.wav", lowpass_hz=8800, highpass_hz=120, drive_db=0.0),
    ]
    print(json.dumps({"generated": len(manifest), "files": manifest}, indent=2))


if __name__ == "__main__":
    main()
