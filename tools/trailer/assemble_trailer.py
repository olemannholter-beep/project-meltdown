"""Assemble V4 1080p 30 FPS theatrical MP4 trailer with Taiga Lada road drive, Compound sweep, pure fadeblack & Kremlin parody text.

Reads `.qa_shots/trailer_build/timeline.json` and `raw_capture.avi`, trims all 10 shots,
supersamples 4K -> 1080p Lanczos, chains pure `fadeblack` transitions, applies a subtle
final-title darkening scrim over live moving crimson footage, adds 2.39:1 letterbox bars,
overlays dark Soviet parody humor lines in unified `Kremlin` font directly over the clips,
and muxes 48 kHz AAC audio into `docs/media/meltdown_is_propaganda_trailer.mp4`.
"""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT_DIR: Path = Path(__file__).resolve().parents[2]
BUILD_DIR: Path = ROOT_DIR / ".qa_shots" / "trailer_build"
TIMELINE_PATH: Path = BUILD_DIR / "timeline.json"
RAW_AVI_PATH: Path = BUILD_DIR / "raw_capture.avi"
AUDIO_WAV_PATH: Path = BUILD_DIR / "trailer_master_audio.wav"
FILTER_SCRIPT_PATH: Path = BUILD_DIR / "filtergraph.txt"
OUT_MP4_PATH: Path = ROOT_DIR / "docs" / "media" / "meltdown_is_propaganda_trailer.mp4"


def _alpha_window(t0: float, t1: float, t2: float, t3: float) -> str:
    fi: float = max(0.05, t1 - t0)
    fo: float = max(0.05, t3 - t2)
    return (
        f"if(lt(t,{t0:.2f}),0,if(lt(t,{t1:.2f}),(t-{t0:.2f})/{fi:.2f},"
        f"if(lt(t,{t2:.2f}),1,if(lt(t,{t3:.2f}),({t3:.2f}-t)/{fo:.2f},0))))"
    )


