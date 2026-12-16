---
name: komrad-bunker-lighting
description: >-
  Governs Godot 4.7 Forward+ lighting and atmosphere for Sector 84's 1984 Soviet nuclear bunker.
  Use when configuring WorldEnvironment (VoxelGI/SDFGI, volumetric dust fog, ACES bloom limits),
  placing native Godot 4.7 AreaLight3D fixtures (CRTs, annunciators, fluorescent cages), or wiring
  dynamic GameState.facility_mw brownouts and #ff2a2a klaxon sweeps.
---

# Komrad Bunker Lighting — Godot 4.7 Forward+ Sector 84 Atmosphere

> **Visual Mandate:** High-contrast 1984 Soviet chiaroscuro—deep Bakelite shadows (`#141414`), warm tungsten desk focus, cold `#33ff66` phosphor CRT bounce, and disciplined HDR glow with **zero neon bloom blowouts**.

---

## 1. Forward+ `WorldEnvironment` & Zero-Bloom-Blowout Discipline

Configure `WorldEnvironment` inside `res://shared/ControlRoomScene.tscn`:
- **Tonemapping:** `tonemap_mode = Environment.TONE_MAPPER_ACES` (`3`), `tonemap_exposure = 1.0`, `tonemap_white = 6.0`.
- **Glow Discipline (Prevent Text & Gauge Washout):**
  - `glow_enabled = true`
  - `glow_hdr_threshold = 1.2` (ONLY true HDR emissives above `1.2` bloom; `#e6dec3` paper and `#33ff66` CRT text stay razor sharp)
  - `glow_bloom = 0.05` (never `> 0.08`)
  - `glow_intensity = 0.45`
- **Global Illumination (`VoxelGI` vs. `SDFGI`):**
  - **Preferred for Sector 84 Bunker:** Bake a static `VoxelGI` node enclosing the enclosed concrete control room (`subdiv = VoxelGI.SUBDIV_128`, `dynamic_range = 4.0`) so CRT phosphor `#33ff66` and tungsten desk bounce realistically off concrete pilasters and Soviet `#23332b` steel.
  - Use `SDFGI` only if large open exterior/shaft geometry is added later; never enable both simultaneously.
- **Volumetric Dust Fog:**
  - `volumetric_fog_enabled = true`
  - `volumetric_fog_density = 0.018` (subtle floating radioactive/graphite dust without muddying CRT legibility)
  - `volumetric_fog_albedo = Color("#1b2420")`
  - Pair with localized `FogVolume` boxes (`density = 0.04`) strictly under overhead caged ceiling fixtures and steam vents.

---

## 2. Native Godot 4.7 `AreaLight3D` Placement

Godot 4.7 introduces native rectangular **`AreaLight3D`** (verified in `4.7.2`: `area_size`, `area_range`, `area_attenuation`, `area_normalize_energy`, `area_texture`). Prefer `AreaLight3D` over hacked arrays of `OmniLight3D`s for all rectangular 1984 hardware light sources:

| Fixture | `area_size` | Color & Energy | Notes |
| :--- | :--- | :--- | :--- |
| **K.O.M.R.A.D.-84 / ISKRA-84 Curved CRT** | `Vector2(0.42, 0.32)` | `#33ff66`, `light_energy = 1.1`, `area_range = 2.4` | Optionally bind `area_texture = crt_subviewport.get_texture()` so live phosphor text casts true green bounce onto the keyboard and operator hands. |
| **Annunciator Alarm Tile Grid** | `Vector2(0.85, 0.24)` | `#ffb000` / `#ff2a2a`, `light_energy = 0.65`, `area_range = 1.8` | Mounted `0.01m` proud of recessed bulkhead alarm grid; energy scales with active warning tiles. |
| **Caged Soviet Fluorescent Ceiling Tube** | `Vector2(1.20, 0.14)` | `#cfe0c8`, `light_energy = 1.6`, `area_range = 5.5` | Enable `shadow_enabled = true` selectively on 1–2 primary hero fixtures; keep `area_normalize_energy = true`. |

> **Scale Note:** `AreaLight3D` shines on tight desk/console stations (`ControlRoomScene`), whereas in huge 20–30m multi-tier halls (`Floor 1–3`), replace wide LTC `AreaLight3D` wall washes with targeted `SpotLight3D` pairs to protect the native 4K `>= 60.0 FPS` budget.

```gdscript
class_name Sector84AreaFixtures
extends RefCounted


static func configure_crt_area_light(
	light: AreaLight3D,
	crt_viewport: SubViewport
) -> void:
	light.area_size = Vector2(0.42, 0.32)
	light.area_range = 2.4
	light.area_attenuation = 1.4
	light.area_normalize_energy = true
	light.light_color = Sector84Types.COLOR_CRT_PHOSPHOR
	light.light_energy = 1.1
	if crt_viewport != null:
		light.area_texture = crt_viewport.get_texture()
```

---

## 3. Dynamic Power-Linked Lighting (`GameState` + `SignalBus`)

All bunker lights react in real time to `GameState.facility_mw`, `GameState.is_redline()`, and `GameState.core_temp`:

