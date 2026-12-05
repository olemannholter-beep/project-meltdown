"""Meltdown is Propaganda v2 — Sector 84 RBMK Refueling & RZM-488 Spatial Audio Forge.

Synthesizes and masters bone-dry 48 kHz 16-bit mono WAVs into res://assets/audio/reactor/
using tools/foley_forge_mcp/server.py (FFmpeg mastering + RIFF smpl loop chunks).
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

OUT_DIR: Path = REPO_ROOT / "assets" / "audio" / "reactor"
SR: int = foley.TARGET_SAMPLE_RATE  # 48000 Hz


def _master_wav(
    raw_samples: np.ndarray,
    dst: Path,
    is_loop: bool,
    lowpass_hz: int = 0,
    highpass_hz: int = 0,
    drive_db: float = 0.0,
) -> dict:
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
            is_loop=is_loop,
        )
    return {
        "path": str(dst.relative_to(REPO_ROOT)).replace("\\", "/"),
        "duration_sec": round(dur, 4),
        "rms": round(rms, 5),
        "frames": frames,
        "loop": is_loop,
    }


def synth_rzm_bridge_rumble_loop() -> np.ndarray:
    """Heavy steel-on-steel overhead gantry wheel rumble + 50Hz 3-phase crane motor bed."""
    rng = np.random.default_rng(84601)
    dur: float = 3.2
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    sub: np.ndarray = (
        0.55 * np.sin(2.0 * np.pi * 34.0 * t)
        + 0.42 * np.sin(2.0 * np.pi * 50.0 * t + 0.3)
        + 0.28 * np.sin(2.0 * np.pi * 68.0 * t + 0.9)
        + 0.18 * np.sin(2.0 * np.pi * 100.0 * t + 1.5)
        + 0.10 * np.sin(2.0 * np.pi * 150.0 * t)
    )
    white: np.ndarray = rng.normal(0.0, 1.0, n)
    rail_grind: np.ndarray = signal.sosfilt(
        signal.butter(4, [55.0, 420.0], btype="bandpass", fs=SR, output="sos"),
        white,
    ) * 2.4
    flange_chatter: np.ndarray = signal.sosfilt(
        signal.butter(3, [420.0, 920.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * 0.65
    wheel_mod: np.ndarray = 0.80 + 0.20 * np.sin(2.0 * np.pi * 2.25 * t) * np.cos(2.0 * np.pi * 4.5 * t)
    return ((sub * 0.52 + (rail_grind + flange_chatter) * wheel_mod * 0.68)).astype(np.float32)


def synth_rzm_contactor_clack(seed: int, f_shift: float) -> np.ndarray:
    """Heavy Soviet high-voltage electric contactor KLAB/KLATS slam + brief contact arc."""
    rng = np.random.default_rng(seed)
    dur: float = 0.26
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Magnetic coil pull-in + steel armature slam at t=0.004s
    t_slam: float = 0.004
    dt: np.ndarray = np.maximum(0.0, t - t_slam)
    gate: np.ndarray = (t >= t_slam).astype(np.float64)
    thud_f: np.ndarray = 52.0 + 78.0 * np.exp(-dt / 0.022)
    thud: np.ndarray = gate * np.sin(2.0 * np.pi * np.cumsum(thud_f) / SR) * np.exp(-dt / 0.045) * 0.85
    # Crisp metallic contactor anvil ring
    f1: float = 1380.0 + f_shift
    f2: float = 2480.0 + f_shift * 1.4
    f3: float = 3920.0 - f_shift * 0.8
    ring: np.ndarray = gate * (
        0.55 * np.sin(2.0 * np.pi * f1 * dt) * np.exp(-dt / 0.024)
        + 0.45 * np.sin(2.0 * np.pi * f2 * dt) * np.exp(-dt / 0.014)
        + 0.30 * np.sin(2.0 * np.pi * f3 * dt) * np.exp(-dt / 0.009)
    )
    snap: np.ndarray = gate * signal.sosfilt(
        signal.butter(3, [850.0, 6800.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * np.exp(-dt / 0.008) * 1.35
    # Secondary relay bounce 38ms later
    t_b: float = 0.042
    dtb: np.ndarray = np.maximum(0.0, t - t_b)
    gate_b: np.ndarray = (t >= t_b).astype(np.float64)
    bounce: np.ndarray = gate_b * np.sin(2.0 * np.pi * (f2 * 0.92) * dtb) * np.exp(-dtb / 0.010) * 0.32
    env_end: np.ndarray = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.02))
    return ((thud + ring + snap + bounce) * env_end).astype(np.float32)


def synth_rzm_snout_pneumatic_hiss() -> np.ndarray:
    """Pneumatic snout docking valve release hiss + lead seal collar seat thud."""
    rng = np.random.default_rng(84603)
    dur: float = 1.15
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Valve pop at start
    pop: np.ndarray = np.sin(2.0 * np.pi * (175.0 * np.exp(-t / 0.035) + 48.0) * t) * np.exp(-t / 0.055) * 0.72
    # High-pressure pneumatic air jet
    air: np.ndarray = signal.sosfilt(
        signal.butter(3, [1450.0, 7400.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    )
    air_env: np.ndarray = (1.0 - np.exp(-t / 0.015)) * np.exp(-t / 0.34)
    whistle: np.ndarray = signal.sosfilt(
        signal.butter(4, [3850.0, 4450.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * air_env * 0.55
    # Heavy rubber seal collar seating thud near t = 0.62s
    dt_seat: np.ndarray = np.maximum(0.0, t - 0.62)
    seat: np.ndarray = (t >= 0.62).astype(np.float64) * np.sin(2.0 * np.pi * 68.0 * dt_seat) * np.exp(-dt_seat / 0.065) * 0.62
    env_end: np.ndarray = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.05))
    return ((pop + air * air_env * 0.95 + whistle + seat) * env_end).astype(np.float32)


def synth_rzm_winch_groan_loop() -> np.ndarray:
    """Hoist winch drum gearbox whine + braided steel cable tension groan."""
    rng = np.random.default_rng(84604)
    dur: float = 2.8
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Gearbox reduction whine + mild tension wobble
    wobble: np.ndarray = 1.0 + 0.018 * np.sin(2.0 * np.pi * 1.4 * t)
    gear_phase: np.ndarray = 2.0 * np.pi * np.cumsum(148.0 * wobble) / SR
    gear: np.ndarray = (
        0.44 * np.sin(gear_phase)
        + 0.28 * np.sin(2.0 * gear_phase + 0.4)
        + 0.14 * np.sin(3.0 * gear_phase + 1.1)
    )
    # Stick-slip steel cable tension groan (narrowband resonances around 95Hz and 225Hz)
    slip_env: np.ndarray = 0.65 + 0.35 * np.sin(2.0 * np.pi * 3.6 * t) * np.cos(2.0 * np.pi * 6.4 * t)
    groan: np.ndarray = signal.sosfilt(
        signal.butter(4, [75.0, 260.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * slip_env * 2.2
    sub_strain: np.ndarray = 0.38 * np.sin(2.0 * np.pi * 46.0 * t) + 0.22 * np.sin(2.0 * np.pi * 92.0 * t)
    return (gear * 0.48 + groan * 0.72 + sub_strain * 0.45).astype(np.float32)


def synth_pool_thermal_immersion_hiss() -> np.ndarray:
    """Hot fuel assembly quenching into Spent Fuel Pool: splash + underwater boiling bubbles + steam hiss."""
    rng = np.random.default_rng(84605)
    dur: float = 2.20
    n: int = int(SR * dur)
    t: np.ndarray = np.arange(n, dtype=np.float64) / SR
    # Deep water displacement thump
    thump: np.ndarray = np.sin(2.0 * np.pi * (82.0 * np.exp(-t / 0.12) + 30.0) * t) * np.exp(-t / 0.22) * 0.78
    # Dense boiling bubble chorus (modulated low-mid bandpass)
    bubbles_raw: np.ndarray = signal.sosfilt(
        signal.butter(3, [260.0, 1150.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    )
    bubble_mod: np.ndarray = 0.60 + 0.40 * np.sin(2.0 * np.pi * 17.0 * t + 0.8 * np.sin(2.0 * np.pi * 5.2 * t))
    bubbles: np.ndarray = bubbles_raw * bubble_mod * (1.0 - np.exp(-t / 0.04)) * np.exp(-t / 0.95) * 1.15
    # Sustained thermal quench steam hiss
    steam: np.ndarray = signal.sosfilt(
        signal.butter(3, [1100.0, 5800.0], btype="bandpass", fs=SR, output="sos"),
        rng.normal(0.0, 1.0, n),
    ) * (1.0 - np.exp(-t / 0.03)) * np.exp(-t / 0.72) * 0.95
    env_end: np.ndarray = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.09))
    return ((thump + bubbles + steam) * env_end).astype(np.float32)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifest: list[dict] = [
        _master_wav(synth_rzm_bridge_rumble_loop(), OUT_DIR / "rzm_bridge_rumble_loop.wav", is_loop=True, lowpass_hz=950, highpass_hz=22, drive_db=1.5),
        _master_wav(synth_rzm_contactor_clack(84611, 0.0), OUT_DIR / "rzm_contactor_clack_v01.wav", is_loop=False, lowpass_hz=9000, highpass_hz=40, drive_db=2.0),
        _master_wav(synth_rzm_contactor_clack(84612, 190.0), OUT_DIR / "rzm_contactor_clack_v02.wav", is_loop=False, lowpass_hz=9000, highpass_hz=40, drive_db=2.0),
        _master_wav(synth_rzm_snout_pneumatic_hiss(), OUT_DIR / "rzm_snout_pneumatic_hiss.wav", is_loop=False, lowpass_hz=8600, highpass_hz=35, drive_db=1.0),
        _master_wav(synth_rzm_winch_groan_loop(), OUT_DIR / "rzm_winch_groan_loop.wav", is_loop=True, lowpass_hz=2400, highpass_hz=28, drive_db=1.0),
        _master_wav(synth_pool_thermal_immersion_hiss(), OUT_DIR / "pool_thermal_immersion_hiss.wav", is_loop=False, lowpass_hz=6800, highpass_hz=28, drive_db=1.2),
    ]
    geiger_res = foley.synth_industrial_layer("geiger_gm_bakelite", "reactor/geiger_click_v01.wav", variations=3)
    for item in geiger_res.get("outputs", []):
        p = Path(item["path"])
        manifest.append({
            "path": str(p.relative_to(REPO_ROOT)).replace("\\", "/"),
            "duration_sec": item["duration_sec"],
            "rms": item["rms"],
            "frames": item["frames"],
            "loop": item["loop"],
        })
    print(json.dumps({"generated": len(manifest), "files": manifest}, indent=2))


if __name__ == "__main__":
    main()