def main() -> None:
    if not TIMELINE_PATH.exists():
        raise FileNotFoundError(f"Missing timeline manifest: {TIMELINE_PATH}")
    if not RAW_AVI_PATH.exists():
        raise FileNotFoundError(f"Missing raw Godot capture: {RAW_AVI_PATH}")
    if not AUDIO_WAV_PATH.exists():
        raise FileNotFoundError(f"Missing trailer master audio: {AUDIO_WAV_PATH}")

    timeline = json.loads(TIMELINE_PATH.read_text(encoding="utf-8"))
    shots_by_id = {s["id"]: s for s in timeline["shots"]}

    shot_order = [
        "shot1_taiga_lada_overhead",
        "shot2_forest_exit_plant_reveal",
        "shot3_compound_aerial_sweep",
        "shot4_lobby_glide",
        "shot5_turbine_drone",
        "shot6_hallway_rise",
        "shot7_control_room_pan",
        "shot8_reactor_elena_prowl",
        "shot9_komrad_push",
        "shot10_redline_climax",
    ]
    for sid in shot_order:
        if sid not in shots_by_id:
            raise KeyError(f"Shot '{sid}' missing from timeline.json")

    lines: list[str] = ["[0:v]split=10[raw1][raw2][raw3][raw4][raw5][raw6][raw7][raw8][raw9][raw10];"]

    for idx, sid in enumerate(shot_order, start=1):
        s = shots_by_id[sid]
        sf = int(s["active_start_frame"])
        ef = int(s["active_end_frame"])
        chain = [
            f"[raw{idx}]trim=start_frame={sf}:end_frame={ef}",
            "setpts=PTS-STARTPTS",
            "scale=1920:1080:flags=lanczos",
            "setsar=1",
            "fps=30",
            "settb=AVTB",
            "format=yuv420p",
        ]
        if idx == 1:
            chain.append("fade=t=in:st=0:d=1.10")
        lines.append(",".join(chain) + f"[s{idx}];")

    # Pure fadeblack transitions across all 10 shots (total overlap = 7.20s -> 51.80s)
    fade_durations = [0.80, 0.85, 0.85, 0.80, 0.85, 0.80, 0.80, 0.75, 0.70]

    shot_windows: dict[str, tuple[float, float]] = {}
    cur_label = "s1"
    s0_dur = float(shots_by_id[shot_order[0]]["duration_sec"])
    shot_windows[shot_order[0]] = (0.0, s0_dur)
    cur_dur = s0_dur

    for step_idx, tr_dur in enumerate(fade_durations, start=2):
        next_sid = shot_order[step_idx - 1]
        next_dur = float(shots_by_id[next_sid]["duration_sec"])
        offset = round(cur_dur - tr_dur, 4)
        out_label = f"xf{step_idx}" if step_idx < len(shot_order) else "v_xfade"
        lines.append(
            f"[{cur_label}][s{step_idx}]xfade=transition=fadeblack:duration={tr_dur:.2f}:offset={offset:.2f}[{out_label}];"
        )
        shot_windows[next_sid] = (offset, round(offset + next_dur, 4))
        cur_label = out_label
        cur_dur = round(offset + next_dur, 4)

    total_dur = cur_dur
    climax_s, climax_e = shot_windows["shot10_redline_climax"]
    scrim_start = round(climax_s + 2.95, 2)
    title_start = round(scrim_start + 0.20, 2)
    fade_out_start = round(total_dur - 1.30, 2)

    # Subtle darkening scrim during final live-footage title reveal
    lines.append(
        f"color=c=black:s=1920x1080:r=30:d={total_dur:.2f},format=rgba,"
        f"fade=t=in:st={scrim_start:.2f}:d=0.65:alpha=1,colorchannelmixer=aa=0.46[scrim];"
    )
    lines.append("[v_xfade]format=rgba[v_rgba];")
    lines.append("[v_rgba][scrim]overlay=shortest=1:format=rgb,")

    # 2.39:1 Theatrical Letterbox Bars
    lines.append(
        "drawbox=x=0:y=0:w=1920:h=138:color=black:t=fill,"
        "drawbox=x=0:y=942:w=1920:h=138:color=black:t=fill,"
    )

    # 1. Overhead Siberian Taiga Lada (lower-third so central highway & Lada shine clearly)
    s1a, _ = shot_windows["shot1_taiga_lada_overhead"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='MINATOM-84  -  SECTOR 84':"
        "fontcolor=#e6dec3:fontsize=50:x=(w-text_w)/2:y=h-252:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s1a + 1.10, s1a + 1.60, s1a + 4.70, s1a + 5.20)}',"
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='NIGHT SHIFT ARRIVAL. DO NOT QUESTION THE SNOW.':"
        "fontcolor=#ff2a2a:fontsize=24:x=(w-text_w)/2:y=h-192:"
        "shadowcolor=black@0.92:shadowx=2:shadowy=2:"
        f"alpha='{_alpha_window(s1a + 1.40, s1a + 1.90, s1a + 4.70, s1a + 5.20)}',"
    )

    # 3. Compound Aerial Sweep
    s3a, _ = shot_windows["shot3_compound_aerial_sweep"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='ZERO ACCIDENTS. EVER. DO NOT CHECK.':"
        "fontcolor=#e6dec3:fontsize=44:x=(w-text_w)/2:y=(h-text_h)/2:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s3a + 1.25, s3a + 1.70, s3a + 4.35, s3a + 4.85)}',"
    )

    # 5. Turbine Hall Drone
    s5a, _ = shot_windows["shot5_turbine_drone"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='EVERY LEAK IS SCHEDULED STEAM.':"
        "fontcolor=#e6dec3:fontsize=46:x=(w-text_w)/2:y=(h-text_h)/2:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s5a + 1.10, s5a + 1.55, s5a + 3.60, s5a + 4.10)}',"
    )

    # 7. Control Room A Pan
    s7a, _ = shot_windows["shot7_control_room_pan"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='3.6 ROENTGEN. OFFICIALLY OPTIMAL.':"
        "fontcolor=#e6dec3:fontsize=44:x=(w-text_w)/2:y=(h-text_h)/2:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s7a + 1.05, s7a + 1.50, s7a + 3.35, s7a + 3.85)}',"
    )

    # 8. Reactor Hall Elena Prowl
    s8a, _ = shot_windows["shot8_reactor_elena_prowl"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='THE CORE CANNOT EXPLODE. IT IS FORBIDDEN.':"
        "fontcolor=#e6dec3:fontsize=42:x=(w-text_w)/2:y=(h-text_h)/2:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s8a + 1.05, s8a + 1.50, s8a + 4.05, s8a + 4.55)}',"
    )

    # 9. K.O.M.R.A.D.-84 Mainframe
    s9a, _ = shot_windows["shot9_komrad_push"]
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='REPORT ANY MELTDOWN TO THE KGB.':"
        "fontcolor=#e6dec3:fontsize=44:x=(w-text_w)/2:y=(h-text_h)/2:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='{_alpha_window(s9a + 1.00, s9a + 1.45, s9a + 3.40, s9a + 3.90)}',"
    )

    # 10. Closing Live Title Reveal
    lines.append(
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='MELTDOWN IS PROPAGANDA':"
        "fontcolor=#e6dec3:fontsize=82:x=(w-text_w)/2:y=(h-text_h)/2-48:"
        "shadowcolor=black@0.92:shadowx=4:shadowy=4:"
        f"alpha='if(lt(t,{title_start:.2f}),0,if(lt(t,{title_start + 0.50:.2f}),(t-{title_start:.2f})/0.50,1))',"
        f"drawbox=x=580:y=556:w=760:h=3:color=#ff2a2a@0.95:t=fill:enable='between(t,{title_start + 0.35:.2f},{climax_e:.2f})',"
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='A SOVIET NIGHT SHIFT SIMULATOR':"
        "fontcolor=#ff2a2a:fontsize=30:x=(w-text_w)/2:y=(h-text_h)/2+46:"
        "shadowcolor=black@0.92:shadowx=3:shadowy=3:"
        f"alpha='if(lt(t,{title_start + 0.40:.2f}),0,if(lt(t,{title_start + 0.90:.2f}),(t-{title_start + 0.40:.2f})/0.50,1))',"
        "drawtext=fontfile='assets/fonts/kremlin.ttf':text='SECTOR 84  -  1984':"
        "fontcolor=#c4ccc0:fontsize=24:x=(w-text_w)/2:y=(h-text_h)/2+104:"
        "shadowcolor=black@0.92:shadowx=2:shadowy=2:"
        f"alpha='if(lt(t,{title_start + 0.75:.2f}),0,if(lt(t,{title_start + 1.25:.2f}),(t-{title_start + 0.75:.2f})/0.50,1))',"
    )

    # Final smooth fade to black
    lines.append(
        f"fade=t=out:st={fade_out_start:.2f}:d=1.30,format=yuv420p[vout]"
    )

    FILTER_SCRIPT_PATH.write_text("\n".join(lines), encoding="utf-8")
    OUT_MP4_PATH.parent.mkdir(parents=True, exist_ok=True)

    cmd = [
        "ffmpeg",
        "-y",
        "-i",
        str(RAW_AVI_PATH),
        "-i",
        str(AUDIO_WAV_PATH),
        "-filter_complex_script",
        str(FILTER_SCRIPT_PATH),
        "-map",
        "[vout]",
        "-map",
        "1:a",
        "-c:v",
        "libx264",
        "-preset",
        "slow",
        "-crf",
        "21",
        "-pix_fmt",
        "yuv420p",
        "-r",
        "30",
        "-c:a",
        "aac",
        "-b:a",
        "256k",
        "-ar",
        "48000",
        "-shortest",
        "-movflags",
        "+faststart",
        str(OUT_MP4_PATH),
    ]
    print(f"[TRAILER-ASSEMBLE-V4] Target duration={total_dur:.2f}s (climax_slam={scrim_start:.2f}s). Running FFmpeg...")
    proc = subprocess.run(cmd, cwd=str(ROOT_DIR), capture_output=True, text=True)
    if proc.returncode != 0:
        print(proc.stdout)
        print(proc.stderr)
        raise RuntimeError(f"FFmpeg failed with exit code {proc.returncode}")
    print(f"[TRAILER-ASSEMBLE-V4] Wrote {OUT_MP4_PATH}")


if __name__ == "__main__":
    main()
