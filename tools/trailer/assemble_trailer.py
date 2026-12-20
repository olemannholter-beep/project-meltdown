"""Assemble V6 1080p 30 FPS theatrical MP4 trailer (11 shots, ~61.20s, pure fadeblack, clean text canvas).

Reads `.qa_shots/trailer_build/timeline.json` and `raw_capture.avi`, trims all 11 shots,
supersamples 4K -> 1080p Lanczos, chains pure `fadeblack` transitions, applies a subtle
final-title darkening scrim over live moving crimson footage, adds 2.39:1 letterbox bars,
keeps Shots 1-10 free of 2D text overlays (Shot 3 has the real 3D pine-trunk title drop),
keeps the clean closing title card over Shot 11, and muxes 48 kHz AAC audio (subtle Lada + wolf howl only).
"""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT_DIR: Path = Path(__file__).resolve().parents[2]
BUILD_DIR: Path = ROOT_DIR / ".qa_shots" / "trailer_build"
TIMELINE_PATH: Path = BUILD_DIR / "timeline.json"
RAW_AVI_PATH: Path = BUILD_DIR / "raw_capture.avi"
OVERRIDE_AVI_PATH: Path = BUILD_DIR / "raw_capture_shot2.avi"
OVERRIDE_TIMELINE_PATH: Path = BUILD_DIR / "timeline_override.json"
AUDIO_WAV_PATH: Path = BUILD_DIR / "trailer_master_audio.wav"
FILTER_SCRIPT_PATH: Path = BUILD_DIR / "filtergraph.txt"
OUT_MP4_PATH: Path = ROOT_DIR / "docs" / "media" / "meltdown_is_propaganda_trailer.mp4"


def main() -> None:
    if not TIMELINE_PATH.exists():
        raise FileNotFoundError(f"Missing timeline manifest: {TIMELINE_PATH}")
    if not RAW_AVI_PATH.exists():
        raise FileNotFoundError(f"Missing raw Godot capture: {RAW_AVI_PATH}")
    if not AUDIO_WAV_PATH.exists():
        raise FileNotFoundError(f"Missing trailer master audio: {AUDIO_WAV_PATH}")

    timeline = json.loads(TIMELINE_PATH.read_text(encoding="utf-8"))
    shots_by_id = {s["id"]: s for s in timeline["shots"]}
    use_override_s2: bool = OVERRIDE_AVI_PATH.exists() and OVERRIDE_TIMELINE_PATH.exists()
    override_shot_by_id: dict[str, dict] = {}
    if use_override_s2:
        ov_tl = json.loads(OVERRIDE_TIMELINE_PATH.read_text(encoding="utf-8"))
        override_shot_by_id = {s["id"]: s for s in ov_tl["shots"]}
        if "shot2_lada_dashboard_watcher" not in override_shot_by_id:
            use_override_s2 = False

    shot_order = [
        "shot1_taiga_lada_drive",
        "shot2_lada_dashboard_watcher",
        "shot3_tree_title_reveal",
        "shot4_compound_aerial_sweep",
        "shot5_lobby_glide",
        "shot6_stairwell_drop",
        "shot7_hallway_rise",
        "shot8_control_room_cctv",
        "shot9_reactor_cherenkov_rzm",
        "shot10_komrad_eye_push",
        "shot11_switchgear_blackout_climax",
    ]
    for sid in shot_order:
        if sid not in shots_by_id:
            raise KeyError(f"Shot '{sid}' missing from timeline.json")

    lines: list[str]
    if use_override_s2:
        lines = ["[0:v]split=10[raw1][raw3][raw4][raw5][raw6][raw7][raw8][raw9][raw10][raw11];"]
    else:
        lines = ["[0:v]split=11[raw1][raw2][raw3][raw4][raw5][raw6][raw7][raw8][raw9][raw10][raw11];"]

    for idx, sid in enumerate(shot_order, start=1):
        if use_override_s2 and sid == "shot2_lada_dashboard_watcher":
            s = override_shot_by_id[sid]
            src_lbl = "[2:v]"
        else:
            s = shots_by_id[sid]
            src_lbl = f"[raw{idx}]"
        sf = int(s["active_start_frame"])
        ef = int(s["active_end_frame"])
        chain = [
            f"{src_lbl}trim=start_frame={sf}:end_frame={ef}",
            "setpts=PTS-STARTPTS",
            "scale=1920:1080:flags=lanczos",
            "setsar=1",
            "fps=30",
            "settb=AVTB",
            "format=yuv420p",
        ]
        if idx == 1:
            chain.append("fade=t=in:st=0:d=0.95")
        lines.append(",".join(chain) + f"[s{idx}];")

    # Pure fadeblack transitions across all 11 shots (total overlap = 8.20s -> 61.20s)
    fade_durations = [0.85, 0.85, 0.85, 0.85, 0.80, 0.80, 0.85, 0.80, 0.80, 0.75]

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
    climax_s, climax_e = shot_windows["shot11_switchgear_blackout_climax"]
    scrim_start = round(climax_s + 4.30, 2)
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

    # Zero intermediate 2D parody text overlays (Shots 1-10 clean; Shot 3 has real 3D title drop)

    # Shot 11: Closing Live Title Reveal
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
    ]
    if use_override_s2:
        cmd.extend(["-i", str(OVERRIDE_AVI_PATH)])
    cmd.extend([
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
        "19",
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
    ])
    print(
        f"[TRAILER-ASSEMBLE-V6.1] Target duration={total_dur:.2f}s "
        f"(closing_scrim={scrim_start:.2f}s, override_shot2={use_override_s2}). Running FFmpeg..."
    )
    proc = subprocess.run(cmd, cwd=str(ROOT_DIR), capture_output=True, text=True)
    if proc.returncode != 0:
        print(proc.stdout)
        print(proc.stderr)
        raise RuntimeError(f"FFmpeg failed with exit code {proc.returncode}")
    print(f"[TRAILER-ASSEMBLE-V6] Wrote {OUT_MP4_PATH}")


if __name__ == "__main__":
    main()
