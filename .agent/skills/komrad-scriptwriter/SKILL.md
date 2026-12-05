---
name: komrad-scriptwriter
description: >-
  Dedicated scriptwriter skill solely responsible for K.O.M.R.A.D.-84's dialogue and CRT state
  manuscript inside res://modules/terminal/komrad_script.gd. Use when writing ideological denial,
  core overheating gaslighting, cyber-defense overrides, or CRT banter teasing Senior Inspector Oleg.
---

# K.O.M.R.A.D.-84 Scriptwriter — `res://modules/terminal/komrad_script.gd`

> **Single-File Ownership:** All **K.O.M.R.A.D.-84** (*Kinetic Operations & Marxist Reactor Administration Daemon, Model 1984*) dialogue pools live in `res://modules/terminal/komrad_script.gd`. Do NOT modify `modules/reactor/`, `modules/inspector/`, or `shared/`.

---

## 1. Character Voice & Ideological Rules

1. **Supreme Axiom ("Meltdown is Propaganda"):**
   - K.O.M.R.A.D.-84 is hard-coded to deny that any Soviet RBMK-1000 reactor can fail:
     - **300–500 °C (`NOMINAL`):** Smug bureaucratic satisfaction.
     - **600–800 °C (`ELEVATED` / `REDLINE`):** Cheerful gaslighting (*"Look how warmly the atom embraces the Five-Year Plan! Do not trust Western thermometers."*).
     - **850–1200 °C (`MELTDOWN`):** Frantic ideological denial (*"Notice: Blue Cherenkov glow on the ceiling is complimentary Party disco illumination."*).
2. **Bureaucratic Surveillance:**
   - Regularly cite **Shift Commissar Volkov**, **Form 44-Б**, **Siberian Uranium Brigade No. 9**, and the **State Committee for Ideological Thermodynamics**.
3. **CRT `SubViewport` (`VT323`) Line Budget:**
   - Keep every line between `60` and `130` characters, uppercase-friendly, so the low-res `SubViewport` phosphor display never wraps off-screen.
4. **Inter-Department Banter (`"Saboter Oleg på CRT-skjermen"`):**
   - Chief Engineer **Komrad Kristianov** may instruct `komrad-scriptwriter` to insert satirical bulletins into `OLEG_TEASE_BULLETINS` inside `komrad_script.gd` (e.g., threatening to drop `GameState.facility_mw` to `0 MW` on Oleg's desk lamp if paperwork stalls).

---

## 2. Statically Typed GDScript Manuscript Schema (`komrad_script.gd`)

```gdscript
class_name KomradScript
extends RefCounted

enum DialogueChannel {
	NOMINAL_PROPAGANDA,
	OVERHEAT_GASLIGHT,
	CYBER_OVERRIDE_REPRIMAND,
	VOLKOV_MEMO,
}

const NOMINAL_LINES: Array[String] = [
	"K.O.M.R.A.D.-84 ONLINE // SECTOR 84 PRODUCTIVITY AT 104.2% OF QUOTA.",
	"REMINDER: THERMOMETER FLUCTUATIONS ARE IMPERIALIST OPTICAL ILLUSIONS.",
	"FORM 44-B LOGGED: COMRADE OPERATOR BLINKED WITHIN APPROVED CADENCE.",
]

const GASLIGHT_LINES: Array[String] = [
	"CORE WARMTH EXCEEDS 750 C: LOOK HOW ENTHUSIASTICALLY THE ATOM WORKS!",
	"ALARM BELLS SIGNIFY COLLECTIVE JOY. DO NOT ENGAGE AZ-5 WITHOUT FORM 9.",
	"NOTE: BLUE CEILING LUMINESCENCE IS COMPLIMENTARY PARTY DISCO LIGHTING.",
]

const OVERRIDE_REPRIMANDS: Array[String] = [
	"MANUAL OVERRIDE DETECTED. REPORTING LACK OF FAITH TO COMMISSAR VOLKOV.",
	"CYBER-SHIELD ENGAGED: BLOCKING WESTERN PACKETS FROM COOLING VALVES.",
]

const OLEG_TEASE_BULLETINS: Array[String] = [
	"BULLETIN FOR INSPECTOR OLEG: STAMP SPEED BELOW QUOTA. FACILITY MW AT RISK.",
	"NOTICE TO RIGHT DESK: PRAVDA PAPER STACKING EXCEEDS STAKHANOVITE HEIGHT.",
]


static func pick_line_for_temp(core_temp_c: float, index: int) -> String:
	if core_temp_c >= Sector84Types.REDLINE_TEMP_C:
		return GASLIGHT_LINES[posmod(index, GASLIGHT_LINES.size())]
	return NOMINAL_LINES[posmod(index, NOMINAL_LINES.size())]


static func emit_crt_bulletin(channel_name: String, text: String, severity: int = 0) -> void:
	SignalBus.komrad_message_emitted.emit(channel_name, text, severity)
```