1. **Komrad Oleg's Tungsten Desk Lamp (`SpotLight3D` `#ffd18f`):**
   - `facility_mw >= 25.0`: Steady warm pool (`light_energy = 2.4`) illuminating the Pravda-84 printer, KGB Manual '84, and stamps.
   - `1.0 <= facility_mw < 25.0`: Low-voltage brownout flicker driven by layered deterministic sine/noise modulation (`0.25..1.2` energy) synced with `SignalBus.facility_flicker_changed`.
   - `facility_mw <= 0.5`: **Total desk blackout (`0.0` energy)** — leaving only K.O.M.R.A.D.-84's `#33ff66` `AreaLight3D` and Komrad Oleg's UV magnifying lens!
2. **Spinning `#ff2a2a` Ceiling Klaxon Sweep:**
   - Dormant (`light_energy = 0.0`) during `AlertLevel.NOMINAL` / `ELEVATED`.
   - Activates automatically when `GameState.is_redline()` (`total_mw > 100.0`) or `GameState.core_temp >= Sector84Types.REDLINE_TEMP_C` (`750.0 °C`):
     - Spin the klaxon rotor `Node3D` (`rotate_y(delta * 5.2)`) carrying opposing `#ff2a2a` `SpotLight3D` beams plus a subtle pulsed `OmniLight3D` core (`light_energy = 1.2 + 1.1 * sin(phase)`).

```gdscript
class_name BunkerLightingRig
extends Node3D

@export var desk_lamp_spot: SpotLight3D
@export var klaxon_rotor: Node3D
@export var klaxon_omni: OmniLight3D

var _target_facility_intensity: float = 1.0
var _klaxon_active: bool = false
var _time_acc: float = 0.0


func _ready() -> void:
	SignalBus.facility_flicker_changed.connect(_on_facility_flicker_changed)
	SignalBus.power_distribution_changed.connect(_on_power_changed)
	SignalBus.core_temp_changed.connect(_on_temp_changed)
	_refresh_klaxon_state()


func _process(delta: float) -> void:
	_time_acc += delta
	_update_desk_lamp()
	_update_klaxon(delta)


func _on_facility_flicker_changed(intensity: float) -> void:
	_target_facility_intensity = clampf(intensity, 0.0, 1.5)


func _on_power_changed(
	_cooling: float,
	_defense: float,
	_facility: float,
	_total: float,
	_redline: bool
) -> void:
	_refresh_klaxon_state()


func _on_temp_changed(_temp: float, _level: Sector84Types.AlertLevel) -> void:
	_refresh_klaxon_state()


func _refresh_klaxon_state() -> void:
	var alert: Sector84Types.AlertLevel = GameState.get_alert_level()
	_klaxon_active = (
		alert == Sector84Types.AlertLevel.REDLINE
		or alert == Sector84Types.AlertLevel.MELTDOWN
	)
	if not _klaxon_active and klaxon_omni != null:
		klaxon_omni.light_energy = 0.0


func _update_desk_lamp() -> void:
	if desk_lamp_spot == null:
		return
	if GameState.facility_mw <= 0.5:
		desk_lamp_spot.light_energy = 0.0
		return
	var flicker: float = 1.0
	if GameState.facility_mw < 25.0:
		var brownout: float = 1.0 - (GameState.facility_mw / 25.0)
		var wave: float = 0.5 + 0.5 * sin(_time_acc * 37.0) * cos(_time_acc * 19.3)
		flicker = lerpf(1.0, 0.25 + 0.75 * wave, brownout)
	desk_lamp_spot.light_energy = 2.4 * _target_facility_intensity * flicker


func _update_klaxon(delta: float) -> void:
	if not _klaxon_active:
		return
	if klaxon_rotor != null:
		klaxon_rotor.rotate_y(delta * 5.2)
	if klaxon_omni != null:
		klaxon_omni.light_energy = 1.2 + 1.1 * sin(_time_acc * 6.0)
```

---

## 4. Monumental Hall 4K 60+ FPS Atmosphere & Occlusion Playbook

Follow this proven Floor 1/2/3 pattern when lighting large architectural bunkers:

1. **Tri-Tone Chiaroscuro Hierarchy:** Keep `ambient_light_energy` ultra-low (`0.03–0.06`), separate cool steel-blue upper architectural rim light from warm tungsten work pools and crisp green/crimson instrument spills, and confine volumetric mist to compact localized `FogVolume` bounds (`volumetric_fog_energy = 0.0` on non-hero fills).
2. **Shadow & Batching Budget:** Keep `shadow_enabled = true` strictly on hero/midground pools, disable shadows on secondary fills/props, batch repeating stairways/railings/grating into `MultiMeshInstance3D`, and guard per-frame state pushes (e.g., CCTV capture zone arrays) against redundant updates.
3. **Aggressive Room Occlusion & No Phantom Shaft Slabs:** Wrap large perimeter halls in explicit `OccluderInstance3D` shells, and exclude tall/mezzanine rooms (`Floor 2` and `Floor 3`) from generic elevator shaft `FloorOccluderSlabs` so phantom slabs never bisect upper galleries or subfloor trenches.
4. **Mandatory Verification Pair:** Verify every monumental room with both an 8-angle 4K shot sweep (`>= 60.0 FPS` at `3840x2160`) and an automated Jolt test covering walkability, multi-level stairs/mezzanine loops, `facility_mw` brownouts, Redline klaxon activation, and `trimesh = 0`.
