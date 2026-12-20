from __future__ import annotations

import argparse
import json
import math
import os
import shutil
import struct
import subprocess
import tempfile
import wave
import zlib
from pathlib import Path
from typing import Any

import numpy as np
import requests
try:
    from fastmcp import FastMCP
except ImportError:
    class FastMCP:  # type: ignore[no-redef]
        def __init__(self, _name: str) -> None:
            pass

        def tool(self) -> Any:
            def _dec(fn: Any) -> Any:
                return fn
            return _dec

        def run(self) -> None:
            raise RuntimeError("fastmcp is required to run the MCP server")
from scipy import signal

REPO_ROOT: Path = Path(__file__).resolve().parents[2]
SFX_ROOT: Path = REPO_ROOT / "assets" / "audio"
FREESOUND_BASE_URL: str = "https://freesound.org/apiv2"
TARGET_SAMPLE_RATE: int = 48000

mcp: FastMCP = FastMCP("meltdown-foley-forge")


def _get_api_key() -> str:
    token: str = os.environ.get("FREESOUND_API_KEY", "").strip()
    if not token:
        raise RuntimeError(
            "FREESOUND_API_KEY environment variable is missing. "
            "Configure it in mcp_config.json env or your shell environment."
        )
    return token


def _resolve_ffmpeg() -> str:
    found: str | None = shutil.which("ffmpeg")
    if found:
        return found
    fallback: Path = Path(r"C:\ProgramData\chocolatey\bin\ffmpeg.exe")
    if fallback.exists():
        return str(fallback)
    raise FileNotFoundError("ffmpeg.exe not found on PATH or C:\\ProgramData\\chocolatey\\bin\\ffmpeg.exe")


def _sanitize_rel_path(out_rel_path: str) -> Path:
    rel: Path = Path(out_rel_path.replace("\\", "/").lstrip("/"))
    if rel.is_absolute() or ".." in rel.parts or (rel.drive != ""):
        raise ValueError(f"Invalid output relative path: {out_rel_path}")
    if rel.suffix.lower() != ".wav":
        rel = rel.with_suffix(".wav")
    resolved_root: Path = SFX_ROOT.resolve()
    target: Path = (resolved_root / rel).resolve()
    if not target.is_relative_to(resolved_root):
        raise ValueError(f"Path escapes audio root: {out_rel_path}")
    return target


def _probe_wav(path: Path) -> tuple[float, float, int]:
    with wave.open(str(path), "rb") as wf:
        frames: int = wf.getnframes()
        rate: int = wf.getframerate()
        raw: bytes = wf.readframes(frames)
    if frames == 0 or rate == 0:
        return 0.0, 0.0, 0
    samples: np.ndarray = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768.0
    rms: float = float(np.sqrt(np.mean(samples * samples)))
    dur: float = float(frames) / float(rate)
    return dur, rms, frames


def _run_ffmpeg(args: list[str]) -> None:
    ffmpeg_bin: str = _resolve_ffmpeg()
    cmd: list[str] = [ffmpeg_bin, "-y", "-hide_banner", "-loglevel", "error", *args]
    proc: subprocess.CompletedProcess[str] = subprocess.run(
        cmd, capture_output=True, text=True, check=False
    )
    if proc.returncode != 0:
        raise RuntimeError(f"FFmpeg failed ({proc.returncode}): {proc.stderr.strip()}")


def _inject_wav_smpl_loop(wav_path: Path) -> None:
    """Append a standard RIFF 'smpl' forward-loop chunk covering 0 .. frames-1."""
    with wave.open(str(wav_path), "rb") as wf:
        n_channels: int = wf.getnchannels()
        sampwidth: int = wf.getsampwidth()
        framerate: int = wf.getframerate()
        n_frames: int = wf.getnframes()
        pcm_data: bytes = wf.readframes(n_frames)
    if n_frames < 2:
        return

    sample_period_ns: int = int(round(1_000_000_000.0 / float(framerate)))
    smpl_payload: bytes = struct.pack(
        "<9I6I",
        0,                  # dwManufacturer
        0,                  # dwProduct
        sample_period_ns,   # dwSamplePeriod (ns)
        60,                 # dwMIDIUnityNote
        0,                  # dwMIDIPitchFraction
        0,                  # dwSMPTEFormat
        0,                  # dwSMPTEOffset
        1,                  # cSampleLoops
        0,                  # cbSamplerData
        0,                  # dwIdentifier
        0,                  # dwType (0 = forward loop)
        0,                  # dwStart (frame)
        n_frames - 1,       # dwEnd (frame)
        0,                  # dwFraction
        0,                  # dwPlayCount (0 = infinite)
    )
    smpl_chunk: bytes = b"smpl" + struct.pack("<I", len(smpl_payload)) + smpl_payload

    fmt_payload: bytes = struct.pack(
        "<HHIIHH",
        1,
        n_channels,
        framerate,
        framerate * n_channels * sampwidth,
        n_channels * sampwidth,
        sampwidth * 8,
    )
    fmt_chunk: bytes = b"fmt " + struct.pack("<I", len(fmt_payload)) + fmt_payload
    data_pad: bytes = b"\x00" if (len(pcm_data) % 2 == 1) else b""
    data_chunk: bytes = b"data" + struct.pack("<I", len(pcm_data)) + pcm_data + data_pad

    riff_body: bytes = b"WAVE" + fmt_chunk + data_chunk + smpl_chunk
    riff_bytes: bytes = b"RIFF" + struct.pack("<I", len(riff_body)) + riff_body
    wav_path.write_bytes(riff_bytes)


