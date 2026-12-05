---
name: komrad-soviet-panel-ui
description: >-
  Enforces 100% physical 3D Soviet instruments in Godot 4.7 Forward+ (zero 2D Control/CanvasLayer
  gameplay overlays). Use when building SubViewport micro-pixel CRT/gauge displays with
  TEXTURE_FILTER_NEAREST, PhysicsRayQueryParameters3D raycasting, pointer-dragged spaker levers,
  rotary coolant wheels, or Tween-animated hinged AZ-5 covers.
---

# Komrad Soviet Panel UI — 100% Physical 3D Instruments (Godot 4.7)

> **Zero 2D Gameplay UI:** Never place gameplay buttons, meters, or menus inside a 2D `CanvasLayer` or root `Control` HUD. Every gauge, needle, switch, rotary valve wheel, hinged `AZ-5` cover, Bakelite `spaker` lever, CRT monitor, manual page, UV lens, and rubber stamp MUST exist as an interactive 3D mesh in the bunker.

---

## 1. Strictly Banned vs. Required 3D Hardware Patterns

### Banned
- **NO 2D `Control` / `CanvasLayer` Gameplay Overlays:** All telemetry and controls live on physical 3D surfaces inside `ReactorStation3D`, `TerminalStation3D`, and `InspectorDesk3D`.
- **NO Click-Only `spaker` Levers:** Power routing levers and the `[SHIFT]` clutch MUST be dragged along their physical slot axis with the pointer (`primary_action` hold + motion) — never toggled by a single click.
- **NO Instant State Snaps:** Covers, toggles, dials, valves, and rubber stamps MUST animate smoothly via `Tween` overshoot/damped curves (`Tween.TRANS_BACK` / `Tween.TRANS_CUBIC`).
- **NO Linear-Blurred Micro-Pixel Displays:** Procedural `SubViewport` CRT screens and paper textures MUST use `BaseMaterial3D.TEXTURE_FILTER_NEAREST`.
- **NO Floating `Label3D`:** Every 3D label sits flush on a physical stamped plate or recessed bezel.

### Required Palette & Typography
- **Palette:** Bakelite Black `#141414`, Soviet Panel Green `#23332b` (accent `#364940`), CRT Phosphor Green `#33ff66` (dark bezel `#061a0c`), Industrial Hazard Yellow `#ffb000`, Crimson Alarm / Stamp Red `#ff2a2a`, Aged Tractor Paper / Gauge Dials `#e6dec3`.
- **Fonts (`res://assets/fonts/`):**
  - **`Kremlin` (`kremlin.ttf`):** Stenciled/engraved metal plates, warnings, console headers.
  - **`VT323`:** K.O.M.R.A.D.-84 low-res `SubViewport` CRT & Nixie diagnostic readouts.
  - **`Courier Prime`:** Pravda dot-matrix tractor-feed paper, KGB Security Manual '84, ink stamps.

---

## 2. Low-Res `SubViewport` Micro-Pixel Display Pattern

Render crisp 1984 phosphor displays and dot-matrix paper onto 3D `MeshInstance3D` surfaces using a low-resolution `SubViewport` (`320x240` for CRT, `512x640` for Pravda sheets) with `TEXTURE_FILTER_NEAREST` and dirty-flag updates (`UPDATE_ONCE` or `UPDATE_WHEN_VISIBLE`) to avoid wasting GPU fillrate on idle frames:

```gdscript
class_name PixelViewportDisplay
extends Node3D

@export var display_mesh: MeshInstance3D
@export var sub_viewport: SubViewport
@export var phosphor_tint: Color = Sector84Types.COLOR_CRT_PHOSPHOR
@export var emission_energy: float = 1.35


func _ready() -> void:
	if sub_viewport == null or display_mesh == null:
		return
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	sub_viewport.transparent_bg = false

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = sub_viewport.get_texture()
	mat.albedo_color = Color.WHITE
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.emission_enabled = true
	mat.emission_texture = sub_viewport.get_texture()
	mat.emission = phosphor_tint
	mat.emission_energy_multiplier = emission_energy
	display_mesh.material_override = mat


func mark_dirty() -> void:
	if sub_viewport != null:
		sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
```

---

## 3. 3D Raycasting & Mandatory Pointer-Dragged `Spaker` Levers

Use `PhysicsRayQueryParameters3D` from the active `Camera3D` against the station's Jolt collision layer (`Layer 2 = ReactorControls`, `Layer 3 = TerminalControls`, `Layer 4 = InspectorDesk`, `Layer 5 = Documents`):

```gdscript
class_name SpakerLever3D
extends Node3D

@export var rail: Sector84Types.PowerRail = Sector84Types.PowerRail.COOLING
@export var pivot_arm: Node3D
@export var collider_body: StaticBody3D
@export var min_angle_deg: float = -38.0
@export var max_angle_deg: float = 38.0
@export var drag_pixels_full_throw: float = 180.0

var _is_dragging: bool = false
var _normalized_throw: float = 0.4
var _drag_start_y: float = 0.0
var _throw_at_drag_start: float = 0.4
var _active_tween: Tween = null


func _ready() -> void:
	_normalized_throw = clampf(GameState.get_rail_mw(rail) / Sector84Types.MAX_RAIL_MW, 0.0, 1.0)
	_apply_pivot_angle(_normalized_throw)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and _raycast_hits_self(mb.position):
				_begin_drag(mb.position.y)
				get_viewport().set_input_as_handled()
			elif not mb.pressed and _is_dragging:
				_end_drag()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _is_dragging:
		var mm: InputEventMouseMotion = event
		_update_drag(mm.position.y)
		get_viewport().set_input_as_handled()


func _raycast_hits_self(screen_pos: Vector2) -> bool:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or collider_body == null:
		return false
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * 8.0
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1 << 1)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == collider_body


func _begin_drag(mouse_y: float) -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_is_dragging = true
	_drag_start_y = mouse_y
	_throw_at_drag_start = _normalized_throw


func _update_drag(mouse_y: float) -> void:
	var delta_norm: float = (_drag_start_y - mouse_y) / drag_pixels_full_throw
	_normalized_throw = clampf(_throw_at_drag_start + delta_norm, 0.0, 1.0)
	_apply_pivot_angle(_normalized_throw)
	var target_mw: float = snappedf(_normalized_throw * Sector84Types.MAX_RAIL_MW, 5.0)
	GameState.set_rail_mw(rail, target_mw, GameState.redline_unlocked)


func _end_drag() -> void:
	_is_dragging = false
	var snapped_norm: float = snappedf(_normalized_throw, 0.05)
	_normalized_throw = snapped_norm
	var target_deg: float = lerpf(min_angle_deg, max_angle_deg, snapped_norm)
	if pivot_arm == null:
		return
	_active_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(pivot_arm, "rotation_degrees:x", target_deg, 0.14)


func _apply_pivot_angle(norm: float) -> void:
	if pivot_arm != null:
		pivot_arm.rotation_degrees.x = lerpf(min_angle_deg, max_angle_deg, norm)
```

### Rotary Coolant Valves & Hinged `AZ-5` Cover Rules
- **Rotary Valve Wheels:** Accumulate signed angular delta around the wheel's screen-space projected center during pointer drag (`atan2`), smoothly driving coolant flow rate and subtle mechanical bearing resistance.
- **Hinged `AZ-5` Safety Cover:** Gate the crimson `AZ-5` plunger's `StaticBody3D` collision (`disabled = not cover_open`) until the operator flips the acrylic guard open with a `Tween.TRANS_BACK` `95°` hinge rotation. Never allow clicking through a closed cover.
