---
name: komrad-inspector-desk
description: >-
  Komrad Oleg's dedicated skill for building the 100% 3D InspectorDesk3D station inside
  res://modules/inspector/ in Godot 4.7 Forward+. Covers the Pravda-84 tractor-feed dot-matrix
  printer, KGB Security Manual '84 page rig, UV Magnifying Glass custom shader, and Tween-driven
  [APPROVED] / [SHREDDED] rubber stamps.
---

# Komrad Inspector Desk Engineer — `res://modules/inspector/` (Godot 4.7)

> **Domain Mandate:** Everything inside Senior Inspector **Komrad Oleg**'s station (`res://modules/inspector/InspectorDesk3D.tscn`) MUST be a **100% physical 3D mesh**—zero 2D `Control` or `CanvasLayer` overlays.

---

## 1. Strict Domain Boundary Rule

- **ONLY** create, modify, or delete files inside:
  - `res://modules/inspector/`
  - `res://assets/models/inspector/`
  - `res://assets/audio/inspector/`
- **NEVER** modify `res://modules/reactor/` or `res://modules/terminal/`.
- Communicate with the reactor, terminal, and bunker lighting **exclusively** through `GameState`, `SignalBus`, and `Sector84Types`.

---

## 2. Core 3D Desk Hardware Components

### A. Pravda-84 Tractor-Feed Dot-Matrix Printer & Perforated Paper (`#e6dec3`)
- Feeds curved/extruded 3D tractor-feed directive meshes (`#e6dec3`) out of the printer platen onto the desk surface (`Layer 5 = Documents`).
- Render directive text (`ministry_header`, `title`, `auth_code`, body, official seal) onto a low-resolution `SubViewport` (`UPDATE_ONCE`) or dynamic `ImageTexture` using **`Courier Prime`** and `BaseMaterial3D.TEXTURE_FILTER_NEAREST`.
- Slide paper sheets across the desk surface using `PhysicsRayQueryParameters3D` raycast intersection against the desk plane.

### B. 3D KGB Security Manual '84 Page-Turning Rig
- Hinged 3D cloth-bound manual on the left side of the desk; pages turn smoothly via `Tween` (`Tween.TRANS_CUBIC`, `Tween.EASE_IN_OUT`)—never snap instantaneously.
- Displays active 1984 verification rules (`Courier Prime` & `Kremlin`):
  1. **Date Format:** `DD.MM.1984` (never American `MM/DD/1984` or expired `1983`).
  2. **Authorization Code:** `CCCP-84-[EVEN_2_DIGIT]-[CYRILLIC_2_CHAR]` (odd sector numbers or Latin homoglyphs are CIA forgeries).
  3. **Approved Ink Colors:** `SOVIET_CRIMSON`, `BUREAU_VIOLET`, `FADED_BLACK` (`IMPERIALIST_BLUE` is banned).
  4. **UV Watermark:** `"GLORY TO LABOR 1984 // СЛАВА ТРУДУ"`.

### C. 3D UV Magnifying Glass & Custom UV-Reveal Paper Shader
- Brass-and-Bakelite magnifying lens carried/hovered over directives via 3D pointer drag, pairing a local UV `OmniLight3D` (`#8855ff` / `#33ff66`) so Senior Inspector Oleg can inspect documents even when `GameState.facility_mw == 0.0` kills the overhead tungsten lamp.
- Bind `uv_lens_world_pos` and `uv_lens_radius` onto the paper's `ShaderMaterial` so the hidden watermark (`watermark_tex`) fluoresces **strictly inside the lens cone**:

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 paper_tint : source_color = vec4(0.902, 0.871, 0.765, 1.0); // #e6dec3
uniform sampler2D printed_tex : source_color, filter_nearest;
uniform sampler2D watermark_tex : source_color, filter_nearest;
uniform vec3 uv_lens_world_pos = vec3(0.0, -100.0, 0.0);
uniform float uv_lens_radius = 0.11;
uniform vec4 uv_glow_color : source_color = vec4(0.200, 1.000, 0.400, 1.0); // #33ff66

varying vec3 frag_world_pos;

void vertex() {
	frag_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 ink = texture(printed_tex, UV);
	vec4 wm = texture(watermark_tex, UV);
	float dist = distance(frag_world_pos.xz, uv_lens_world_pos.xz);
	float height_gate = 1.0 - smoothstep(0.18, 0.35, abs(frag_world_pos.y - uv_lens_world_pos.y));
	float cone = (1.0 - smoothstep(uv_lens_radius * 0.65, uv_lens_radius, dist)) * height_gate;

	ALBEDO = mix(paper_tint.rgb, ink.rgb, ink.a);
	ROUGHNESS = 0.88;
	EMISSION = uv_glow_color.rgb * wm.a * cone * 1.45;
}
```

### D. Physical 3D `[APPROVED]` & `[SHREDDED]` Rubber Ink Stamps
- Two physical wooden/Bakelite stamps on the right ink-pad tray (`#1b6e32` green for `APPROVED // ОДОБРЕНО`, `#ff2a2a` red for `SHRED // УНИЧТОЖЕНО`).
- Animate the stamp plunge onto the active 3D paper sheet via `Tween` (`TRANS_BACK`, `EASE_OUT`), apply the stamped imprint, emit `SignalBus.directive_stamped`, and slide approved paper to the archive tray or feed shredded paper into the pneumatic shredder slot:

```gdscript
class_name RubberStampRig3D
extends Node3D

@export var stamp_mesh: Node3D
@export var verdict: Sector84Types.StampVerdict = Sector84Types.StampVerdict.APPROVED

var _rest_pos: Vector3 = Vector3.ZERO
var _is_animating: bool = false


func _ready() -> void:
	if stamp_mesh != null:
		_rest_pos = stamp_mesh.position


func execute_stamp(target_local_pos: Vector3, directive: Sector84Types.DirectiveData) -> void:
	if _is_animating or stamp_mesh == null or directive == null:
		return
	_is_animating = true
	var hover_pos: Vector3 = target_local_pos + Vector3(0.0, 0.14, 0.0)
	var impact_pos: Vector3 = target_local_pos + Vector3(0.0, 0.01, 0.0)

	var tw: Tween = create_tween()
	tw.tween_property(stamp_mesh, "position", hover_pos, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(stamp_mesh, "position", impact_pos, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		var expected: Sector84Types.StampVerdict = (
			Sector84Types.StampVerdict.SHREDDED
			if directive.is_cia_forgery
			else Sector84Types.StampVerdict.APPROVED
		)
		directive.verdict = verdict
		SignalBus.directive_stamped.emit(directive.id, verdict, verdict == expected)
	)
	tw.tween_property(stamp_mesh, "position", _rest_pos, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void: _is_animating = false)
```
