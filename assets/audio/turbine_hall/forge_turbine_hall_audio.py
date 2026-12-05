"""Meltdown is Propaganda v2 — Sector 84 Basement Turbine Hall Spatial Audio Forge.

Synthesizes and masters bone-dry 48 kHz 16-bit mono WAV beds & one-shots into
res://assets/audio/turbine_hall/ using the exact NumPy + SciPy + FFmpeg + RIFF 'smpl'
loop-chunk pipeline from tools/foley_forge_mcp/server.py.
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

OUT_DIR: Path = REPO_ROOT / "assets" / "audio" / "turbine_hall"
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


def _master_oneshot(raw_samples: np.ndarray, dst: Path, lowpass_hz: int = 0, highpass_hz: int = 0, drive_db: float = 0.0) -> dict:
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
            is_loop=False,
        )
    return {"path": str(dst.relative_to(REPO_ROOT)), "duration_sec": round(dur, 4), "rms": round(rms, 5), "frames": frames, "loop": False}


def synth_k500_roar_50hz() -> np.ndarray:
    """Deep 50Hz sub-bass K-500-65/3000 turbine roar + heavy steam-casing chest rumble."""
    rng = np.random.default_rng(84001)
    dur: float = 4.4
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Fundamental 50Hz (3000 RPM synchronous Soviet grid) + sub-harmonic & casing harmonics
    mod: np.ndarray = 1.0 + 0.04 * np.sin(2.0 * np.pi * 0.75 * t) + 0.025 * np.sin(2.0 * np.pi * 1.9 * t)
    hum: np.ndarray = (
        0.52 * np.sin(2.0 * np.pi * 50.0 * t)
        + 0.34 * np.sin(2.0 * np.pi * 100.0 * t + 0.4)
        + 0.18 * np.sin(2.0 * np.pi * 150.0 * t + 1.1)
        + 0.12 * np.sin(2.0 * np.pi * 25.0 * t + 0.2)
    ) * mod
    # Heavy broadband steam-chest low/mid turbine roar
    white: np.ndarray = rng.normal(0.0, 1.0, n)
    low_roar: np.ndarray = signal.sosfilt(signal.butter(4, [38.0, 260.0], btype="bandpass", fs=SR, output="sos"), white) * 2.4
    mid_body: np.ndarray = signal.sosfilt(signal.butter(3, [220.0, 780.0], btype="bandpass", fs=SR, output="sos"), white) * 0.55
    return (hum * 0.65 + low_roar * 0.55 + mid_body * 0.25).astype(np.float32)


def synth_k500_bearing_whine() -> np.ndarray:
    """3000 RPM metallic shaft bearing & turbine-blade harmonic whine (pitch-driven by MW load)."""
    rng = np.random.default_rng(84002)
    dur: float = 3.4
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    drift: np.ndarray = 0.0025 * np.sin(2.0 * np.pi * 0.58 * t)
    phase: np.ndarray = np.cumsum(1.0 + drift) / SR
    whine: np.ndarray = (
        0.34 * np.sin(2.0 * np.pi * 300.0 * phase)
        + 0.28 * np.sin(2.0 * np.pi * 600.0 * phase + 0.7)
        + 0.22 * np.sin(2.0 * np.pi * 1185.0 * phase + 1.3)
        + 0.14 * np.sin(2.0 * np.pi * 2370.0 * phase + 0.2)
        + 0.08 * np.sin(2.0 * np.pi * 3550.0 * phase + 2.1)
    )
    # Metallic oil-film bearing hiss texture
    air: np.ndarray = signal.sosfilt(
        signal.butter(3, [950.0, 4200.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * 0.35
    return (whine * 0.52 + air * 0.42).astype(np.float32)


def synth_steam_relief_hiss() -> np.ndarray:
    """Pressurized high-frequency steam relief valve stack hiss with resonant nozzle turbulence."""
    rng = np.random.default_rng(84003)
    dur: float = 3.8
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    white: np.ndarray = rng.normal(0.0, 1.0, n)
    # Turbulent steam jet core + high crisp hiss + low pipe resonance
    jet_hi: np.ndarray = signal.sosfilt(signal.butter(4, [1800.0, 9600.0], btype="bandpass", fs=SR, output="sos"), white) * 1.15
    jet_mid: np.ndarray = signal.sosfilt(signal.butter(3, [700.0, 2400.0], btype="bandpass", fs=SR, output="sos"), white) * 0.72
    nozzle_whistle: np.ndarray = signal.sosfilt(signal.butter(4, [3100.0, 3900.0], btype="bandpass", fs=SR, output="sos"), white) * 0.45
    # Subtle relief-valve spring flutter (6–11 Hz organic modulation)
    flutter: np.ndarray = 0.88 + 0.08 * np.sin(2.0 * np.pi * 5.8 * t) + 0.04 * np.sin(2.0 * np.pi * 11.3 * t + 0.9)
    return ((jet_hi + jet_mid + nozzle_whistle) * flutter * 0.65).astype(np.float32)


def synth_hv_knife_clank(seed_idx: int) -> np.ndarray:
    """Heavy 3-phase copper knife-switch snap + Bakelite stop thud."""
    rng = np.random.default_rng(84100 + seed_idx)
    dur: float = 0.42
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Bakelite stop body thud
    thud: np.ndarray = np.sin(2.0 * np.pi * (140.0 * np.exp(-t / 0.032) + 46.0) * t) * np.exp(-t / 0.055) * 0.85
    # Heavy copper jaw snap transient (triple-phase micro-stagger 0ms, 14ms, 28ms)
    clank: np.ndarray = np.zeros(n, dtype=np.float64)
    for delay_ms, freq in ((0.0, 1420.0 + seed_idx * 90.0), (14.0, 1890.0), (26.0, 2410.0 - seed_idx * 70.0)):
        ts = np.maximum(0.0, t - delay_ms * 0.001)
        active = (t >= delay_ms * 0.001).astype(np.float64)
        ring = (np.sin(2.0 * np.pi * freq * ts) + 0.55 * np.sin(2.0 * np.pi * freq * 1.62 * ts)) * np.exp(-ts / 0.042)
        burst = signal.sosfilt(signal.butter(3, [1200.0, 6800.0], btype="bandpass", fs=SR, output="sos"), rng.normal(0.0, 1.0, n)) * np.exp(-ts / 0.018)
        clank += active * (ring * 0.48 + burst * 0.72)
    fade = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.04))
    return ((thud + clank * 0.85) * fade).astype(np.float32)


def synth_hv_door_clank() -> np.ndarray:
    """Stamped steel cabinet door metallic latch slam + resonance."""
    rng = np.random.default_rng(84200)
    dur: float = 0.48
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    panel: np.ndarray = (
        0.55 * np.sin(2.0 * np.pi * 195.0 * t) * np.exp(-t / 0.085)
        + 0.35 * np.sin(2.0 * np.pi * 340.0 * t + 0.4) * np.exp(-t / 0.065)
        + 0.25 * np.sin(2.0 * np.pi * 620.0 * t + 1.1) * np.exp(-t / 0.045)
    )
    impact: np.ndarray = signal.sosfilt(
        signal.butter(3, [120.0, 2600.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * np.exp(-t / 0.032) * 1.1
    fade = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.05))
    return ((panel + impact) * fade).astype(np.float32)


def synth_concrete_footstep(seed_idx: int) -> np.ndarray:
    """Heavy Soviet work-boot step on wet concrete aisle with tight bunker hall echo tail."""
    rng = np.random.default_rng(84300 + seed_idx)
    dur: float = 0.52
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    f_heel: float = 92.0 + seed_idx * 7.0
    # Heavy rubber/leather heel strike + crisp wet grit scuff + toe roll 42ms later
    heel: np.ndarray = np.sin(2.0 * np.pi * (f_heel * np.exp(-t / 0.025) + 42.0) * t) * np.exp(-t / 0.038) * 0.90
    grit: np.ndarray = signal.sosfilt(
        signal.butter(3, [900.0, 5600.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * np.exp(-t / 0.024) * 0.72
    t_toe: np.ndarray = np.maximum(0.0, t - 0.044)
    toe_on: np.ndarray = (t >= 0.044).astype(np.float64)
    toe: np.ndarray = toe_on * (
        np.sin(2.0 * np.pi * (125.0 * np.exp(-t_toe / 0.02) + 55.0) * t_toe) * np.exp(-t_toe / 0.030) * 0.52
        + signal.sosfilt(
            signal.butter(3, [1400.0, 6800.0], btype="bandpass", fs=SR, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * np.exp(-t_toe / 0.022) * 0.38
    )
    dry: np.ndarray = heel + grit + toe
    # Subtle early concrete hall slap reflections (55ms, 118ms, 185ms)
    echo: np.ndarray = np.zeros(n, dtype=np.float64)
    for d_ms, gain in ((58, 0.24), (122, 0.14), (190, 0.08)):
        shift: int = int(SR * d_ms / 1000.0)
        if shift < n:
            echo[shift:] += dry[: n - shift] * gain
    echo = signal.sosfilt(signal.butter(2, 2400.0, btype="lowpass", fs=SR, output="sos"), echo)
    fade = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.06))
    return ((dry + echo) * fade).astype(np.float32)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifest: list[dict] = []

    manifest.append(_master_loop(synth_k500_roar_50hz(), OUT_DIR / "k500_turbine_roar_50hz_loop.wav", lowpass_hz=900, highpass_hz=22, drive_db=1.5))
    manifest.append(_master_loop(synth_k500_bearing_whine(), OUT_DIR / "k500_bearing_whine_loop.wav", lowpass_hz=5200, highpass_hz=180, drive_db=-1.0))
    manifest.append(_master_loop(synth_steam_relief_hiss(), OUT_DIR / "steam_relief_hiss_loop.wav", lowpass_hz=10500, highpass_hz=520, drive_db=0.0))

    # Leverage meltdown-foley built-in arc_weld_zap for authentic 6kV HV switchgear electrical arcs!
    arc_res = foley.synth_industrial_layer("arc_weld_zap", "turbine_hall/hv_arc_crackle_v01.wav", variations=3)
    manifest.extend(arc_res["outputs"])

    for i in range(2):
        manifest.append(_master_oneshot(synth_hv_knife_clank(i), OUT_DIR / f"hv_knife_clank_v{i+1:02d}.wav", lowpass_hz=7600, highpass_hz=35, drive_db=1.0))

    manifest.append(_master_oneshot(synth_hv_door_clank(), OUT_DIR / "hv_door_clank_v01.wav", lowpass_hz=4800, highpass_hz=45, drive_db=0.5))

    for i in range(4):
        manifest.append(_master_oneshot(synth_concrete_footstep(i), OUT_DIR / f"footstep_concrete_v{i+1:02d}.wav", lowpass_hz=6800, highpass_hz=32, drive_db=1.0))

    print(json.dumps({"generated": len(manifest), "files": manifest}, indent=2))


if __name__ == "__main__":
    main()