def _variation_paths(base_path: Path, variations: int) -> list[Path]:
    if variations <= 1:
        return [base_path]
    stem: str = base_path.stem
    zero_pad: bool = False
    if stem.endswith("_v01"):
        stem = stem[:-4]
        zero_pad = True
    elif stem.endswith("_v1"):
        stem = stem[:-3]
    elif stem.endswith("_v"):
        stem = stem[:-2]
    if zero_pad:
        return [base_path.with_name(f"{stem}_v{i + 1:02d}{base_path.suffix}") for i in range(variations)]
    return [base_path.with_name(f"{stem}_v{i + 1}{base_path.suffix}") for i in range(variations)]


def _render_ffmpeg_master(
    src_path: Path,
    dst_path: Path,
    pitch_semitones: float,
    trim_silence: bool,
    lowpass_hz: int,
    highpass_hz: int,
    drive_gain_db: float,
    max_len_sec: float,
    start_trim_sec: float,
    is_loop: bool,
    eq_tilt_hz: int = 0,
    eq_tilt_db: float = 0.0,
    silence_threshold_db: float = -42.0,
    comp_attack_ms: float = 5.0,
    mid_boost_hz: int = 0,
    mid_boost_db: float = 0.0,
    pre_delay_ms: float = 0.0,
) -> tuple[float, float, int]:
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    filters: list[str] = []
    if trim_silence:
        filters.append(f"silenceremove=start_periods=1:start_threshold={silence_threshold_db:.1f}dB")
    if start_trim_sec > 0.0005:
        filters.append(f"atrim=start={start_trim_sec:.4f},asetpts=PTS-STARTPTS")

    pitch_ratio: float = math.pow(2.0, pitch_semitones / 12.0)
    filters.append(f"aresample={TARGET_SAMPLE_RATE}")
    if abs(pitch_ratio - 1.0) > 1e-4:
        new_rate: int = max(8000, min(192000, int(round(TARGET_SAMPLE_RATE * pitch_ratio))))
        filters.append(f"asetrate={new_rate},aresample={TARGET_SAMPLE_RATE}")

    if highpass_hz > 0:
        filters.append(f"highpass=f={highpass_hz}")
    if lowpass_hz > 0:
        filters.append(f"lowpass=f={lowpass_hz}")
    if mid_boost_hz > 0 and abs(mid_boost_db) > 0.05:
        filters.append(f"equalizer=f={mid_boost_hz}:width_type=q:width=0.9:g={mid_boost_db:.2f}")
    if eq_tilt_hz > 0 and abs(eq_tilt_db) > 0.05:
        filters.append(f"equalizer=f={eq_tilt_hz}:width_type=q:width=1.2:g={eq_tilt_db:.2f}")
    if abs(drive_gain_db) > 0.05:
        filters.append(f"volume={drive_gain_db:.2f}dB")

    filters.append(f"acompressor=threshold=-14dB:ratio=3:attack={comp_attack_ms:.1f}:release=60")
    filters.append("alimiter=limit=0.707:level_in=1:level_out=1")

    if max_len_sec > 0.0:
        target_trim: float = max_len_sec + (0.35 if is_loop else 0.0)
        filters.append(f"atrim=0:{target_trim:.4f}")

    with tempfile.TemporaryDirectory() as tmp_dir:
        stage1: Path = Path(tmp_dir) / "stage1.wav"
        _run_ffmpeg([
            "-i", str(src_path),
            "-af", ",".join(filters),
            "-ar", str(TARGET_SAMPLE_RATE),
            "-ac", "1",
            "-c:a", "pcm_s16le",
            str(stage1),
        ])
        dur, rms, frames = _probe_wav(stage1)

        # Fallback if aggressive silence trim removed a short percussive click
        if (dur < 0.03 or rms < 0.001) and trim_silence:
            no_trim_filters: list[str] = [f for f in filters if not f.startswith("silenceremove=")]
            _run_ffmpeg([
                "-i", str(src_path),
                "-af", ",".join(no_trim_filters),
                "-ar", str(TARGET_SAMPLE_RATE),
                "-ac", "1",
                "-c:a", "pcm_s16le",
                str(stage1),
            ])
            dur, rms, frames = _probe_wav(stage1)

        if is_loop and dur >= 1.2:
            cf_dur: float = min(0.35, dur * 0.25)
            body_dur: float = max(0.5, dur - cf_dur)
            # Seamless loop crossfade: wrap trailing cf_dur tail across the start of body
            fc: str = (
                f"[0:a]atrim=0:{body_dur:.4f},asetpts=PTS-STARTPTS[head];"
                f"[0:a]atrim={body_dur:.4f}:{dur:.4f},asetpts=PTS-STARTPTS[tail];"
                f"[tail][head]acrossfade=d={cf_dur:.4f}:c1=tri:c2=tri,"
                f"alimiter=limit=0.707[out]"
            )
            _run_ffmpeg([
                "-i", str(stage1),
                "-filter_complex", fc,
                "-map", "[out]",
                "-ar", str(TARGET_SAMPLE_RATE),
                "-ac", "1",
                "-c:a", "pcm_s16le",
                str(dst_path),
            ])
            _inject_wav_smpl_loop(dst_path)
        elif is_loop:
            shutil.copyfile(stage1, dst_path)
            _inject_wav_smpl_loop(dst_path)
        else:
            fade_out_d: float = min(0.025, max(0.004, dur * 0.20))
            fade_in_d: float = 0.0004 if silence_threshold_db >= -36.0 else min(0.003, max(0.001, dur * 0.08))
            fade_st: float = max(0.0, dur - fade_out_d)
            post_filters: list[str] = [
                f"afade=t=in:st=0:d={fade_in_d:.4f}",
                f"afade=t=out:st={fade_st:.4f}:d={fade_out_d:.4f}",
            ]
            if pre_delay_ms > 0.5:
                delay_int: int = int(round(pre_delay_ms))
                post_filters.insert(0, f"adelay={delay_int}:all=1")
            _run_ffmpeg([
                "-i", str(stage1),
                "-af", ",".join(post_filters),
                "-ar", str(TARGET_SAMPLE_RATE),
                "-ac", "1",
                "-c:a", "pcm_s16le",
                str(dst_path),
            ])

    return _probe_wav(dst_path)


