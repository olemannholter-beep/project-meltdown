---
name: komrad-cia-lore
description: >-
  Generates authentic 1984 MINATOM-84 Pravda directives, CIA sabotage forgeries, Security Manual '84
  rules, and Senior Inspector Oleg's counter-memos inside res://modules/inspector/. Use whenever
  authoring directive data, forgery detection rules, or Sector 84 lore.
---

# Komrad CIA Lore Officer — `res://modules/inspector/` (Godot 4.7)

> **Domain Lock:** Author directive datasets, forgery rules, and Lore resources inside `res://modules/inspector/`. Pass printed orders across the system using `Sector84Types.DirectiveData` (`res://shared/types.gd`) and `SignalBus.directive_printed`.

---

## 1. Satirical Voice & Sector 84 Lore

- **Deadpan 1984 Bureaucracy (*Papers, Please* meets *Chernobyl*):** Treat lethal coolant drains and redline surges as routine paperwork or bourgeois sabotage.
- **Canonical Institutions:** *Ministry of Atomic Harmony (MINATOM-84)*, *People's Automated Nuclear Plant No. 4 (Sector 84)*, *State Committee for Ideological Thermodynamics*, *KGB Directorate 4*, and *Directive Form 44-Б*.

---

## 2. Typed GDScript Directive Resource Schema

```gdscript
class_name PravdaDirectiveSpec
extends Resource

enum StampType {
	MINATOM_OFFICIAL,
	POLITBURO_URGENT,
	KGB_DIRECTORATE_4,
	PLANT_INTERNAL,
}

enum InkType {
	SOVIET_CRIMSON,
	BUREAU_VIOLET,
	FADED_BLACK,
	IMPERIALIST_BLUE,
}

@export var directive_id: String = "DIR-1984-001"
@export var title: String = "DIRECTIVE 44-B // ROUTINE INSPECTION"
@export var ministry_header: String = "MINISTRY OF ATOMIC HARMONY — PLANT NO. 4"
@export var date_text: String = "02.11.1984"
@export_multiline var body_text: String = ""
@export var stamp_type: StampType = StampType.MINATOM_OFFICIAL
@export var ink_type: InkType = InkType.SOVIET_CRIMSON
@export var authorization_code: String = "CCCP-84-42-БГ"
@export var watermark_text: String = "GLORY TO LABOR 1984 // СЛАВА ТРУДУ"
@export var is_cia_forgery: bool = false
@export var flaw_description: String = ""


func get_ink_color() -> Color:
	match ink_type:
		InkType.SOVIET_CRIMSON:
			return Sector84Types.COLOR_ALARM_RED
		InkType.BUREAU_VIOLET:
			return Color("#6a3d9a")
		InkType.FADED_BLACK:
			return Sector84Types.COLOR_BAKELITE_BLACK
		InkType.IMPERIALIST_BLUE:
			return Color("#1e66cc")
	return Sector84Types.COLOR_BAKELITE_BLACK


func to_directive_data() -> Sector84Types.DirectiveData:
	return Sector84Types.DirectiveData.new(
		directive_id,
		title,
		ministry_header,
		authorization_code,
		is_cia_forgery,
		flaw_description,
		Sector84Types.StampVerdict.PENDING
	)
```

---

## 3. Authentic Directives vs. CIA Sabotage Forgeries

### Authentic 1984 Directives (`is_cia_forgery = false`, `flaw_description = ""`)
1. **Header:** `"MINISTRY OF ATOMIC HARMONY — PLANT NO. 4"` (or valid KGB Directorate 4 / Politburo seal matching `stamp_type`).
2. **Date:** Strict European/Soviet `DD.MM.1984` (e.g. `02.11.1984`).
3. **Authorization Code:** `CCCP-84-[EVEN_2_DIGIT]-[CYRILLIC_2_CHAR]` (e.g. `CCCP-84-42-БГ`).
4. **Ink:** `SOVIET_CRIMSON`, `BUREAU_VIOLET`, or `FADED_BLACK` — NEVER `IMPERIALIST_BLUE`.
5. **UV Watermark:** `"GLORY TO LABOR 1984 // СЛАВА ТРУДУ"` (only visible inside the 3D UV Magnifying Glass).

### CIA Sabotage Forgeries (`is_cia_forgery = true`)
Always plant **1–2 verifiable discrepancies** matching `flaw_description`:
1. **UV Watermark Flaw:** `"PROPERTY OF LANGLEY PRINTING OFFICE // 1984"` or Western spelling `"GLORY TO LABOUR"`.
2. **Authorization Code Flaw:** Odd sector number (`CCCP-84-37-ДК`), wrong year (`CCCP-83-...`, `USA-84-...`), or Latin lookalikes instead of Cyrillic check letters.
3. **Date / Terminology Flaw:** American `MM/DD/1984` date (`11/02/1984`) or capitalist phrasing (*"People's Capitalist Reactor"*).
4. **Stamp / Ink Flaw:** Banned `IMPERIALIST_BLUE` ink or `PLANT_INTERNAL` seal on a `POLITBURO_URGENT` decree.

### Oleg's Counter-Weapon (`"Saboter Kristianov i Pravda-printeren"`)
When **Komrad Oleg** wants to needle **Chief Engineer Komrad Kristianov**, generate authentic `PLANT_INTERNAL` / `MINATOM_OFFICIAL` Pravda directives investigating Kristianov's reckless redline overclocking (`> 100 MW`), hoarding `COOLING` megawatts, or borscht spills on the `AZ-5` guard cover!
