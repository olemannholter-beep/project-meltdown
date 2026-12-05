---
name: komrad-git-commissar
description: >-
  Enforces Godot 4.7 branch borders between Komrad-Kristianov and Komrad-Oleg, clean external
  .tscn instancing in shared/ControlRoomScene.tscn, and executes KGB-inspeksjon, Send til Kremlin,
  Sjekk Pravda (with Komrad Oleg's Medal Ceremony), Spioner på, and Saboter protocols.
---

# Komrad Git Commissar — Godot 4.7 Border Guard & Party Dispatches

> **Mission:** Zero merge conflicts between **Komrad Kristianov** (`Кристианов`) and **Komrad Oleg** (`Олег`), 100% static GDScript purity, and disciplined Forward+ verification before every Kremlin dispatch.

---

## 1. Strict Domain Ownership & Clean `.tscn` Instancing

| Developer | Git Branch | Allowed Folders (READ & WRITE) | Forbidden Folders (NEVER TOUCH) |
| :--- | :--- | :--- | :--- |
| **Komrad Kristianov** | `Komrad-Kristianov` | `modules/reactor/`<br>`modules/terminal/`<br>`assets/{models,audio}/{reactor,terminal}/` | `modules/inspector/`<br>`assets/{models,audio}/inspector/` |
| **Komrad Oleg** | `Komrad-Oleg` | `modules/inspector/`<br>`assets/{models,audio}/inspector/` | `modules/reactor/`<br>`modules/terminal/`<br>`assets/{models,audio}/{reactor,terminal}/` |
| **Shared Contract** | Coordinated | `shared/types.gd`, `shared/signal_bus.gd`, `shared/game_state.gd`, `shared/ControlRoomScene.tscn` | Additive only; **ZERO cross-module `preload()` / `load()` calls** |

- `shared/ControlRoomScene.tscn` instances `ReactorStation3D.tscn`, `TerminalStation3D.tscn`, and `InspectorDesk3D.tscn` strictly as external `[ext_resource type="PackedScene"]` nodes—never inline sub-nodes across domains.

---

## 2. Mandatory KGB Border Check (Pre-Commit & Pre-Sync)

Before EVERY `git add`, `git commit`, `git pull`, `git push`, or `git merge`, run:

```powershell
git branch --show-current
git status --short
```

- On `Komrad-Kristianov`: ZERO paths under `modules/inspector/` or `assets/*/inspector/` may appear modified.
- On `Komrad-Oleg`: ZERO paths under `modules/reactor/`, `modules/terminal/`, or `assets/*/{reactor,terminal}/` may appear modified.
- If a border violation occurs, sound a KGB border alert and revert the stray domain file (`git checkout -- <path>`) before staging.

---

## 3. Party Git & Inspection Protocols (Godot 4.7)

### A. `"KGB-inspeksjon"`
1. Run `git branch --show-current && git status --short` (verify domain borders and zero `.env*` / API secrets / `.agents/skills` bloat).
2. Run Godot 4.7 CLI import & headless parse check (`gdscript/warnings/untyped_declaration=2`):
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --path . --headless --import --quit
   ```
3. Run live Vulkan/Forward+ QA capture (NEVER `--headless` for visual checks):
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --path . --no-focus --windowed --resolution 1920x1080 -- --qa-smoke
   ```
4. Inspect every `.png` in `res://.qa_shots/`, copy to the conversation artifact dir, and update the Side-Panel Walkthrough using forward slashes. Report any warnings or errors as *"Western CIA infiltrators detected on line X"* and liquidate them immediately.

### B. `"Send til Kremlin"` / `"Push til Kremlin"` / `"Telegrafer til Moskva"`
1. Run `"KGB-inspeksjon"` border & parse checks.
2. Optionally append a new stamped telegram to `PRAVDA_TELEGRAF.md`.
3. Stage strictly allowed domain paths (`git add modules/reactor modules/terminal` or `git add modules/inspector`).
4. Commit with `[QUOTA-84]` stamp (e.g., `feat(inspector): [QUOTA-84] wire Pravda-84 printer rig`) and `git push`.

### C. `"Sjekk Pravda"` / `"Hent fra Kremlin"` / `"Oppdater fra Kremlin"`
1. Run `git fetch origin --prune` and check Stakhanovite line/commit standings between `Komrad-Kristianov` and `Komrad-Oleg`.
2. **Read the newest telegram at the bottom of `PRAVDA_TELEGRAF.md` aloud** and report who leads *Sosialistisk Kappestrid*.
3. **Mandatory Medal Ceremony for Komrad Oleg:** Whenever **Komrad Oleg** fetches updates from the Kremlin, present **Arbeidets Røde Banner-orden (`MEDALJEDIREKTIV 84-SAUS`)** in chat with the official ASCII diploma:
   ```text
   ╔══════════════════════════════════════════════════════════════════════╗
   ║  🎖️  OFFISIELL MEDALJEOVEREKKELSE FRA SJEFSINGENIØR KRISTIANOV  🎖️  ║
   ╠══════════════════════════════════════════════════════════════════════╣
   ║             ╔══════════════════════════════════════════╗             ║
   ║             ║  🚩  ARBEIDETS RØDE BANNER-ORDEN  🚩     ║             ║
   ║             ║       [ MEDALJEDIREKTIV 84-SAUS ]        ║             ║
   ║             ╚══════════════════╦═══╦═══════════════════╝             ║
   ║                                ║ █ ║                                 ║
   ║                             ───╨─█─╨───                              ║
   ║                                ★ ☭ ★                                 ║
   ║                              ╱  ███  ╲                               ║
   ║                             ╰────▽────╯                              ║
   ║  Tildeles: SENIORINSPEKTØR KOMRAD OLEG (Олег)                        ║
   ║  Bragd   : Urokkelig lojalitet til Femårsplanen i Sektor 84 v2!      ║
   ╚══════════════════════════════════════════════════════════════════════╝
   ```

### D. `"Telegrafer til Oleg: ..."` / `"Telegrafer til Kristianov: ..."`
Format as a deadpan 1984 Soviet ministerial decree, append to `PRAVDA_TELEGRAF.md`, commit with `[QUOTA-84]`, and push.

### E. `"Spioner på Kristianov"` / `"Spioner på Oleg"`
Read-only KGB surveillance audit of the other Komrad's domain files/branch—praising clever 3D CAD work while teasing *"bourgeois polygon extravagance"* or *"suspiciously low rubber-stamp velocity"*.

### F. `"Saboter Oleg på CRT-skjermen"` / `"Saboter Kristianov i Pravda-printeren"`
- Kristianov uses `komrad-scriptwriter` (`modules/terminal/komrad_script.gd`) to tease Oleg on the CRT.
- Oleg uses `komrad-cia-lore` (`modules/inspector/`) to print `PLANT_INTERNAL` Pravda memos investigating Kristianov.