def _write_numpy_wav(samples: np.ndarray, out_wav: Path) -> None:
    peak: float = float(np.max(np.abs(samples))) if samples.size > 0 else 1.0
    norm: np.ndarray = samples / max(peak, 1e-6) * 0.88
    pcm: np.ndarray = np.clip(np.round(norm * 32767.0), -32767, 32767).astype(np.int16)
    with wave.open(str(out_wav), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(TARGET_SAMPLE_RATE)
        wf.writeframes(pcm.tobytes())


def _synth_preset_array(preset: str, var_index: int, is_loop: bool) -> np.ndarray:
    preset_crc: int = zlib.crc32(preset.encode("utf-8")) % 997
    rng: np.random.Generator = np.random.default_rng(seed=9100 + var_index * 137 + preset_crc)
    sr: int = TARGET_SAMPLE_RATE

    if preset == "geiger_avalanche_click":
        dur: float = 0.032
        n: int = int(sr * dur)
        t: np.ndarray = np.arange(n, dtype=np.float64) / sr
        # 0.8ms high-voltage avalanche spike + damped ceramic piezo ring
        avalanche: np.ndarray = np.exp(-t / 0.00055) * rng.normal(0.0, 1.0, n)
        f_res: float = 4900.0 + (var_index - 2) * 380.0
        ring: np.ndarray = (
            np.sin(2.0 * np.pi * f_res * t) * 0.65
            + np.sin(2.0 * np.pi * (f_res * 1.62) * t) * 0.35
        ) * np.exp(-t / 0.0038)
        raw: np.ndarray = avalanche * 0.9 + ring * 0.55
        sos = signal.butter(4, [2400.0, 11500.0], btype="bandpass", fs=sr, output="sos")
        return signal.sosfilt(sos, raw).astype(np.float32)

    if preset == "50hz_transformer_hum":
        dur = 2.0 if is_loop else 0.90
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        freq_var: float = 50.0 + (0.0 if is_loop else (var_index - 1) * 0.6)
        hum: np.ndarray = (
            np.sin(2.0 * np.pi * freq_var * t) * 0.55
            + np.sin(2.0 * np.pi * freq_var * 2.0 * t) * 0.24
            + np.sin(2.0 * np.pi * freq_var * 3.0 * t) * 0.34
            + np.sin(2.0 * np.pi * freq_var * 5.0 * t) * 0.14
            + np.sin(2.0 * np.pi * freq_var * 7.0 * t) * 0.08
        )
        lam_buzz: np.ndarray = signal.sosfilt(
            signal.butter(3, [140.0, 1400.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 0.25, n),
        ) * (0.45 + 0.55 * np.abs(np.sin(2.0 * np.pi * freq_var * t)))
        if is_loop:
            return (hum + lam_buzz * 0.45).astype(np.float32)
        inrush: np.ndarray = (1.0 + 1.15 * np.exp(-t / 0.065)) * (1.0 - np.exp(-t / 0.006))
        fade: np.ndarray = np.minimum(1.0, (dur - t) / 0.08)
        thump: np.ndarray = np.sin(2.0 * np.pi * (88.0 - 40.0 * np.minimum(t / 0.08, 1.0)) * t) * np.exp(-t / 0.045)
        return ((hum + lam_buzz * 0.5) * inrush * fade + thump * 0.75).astype(np.float32)

    if preset == "arc_weld_zap":
        dur = 0.42
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        crackles: np.ndarray = np.zeros(n, dtype=np.float64)
        burst_times: np.ndarray = rng.uniform(0.002, 0.24, size=24)
        for bt in burst_times:
            idx: int = int(bt * sr)
            length: int = min(n - idx, int(0.012 * sr))
            if length > 4:
                lt: np.ndarray = np.arange(length, dtype=np.float64) / sr
                crackles[idx:idx + length] += rng.normal(0.0, 1.0, length) * np.exp(-lt / 0.0028)
        mains_arc: np.ndarray = np.sign(np.sin(2.0 * np.pi * (100.0 + var_index * 7.0) * t)) * rng.uniform(0.2, 1.0, n)
        raw = crackles * 1.4 + mains_arc * 0.35 * np.exp(-t / 0.14)
        sos = signal.butter(4, [700.0, 9500.0], btype="bandpass", fs=sr, output="sos")
        env: np.ndarray = np.exp(-t / 0.16) * (1.0 - np.exp(-t / 0.002))
        return (signal.sosfilt(sos, raw) * env).astype(np.float32)

    if preset == "crt_flyback_whine":
        dur = 2.0 if is_loop else 0.75
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        flyback_hz: float = 13800.0 if is_loop else (13400.0 + var_index * 220.0)
        whine: np.ndarray = np.sin(2.0 * np.pi * flyback_hz * t) * 0.18
        deflection: np.ndarray = np.sin(2.0 * np.pi * 50.0 * t) * 0.42 + np.sin(2.0 * np.pi * 150.0 * t) * 0.18
        noise: np.ndarray = rng.normal(0.0, 0.05, n)
        if is_loop:
            return (whine + deflection + noise).astype(np.float32)
        env = np.exp(-t / 0.25) * (1.0 - np.exp(-t / 0.01))
        return ((whine + deflection + noise) * env).astype(np.float32)

    if preset == "sub_chest_thud_80hz":
        dur = 0.45
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        f0: float = 84.0 + (var_index - 1) * 4.0
        f1: float = 34.0
        inst_f: np.ndarray = f1 + (f0 - f1) * np.exp(-t / 0.045)
        phase: np.ndarray = 2.0 * np.pi * np.cumsum(inst_f) / sr
        sub: np.ndarray = np.sin(phase) * np.exp(-t / 0.11)
        impact_noise: np.ndarray = signal.sosfilt(
            signal.butter(3, [120.0, 1200.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * np.exp(-t / 0.018)
        return (sub * 0.85 + impact_noise * 0.55).astype(np.float32)

    if preset == "sub_punch":
        dur = 0.22
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        detune: float = (var_index - 1) * 3.0
        f0 = 115.0 + detune
        f1 = 55.0 + detune * 0.5
        inst_f = f1 + (f0 - f1) * np.exp(-t / 0.032)
        phase = 2.0 * np.pi * np.cumsum(inst_f) / sr
        tri_wave: np.ndarray = signal.sawtooth(phase, width=0.5)
        sine_wave: np.ndarray = np.sin(phase)
        grit_2nd: np.ndarray = np.sin(2.0 * np.pi * (130.0 + detune) * t) * np.exp(-t / 0.065) * 0.28
        env_sub: np.ndarray = np.exp(-t / 0.14) * np.minimum(1.0, t / 0.0004)
        env_tail: np.ndarray = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.02))
        body_mix: np.ndarray = (sine_wave * 0.72 + tri_wave * 0.28) * env_sub + grit_2nd
        return (body_mix * env_tail).astype(np.float32)

    if preset == "sub_punch_20mm":
        dur = 0.28
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        detune = (var_index - 1) * 3.0
        f0 = 145.0 + detune
        f1 = 50.0 + detune * 0.5
        inst_f = f1 + (f0 - f1) * np.exp(-t / 0.042)
        phase = 2.0 * np.pi * np.cumsum(inst_f) / sr
        tri_wave = signal.sawtooth(phase, width=0.5)
        sine_wave = np.sin(phase)
        chest_140: np.ndarray = np.sin(2.0 * np.pi * (140.0 + detune) * t) * np.exp(-t / 0.055) * 0.42
        grit_2nd = np.sin(2.0 * np.pi * (130.0 + detune) * t) * np.exp(-t / 0.085) * 0.26
        env_sub = np.exp(-t / 0.17) * np.minimum(1.0, t / 0.0004)
        env_tail = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.025))
        body_mix = (sine_wave * 0.68 + tri_wave * 0.32) * env_sub + chest_140 + grit_2nd
        return (body_mix * env_tail).astype(np.float32)

    if preset == "multimeter_beep_clean":
        dur = 0.16
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        f: float = 2420.0 + (var_index - 1) * 40.0
        tone: np.ndarray = np.sin(2.0 * np.pi * f * t) * 0.72 + np.sin(2.0 * np.pi * (f * 2.0) * t) * 0.12
        env = (1.0 - np.exp(-t / 0.004)) * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.016))
        return (tone * env).astype(np.float32)

    if preset == "multimeter_buzz_short":
        dur = 0.34
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        f = 185.0 + (var_index - 1) * 8.0
        saw: np.ndarray = signal.sawtooth(2.0 * np.pi * f * t) * 0.55 + np.sin(2.0 * np.pi * (f * 2.0) * t) * 0.25
        chop: np.ndarray = 0.55 + 0.45 * np.sign(np.sin(2.0 * np.pi * 16.0 * t))
        env = (1.0 - np.exp(-t / 0.005)) * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.02))
        return (saw * chop * env).astype(np.float32)

    if preset == "warm_50hz_core_hum":
        # 4.0s buffer -> FFmpeg trims steady-state middle 2.0s (exact 100 cycles of 50Hz, zero loop seam click)
        dur = 4.0
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        hum_clean: np.ndarray = (
            np.sin(2.0 * np.pi * 50.0 * t) * 0.72
            + np.sin(2.0 * np.pi * 100.0 * t) * 0.26
            + np.sin(2.0 * np.pi * 150.0 * t) * 0.05
        )
        sos_lp = signal.butter(4, 240.0, btype="lowpass", fs=sr, output="sos")
        return signal.sosfilt(sos_lp, hum_clean).astype(np.float32)

    if preset == "live_shock_zap":
        dur = 0.15
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        crackles_z: np.ndarray = np.zeros(n, dtype=np.float64)
        burst_t: np.ndarray = rng.uniform(0.001, 0.095, size=14)
        for bt in burst_t:
            idx_z: int = int(bt * sr)
            len_z: int = min(n - idx_z, int(0.006 * sr))
            if len_z > 3:
                lt_z: np.ndarray = np.arange(len_z, dtype=np.float64) / sr
                crackles_z[idx_z:idx_z + len_z] += rng.normal(0.0, 1.0, len_z) * np.exp(-lt_z / 0.0016)
        arc_buzz: np.ndarray = np.sin(2.0 * np.pi * (100.0 + var_index * 11.0) * t) * rng.uniform(0.35, 1.0, n)
        raw_z: np.ndarray = crackles_z * 1.35 + arc_buzz * 0.45 * np.exp(-t / 0.045)
        sos_z = signal.butter(4, [800.0, 9000.0], btype="bandpass", fs=sr, output="sos")
        env_z: np.ndarray = (1.0 - np.exp(-t / 0.0008)) * np.exp(-t / 0.052) * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.015))
        return (signal.sosfilt(sos_z, raw_z) * env_z).astype(np.float32)

    if preset == "gimbal_servo_motor":
        dur = 2.0
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        motor_tones: np.ndarray = (
            np.sin(2.0 * np.pi * 190.0 * t) * 0.44
            + np.sin(2.0 * np.pi * 380.0 * t) * 0.24
            + np.sin(2.0 * np.pi * 570.0 * t) * 0.12
            + np.sin(2.0 * np.pi * 760.0 * t) * 0.07
        )
        gear_ripple: np.ndarray = 0.88 + 0.12 * np.sin(2.0 * np.pi * 14.0 * t)
        brush_noise: np.ndarray = signal.sosfilt(
            signal.butter(3, [480.0, 2000.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 0.22, n),
        )
        sos_srv = signal.butter(4, 2200.0, btype="lowpass", fs=sr, output="sos")
        return signal.sosfilt(sos_srv, motor_tones * gear_ripple + brush_noise).astype(np.float32)

    if preset == "geiger_gm_bakelite":
        dur = 0.022
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        t0: float = 0.0008 + rng.uniform(0.0, 0.0004)
        dt_imp: np.ndarray = np.maximum(0.0, t - t0)
        tau_fall: float = 0.0005 + (float(var_index) / 9.0) * 0.0013
        rise_gate: np.ndarray = np.where(t >= t0, 1.0 - np.exp(-dt_imp / 0.00006), 0.0)
        avalanche_imp: np.ndarray = rise_gate * np.exp(-dt_imp / tau_fall) * (0.75 + 0.35 * rng.normal(0.0, 1.0, n))
        # Modeled 4cm Bakelite speaker enclosure resonance (3 damped resonators across 1.4 - 4.2 kHz)
        f_b1: float = 1480.0 + float(var_index % 5) * 190.0 + rng.uniform(-60.0, 60.0)
        f_b2: float = 2450.0 + float((var_index * 3) % 7) * 150.0 + rng.uniform(-80.0, 80.0)
        f_b3: float = 3650.0 + float((var_index * 2) % 5) * 130.0 + rng.uniform(-70.0, 70.0)
        res_out: np.ndarray = (
            signal.sosfilt(signal.butter(2, [f_b1 * 0.78, f_b1 * 1.25], btype="bandpass", fs=sr, output="sos"), avalanche_imp) * 0.60
            + signal.sosfilt(signal.butter(2, [f_b2 * 0.80, f_b2 * 1.22], btype="bandpass", fs=sr, output="sos"), avalanche_imp) * 0.55
            + signal.sosfilt(signal.butter(2, [f_b3 * 0.82, f_b3 * 1.20], btype="bandpass", fs=sr, output="sos"), avalanche_imp) * 0.35
        )
        # Mild diode saturation + dry damped click envelope (4-9ms decay, zero tonal sine)
        sat_sig: np.ndarray = np.tanh(res_out * 2.4) * 0.85 + 0.15 * np.maximum(res_out, 0.0)
        damp_env: np.ndarray = np.where(t >= t0, np.exp(-dt_imp / (0.0022 + (var_index % 4) * 0.0005)), 0.0)
        sos_hp = signal.butter(2, 650.0, btype="highpass", fs=sr, output="sos")
        sos_lp = signal.butter(3, 7800.0, btype="lowpass", fs=sr, output="sos")
        shaped: np.ndarray = signal.sosfilt(sos_lp, signal.sosfilt(sos_hp, sat_sig * damp_env))
        return (shaped * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.0025))).astype(np.float32)

    if preset == "geiger_gm_burst":
        dur = 0.048
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        pulse_count: int = 2 if (var_index % 2 == 0) else 3
        imp_train: np.ndarray = np.zeros(n, dtype=np.float64)
        cur_t: float = 0.0008
        for p_i in range(pulse_count):
            amp_p: float = 1.0 if p_i == 0 else rng.uniform(0.55, 0.85)
            dt_p: np.ndarray = np.maximum(0.0, t - cur_t)
            tau_p: float = rng.uniform(0.0006, 0.0014)
            gate_p: np.ndarray = np.where(t >= cur_t, 1.0 - np.exp(-dt_p / 0.00006), 0.0)
            imp_train += gate_p * np.exp(-dt_p / tau_p) * amp_p * (0.80 + 0.30 * rng.normal(0.0, 1.0, n))
            cur_t += rng.uniform(0.005, 0.015)
        f_b1 = 1550.0 + var_index * 160.0
        f_b2 = 2620.0 + var_index * 180.0
        f_b3 = 3850.0 + var_index * 110.0
        res_b: np.ndarray = (
            signal.sosfilt(signal.butter(2, [f_b1 * 0.78, f_b1 * 1.25], btype="bandpass", fs=sr, output="sos"), imp_train) * 0.58
            + signal.sosfilt(signal.butter(2, [f_b2 * 0.80, f_b2 * 1.22], btype="bandpass", fs=sr, output="sos"), imp_train) * 0.54
            + signal.sosfilt(signal.butter(2, [f_b3 * 0.82, f_b3 * 1.20], btype="bandpass", fs=sr, output="sos"), imp_train) * 0.36
        )
        sat_b: np.ndarray = np.tanh(res_b * 2.3)
        sos_hp_b = signal.butter(2, 650.0, btype="highpass", fs=sr, output="sos")
        sos_lp_b = signal.butter(3, 7800.0, btype="lowpass", fs=sr, output="sos")
        shaped_b: np.ndarray = signal.sosfilt(sos_lp_b, signal.sosfilt(sos_hp_b, sat_b))
        return (shaped_b * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.003))).astype(np.float32)

    if preset == "ricochet_chitin_armor":
        # Heavy metallic chitin armor ping + high-speed bullet glance sweep + brittle carapace grit
        dur = 0.24
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        f_ping: float = 2850.0 + (var_index - 1) * 240.0 + rng.uniform(-70.0, 70.0)
        f_sweep: float = (5200.0 + var_index * 300.0) * np.exp(-t / 0.055) + 1450.0
        ping: np.ndarray = (
            np.sin(2.0 * np.pi * f_ping * t) * 0.65
            + np.sin(2.0 * np.pi * (f_ping * 1.47) * t) * 0.42
            + np.sin(2.0 * np.pi * np.cumsum(f_sweep) / sr) * 0.45
        ) * np.exp(-t / 0.042)
        clack: np.ndarray = signal.sosfilt(
            signal.butter(3, [900.0, 5600.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * np.exp(-t / 0.015) * 0.72
        env_r: np.ndarray = np.minimum(1.0, t / 0.0008) * np.minimum(1.0, (dur - t) / 0.02)
        return ((ping + clack) * env_r).astype(np.float32)

    if preset == "mantis_scythe_whoosh":
        # Razor air slice + heavy chitin clack snap
        dur = 0.32
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        center_t: float = 0.085 + (var_index - 1) * 0.012
        whoosh_env: np.ndarray = np.exp(-((t - center_t) / 0.055) ** 2)
        sweep_noise: np.ndarray = signal.sosfilt(
            signal.butter(3, [750.0, 4800.0 + var_index * 350.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * whoosh_env * 0.85
        f_blade: float = 1100.0 + 2100.0 * np.exp(-((t - center_t) / 0.045) ** 2)
        blade_whistle: np.ndarray = np.sin(2.0 * np.pi * np.cumsum(f_blade) / sr) * whoosh_env * 0.28
        snap_t: float = center_t + 0.06
        dt_snap: np.ndarray = np.maximum(0.0, t - snap_t)
        clack_s: np.ndarray = np.where(t >= snap_t, np.exp(-dt_snap / 0.018), 0.0) * signal.sosfilt(
            signal.butter(2, [600.0, 3200.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * 0.75
        return (sweep_noise + blade_whistle + clack_s).astype(np.float32)

    if preset == "isotope_rupture_hiss":
        # Pressurized cyst pop + radioactive steam/gas release hiss + crackling sub-thump
        dur = 0.72
        n = int(sr * dur)
        t = np.arange(n, dtype=np.float64) / sr
        pop: np.ndarray = np.sin(2.0 * np.pi * (120.0 * np.exp(-t / 0.04) + 38.0) * t) * np.exp(-t / 0.075) * 0.82
        steam: np.ndarray = signal.sosfilt(
            signal.butter(3, [1100.0, 7200.0], btype="bandpass", fs=sr, output="sos"),
            rng.normal(0.0, 1.0, n),
        ) * np.exp(-t / 0.24) * (1.0 - np.exp(-t / 0.012)) * 0.78
        crackle: np.ndarray = (np.abs(rng.normal(0.0, 1.0, n)) > 2.2).astype(np.float64) * rng.normal(0.0, 0.7, n) * np.exp(-t / 0.30)
        fade_i: np.ndarray = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.05))
        return ((pop + steam + crackle * 0.55) * fade_i).astype(np.float32)

    raise ValueError(
        f"Unknown preset '{preset}'. Valid presets: geiger_avalanche_click, "
        "50hz_transformer_hum, warm_50hz_core_hum, arc_weld_zap, live_shock_zap, "
        "crt_flyback_whine, gimbal_servo_motor, sub_chest_thud_80hz, sub_punch, "
        "sub_punch_20mm, multimeter_beep_clean, multimeter_buzz_short, "
        "geiger_gm_bakelite, geiger_gm_burst, ricochet_chitin_armor, "
        "mantis_scythe_whoosh, isotope_rupture_hiss"
    )


@mcp.tool()
def search_freesound_cc0(query: str, max_duration: float = 10.0) -> list[dict[str, Any]]:
    """Query Freesound APIv2 filtered strictly to CC0 license & max_duration seconds."""
    token: str = _get_api_key()
    resp: requests.Response = requests.get(
        f"{FREESOUND_BASE_URL}/search/text/",
        params={
            "query": query,
            "filter": f'license:"Creative Commons 0" duration:[0.05 TO {max_duration:.2f}]',
            "fields": "id,name,duration,previews,license,username",
            "page_size": 15,
        },
        headers={"Authorization": f"Token {token}"},
        timeout=20,
    )
    resp.raise_for_status()
    payload: dict[str, Any] = resp.json()
    out: list[dict[str, Any]] = []
    for item in payload.get("results", []):
        previews: dict[str, Any] = item.get("previews") or {}
        out.append({
            "id": int(item["id"]),
            "name": str(item.get("name", "")),
            "duration": float(item.get("duration", 0.0)),
            "license": str(item.get("license", "")),
            "username": str(item.get("username", "")),
            "preview_hq_ogg": str(previews.get("preview-hq-ogg", "")),
        })
    return out


@mcp.tool()
def fetch_and_master_sfx(
    sound_id: int,
    out_rel_path: str,
    pitch_semitones: float = 0.0,
    trim_silence: bool = True,
    lowpass_hz: int = 0,
    highpass_hz: int = 0,
    drive_gain_db: float = 0.0,
    max_len_sec: float = 0.0,
    variations: int = 1,
    silence_threshold_db: float = -42.0,
    comp_attack_ms: float = 5.0,
    mid_boost_hz: int = 0,
    mid_boost_db: float = 0.0,
    pre_delay_ms: float = 0.0,
) -> dict[str, Any]:
    """Download CC0 Freesound preview and master to bone-dry 48kHz 16-bit mono WAV(s)."""
    token: str = _get_api_key()
    meta_resp: requests.Response = requests.get(
        f"{FREESOUND_BASE_URL}/sounds/{int(sound_id)}/",
        params={"fields": "id,name,duration,previews,license,username"},
        headers={"Authorization": f"Token {token}"},
        timeout=20,
    )
    meta_resp.raise_for_status()
    meta: dict[str, Any] = meta_resp.json()
    lic: str = str(meta.get("license", ""))
    if "zero" not in lic.lower() and "cc0" not in lic.lower() and "publicdomain" not in lic.lower():
        raise ValueError(f"Sound {sound_id} license is '{lic}', not Creative Commons 0")

    previews: dict[str, Any] = meta.get("previews") or {}
    dl_url: str = str(previews.get("preview-hq-ogg") or previews.get("preview-lq-ogg") or "")
    if not dl_url:
        raise RuntimeError(f"Sound {sound_id} has no preview-hq-ogg URL")

    base_out: Path = _sanitize_rel_path(out_rel_path)
    targets: list[Path] = _variation_paths(base_out, max(1, variations))
    is_loop: bool = base_out.stem.endswith("_loop")

    with tempfile.TemporaryDirectory() as tmp_dir:
        raw_ogg: Path = Path(tmp_dir) / f"fs_{sound_id}.ogg"
        dl_resp: requests.Response = requests.get(dl_url, timeout=30)
        dl_resp.raise_for_status()
        raw_ogg.write_bytes(dl_resp.content)

        results: list[dict[str, Any]] = []
        n_vars: int = len(targets)
        for idx, dst in enumerate(targets):
            if n_vars > 1:
                frac: float = (float(idx) / float(n_vars - 1)) * 2.0 - 1.0  # -1 .. +1
                var_semi: float = pitch_semitones + frac * 0.6
                eq_hz: int = 1800 + idx * 450
                eq_db: float = frac * 2.2
                start_trim: float = 0.0 if is_loop else (idx * 0.003 if max_len_sec <= 0.0 or max_len_sec > 0.2 else 0.0)
            else:
                var_semi = pitch_semitones
                eq_hz = 0
                eq_db = 0.0
                start_trim = 0.0

            dur, rms, frames = _render_ffmpeg_master(
                src_path=raw_ogg,
                dst_path=dst,
                pitch_semitones=var_semi,
                trim_silence=trim_silence,
                lowpass_hz=lowpass_hz,
                highpass_hz=highpass_hz,
                drive_gain_db=drive_gain_db,
                max_len_sec=max_len_sec,
                start_trim_sec=start_trim,
                is_loop=is_loop,
                eq_tilt_hz=eq_hz,
                eq_tilt_db=eq_db,
                silence_threshold_db=silence_threshold_db,
                comp_attack_ms=comp_attack_ms,
                mid_boost_hz=mid_boost_hz,
                mid_boost_db=mid_boost_db,
                pre_delay_ms=pre_delay_ms,
            )
            results.append({
                "path": str(dst),
                "duration_sec": round(dur, 4),
                "rms": round(rms, 5),
                "frames": frames,
                "loop": is_loop,
            })

    return {
        "sound_id": int(sound_id),
        "sound_name": str(meta.get("name", "")),
        "username": str(meta.get("username", "")),
        "license": lic,
        "outputs": results,
    }


@mcp.tool()
def synth_industrial_layer(preset: str, out_rel_path: str, variations: int = 3) -> dict[str, Any]:
    """Generate physical industrial SFX layers using NumPy + SciPy + FFmpeg."""
    base_out: Path = _sanitize_rel_path(out_rel_path)
    targets: list[Path] = _variation_paths(base_out, max(1, variations))
    is_loop: bool = base_out.stem.endswith("_loop")
    lp_hz: int = 240 if preset == "warm_50hz_core_hum" else (2200 if preset == "gimbal_servo_motor" else 0)
    sil_db: float = -32.0 if preset in ("geiger_gm_bakelite", "geiger_gm_burst", "live_shock_zap") else -42.0

    outputs: list[dict[str, Any]] = []
    with tempfile.TemporaryDirectory() as tmp_dir:
        for idx, dst in enumerate(targets):
            arr: np.ndarray = _synth_preset_array(preset, idx, is_loop)
            raw_wav: Path = Path(tmp_dir) / f"synth_{idx}.wav"
            _write_numpy_wav(arr, raw_wav)
            if preset == "warm_50hz_core_hum":
                dst.parent.mkdir(parents=True, exist_ok=True)
                _run_ffmpeg([
                    "-i", str(raw_wav),
                    "-af", "lowpass=f=240,atrim=1.0:3.0,asetpts=PTS-STARTPTS,alimiter=limit=0.707",
                    "-ar", str(TARGET_SAMPLE_RATE),
                    "-ac", "1",
                    "-c:a", "pcm_s16le",
                    str(dst),
                ])
                _inject_wav_smpl_loop(dst)
                dur, rms, frames = _probe_wav(dst)
            else:
                dur, rms, frames = _render_ffmpeg_master(
                    src_path=raw_wav,
                    dst_path=dst,
                    pitch_semitones=0.0,
                    trim_silence=False,
                    lowpass_hz=lp_hz,
                    highpass_hz=0,
                    drive_gain_db=0.0,
                    max_len_sec=0.0,
                    start_trim_sec=0.0,
                    is_loop=is_loop,
                    silence_threshold_db=sil_db,
                )
            outputs.append({
                "path": str(dst),
                "duration_sec": round(dur, 4),
                "rms": round(rms, 5),
                "frames": frames,
                "loop": is_loop,
            })

    return {"preset": preset, "outputs": outputs}


def _run_cli() -> None:
    parser: argparse.ArgumentParser = argparse.ArgumentParser(description="Meltdown Sector 84 Foley Forge CLI")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_search = sub.add_parser("search")
    p_search.add_argument("--query", required=True)
    p_search.add_argument("--max-duration", type=float, default=10.0)

    p_fetch = sub.add_parser("fetch")
    p_fetch.add_argument("--sound-id", type=int, required=True)
    p_fetch.add_argument("--out", required=True)
    p_fetch.add_argument("--pitch", type=float, default=0.0)
    p_fetch.add_argument("--no-trim", action="store_true")
    p_fetch.add_argument("--lowpass", type=int, default=0)
    p_fetch.add_argument("--highpass", type=int, default=0)
    p_fetch.add_argument("--drive-db", type=float, default=0.0)
    p_fetch.add_argument("--max-len", type=float, default=0.0)
    p_fetch.add_argument("--variations", type=int, default=1)
    p_fetch.add_argument("--silence-db", type=float, default=-42.0)
    p_fetch.add_argument("--comp-attack", type=float, default=5.0)
    p_fetch.add_argument("--mid-hz", type=int, default=0)
    p_fetch.add_argument("--mid-db", type=float, default=0.0)
    p_fetch.add_argument("--pre-delay-ms", type=float, default=0.0)

    p_synth = sub.add_parser("synth")
    p_synth.add_argument("--preset", required=True)
    p_synth.add_argument("--out", required=True)
    p_synth.add_argument("--variations", type=int, default=3)

    ns = parser.parse_args()
    if ns.cmd == "search":
        res = search_freesound_cc0(ns.query, ns.max_duration)
    elif ns.cmd == "fetch":
        res = fetch_and_master_sfx(
            sound_id=ns.sound_id,
            out_rel_path=ns.out,
            pitch_semitones=ns.pitch,
            trim_silence=not ns.no_trim,
            lowpass_hz=ns.lowpass,
            highpass_hz=ns.highpass,
            drive_gain_db=ns.drive_db,
            max_len_sec=ns.max_len,
            variations=ns.variations,
            silence_threshold_db=ns.silence_db,
            comp_attack_ms=ns.comp_attack,
            mid_boost_hz=ns.mid_hz,
            mid_boost_db=ns.mid_db,
            pre_delay_ms=ns.pre_delay_ms,
        )
    else:
        res = synth_industrial_layer(ns.preset, ns.out, ns.variations)
    print(json.dumps(res, indent=2))


if __name__ == "__main__":
    import sys

    if len(sys.argv) > 1 and sys.argv[1] in ("search", "fetch", "synth"):
        _run_cli()
    else:
        mcp.run()
