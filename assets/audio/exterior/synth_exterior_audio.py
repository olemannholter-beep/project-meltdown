"""
Deterministic 48kHz 16-bit mono seamless WAV loop synthesizer for Sector 84 Exterior (Milestone 3).
Generates:
  - exterior_siberian_wind_loop.wav
  - exterior_switchyard_330kv_hum_loop.wav
  - exterior_cooling_tower_roar_loop.wav
  - exterior_zil131_diesel_idle_loop.wav
"""

import math
import os
import wave
import numpy as np

SR = 48000
OUT_DIR = os.path.dirname(os.path.abspath(__file__))


def _write_wav_mono(path: str, samples: np.ndarray, peak: float = 0.82) -> None:
    max_val = float(np.max(np.abs(samples)))
    if max_val > 1e-6:
        samples = samples * (peak / max_val)
    pcm = np.clip(samples * 32767.0, -32768.0, 32767.0).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    print(f"[AUDIO-OK] {os.path.basename(path)} samples={len(pcm)} sec={len(pcm)/SR:.2f}")


def _seamless_noise_band(n_samples: int, f_low: float, f_high: float, seed: int) -> np.ndarray:
    """Synthesizes exactly periodic FFT-filtered noise so loop seam at t=0..T is sample-perfect."""
    rng = np.random.default_rng(seed)
    spec = np.zeros(n_samples // 2 + 1, dtype=np.complex128)
    freqs = np.fft.rfftfreq(n_samples, d=1.0 / SR)
    mask = (freqs >= f_low) & (freqs <= f_high)
    count = int(np.sum(mask))
    if count > 0:
        phases = rng.uniform(0.0, math.tau, size=count)
        mags = rng.uniform(0.4, 1.0, size=count)
        # Gentle 1/f rolloff
        f_sel = np.maximum(freqs[mask], 1.0)
        roll = 1.0 / np.sqrt(f_sel / max(f_low, 1.0))
        spec[mask] = mags * roll * (np.cos(phases) + 1j * np.sin(phases))
    sig = np.fft.irfft(spec, n=n_samples)
    return sig.astype(np.float64)


def make_siberian_wind() -> None:
    dur = 6.0
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float64) / SR
    gust = 0.68 + 0.32 * np.sin(math.tau * t / dur) * (0.7 + 0.3 * np.cos(math.tau * 2.0 * t / dur))
    rumble = _seamless_noise_band(n, 28.0, 140.0, 19841)
    air_rush = _seamless_noise_band(n, 160.0, 950.0, 19842) * gust
    wire_whistle = _seamless_noise_band(n, 480.0, 620.0, 19843) * (0.25 + 0.75 * np.maximum(0.0, np.sin(math.tau * t / dur)))
    sig = rumble * 1.15 + air_rush * 0.65 + wire_whistle * 0.16
    _write_wav_mono(os.path.join(OUT_DIR, "exterior_siberian_wind_loop.wav"), sig, peak=0.72)


def make_switchyard_330kv_hum() -> None:
    dur = 4.0
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float64) / SR
    hum = (
        0.52 * np.sin(math.tau * 50.0 * t)
        + 0.44 * np.sin(math.tau * 100.0 * t + 0.4)
        + 0.22 * np.sin(math.tau * 150.0 * t + 1.1)
        + 0.15 * np.sin(math.tau * 200.0 * t)
        + 0.08 * np.sin(math.tau * 300.0 * t)
    )
    corona = _seamless_noise_band(n, 2400.0, 7200.0, 33001)
    mod = 0.75 + 0.25 * np.sin(math.tau * 3.0 * t)
    crackles = _seamless_noise_band(n, 3800.0, 9500.0, 33002) * (np.sin(math.tau * 11.0 * t) > 0.94).astype(np.float64)
    sig = hum * 0.70 + corona * mod * 0.32 + crackles * 0.28
    _write_wav_mono(os.path.join(OUT_DIR, "exterior_switchyard_330kv_hum_loop.wav"), sig, peak=0.78)


def make_cooling_tower_roar() -> None:
    dur = 6.0
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float64) / SR
    draft_low = _seamless_noise_band(n, 32.0, 160.0, 90001)
    water_curtain = _seamless_noise_band(n, 180.0, 1450.0, 90002)
    mist_spray = _seamless_noise_band(n, 1500.0, 4200.0, 90003)
    swell = 0.85 + 0.15 * np.sin(math.tau * t / dur)
    sig = (draft_low * 1.10 + water_curtain * 0.82 + mist_spray * 0.24) * swell
    _write_wav_mono(os.path.join(OUT_DIR, "exterior_cooling_tower_roar_loop.wav"), sig, peak=0.80)


def make_zil131_diesel_idle() -> None:
    dur = 2.0
    n = int(SR * dur)
    t = np.arange(n, dtype=np.float64) / SR
    # ~720 RPM 6-cylinder diesel firing rate ~ 12 Hz pulse
    chug = 0.55 + 0.45 * np.power(np.maximum(0.0, np.sin(math.tau * 12.0 * t)), 1.6)
    exh_tone = (
        0.55 * np.sin(math.tau * 36.0 * t)
        + 0.48 * np.sin(math.tau * 48.0 * t + 0.5)
        + 0.34 * np.sin(math.tau * 72.0 * t)
        + 0.22 * np.sin(math.tau * 96.0 * t)
    )
    mech_clatter = _seamless_noise_band(n, 420.0, 2200.0, 13101) * (0.45 + 0.55 * (np.sin(math.tau * 24.0 * t) > 0.5))
    low_rumble = _seamless_noise_band(n, 25.0, 120.0, 13102)
    sig = exh_tone * chug * 0.85 + low_rumble * 0.65 + mech_clatter * 0.22
    _write_wav_mono(os.path.join(OUT_DIR, "exterior_zil131_diesel_idle_loop.wav"), sig, peak=0.76)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    make_siberian_wind()
    make_switchyard_330kv_hum()
    make_cooling_tower_roar()
    make_zil131_diesel_idle()
    print("[EXTERIOR_AUDIO_SYNTH_DONE]")


if __name__ == "__main__":
    main()
