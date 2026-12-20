---
name: komrad-atomgrad-cad
description: >-
  Canonical 80–140+ part 1984 Soviet RBMK-1000 hard-surface & compound-curved CAD standard for Meltdown is
  Propaganda v2 in Godot 4.7 Forward+ and Jolt Physics 3D. Use when authoring Blender 5.3 CLI / MCP .glb
  assemblies, Sub-D/lathe housings, shared GOST hardware, COLOR.rgb assembly wear bakes, Cycles bright-clay
  QC renders, procedural SurfaceTool / MultiMeshInstance3D hardware, BasisU .glb.import settings, Jolt
  analytical collision proxies, or checking off CAD_BUILD_QUEUE.md.
---

# Komrad Atomgrad CAD — 1984 RBMK-1000 Hard-Surface & First-Person Hero Standard

> **Binding Benchmark:** Every hero assembly, reactor console, CRT chassis, printer, bulkhead, and desk prop in **Meltdown is Propaganda v2** MUST achieve **80–140+ distinct mechanical parts** with crisp `0.002m–0.004m` bevels, `WeightedNormal` shading, physical transition collars, recessed seams, `COLOR.rgb` baked edge/contact wear, and Poly Haven `nor_gl` + `arm` PBR surface contrast. Bare `BoxMesh` / `CylinderMesh` greyboxes and "primitive soup" (raw intersecting boxes/cylinders used to pad part counts) are strictly forbidden.

---

## 1. Mandatory 4-Tier Mechanical Anatomy & Anti-Primitive-Soup Law

Every hero asset—whether forged in **Blender 5.3 CLI / MCP** (`assets/models/{reactor,terminal,inspector,shared}/*.glb`) or built procedurally in Godot 4.7 (`SurfaceTool` + `MultiMeshInstance3D`)—MUST include all 4 physical tiers **without raw 90° primitive intersections**:

| Tier | Engineering Layer | Required Geometric Details |
| :--- | :--- | :--- |
| **Tier 1** | **Compound-Curved / Cast / Brake-Formed Mass** | Sub-D + edge-creased stamped steel cowls, multi-plane brake-formed cabinets, stepped plinths, external stiffening ribs, 45° corner gussets, and `0.003m–0.006m` recessed panel seam reveals. Never a single beveled cube or wedge. |
| **Tier 2** | **Transition Collars & Sub-Assemblies** | Bolted flange collars, recessed 2-step stamped gauge bezels (`2–4 mm` inset), accordion rubber dust boots on lever slots, cooling fin stacks, lathe-turned Bakelite knobs, hinged Plexiglas `AZ-5` covers, spoked valve wheels, and stamped louvers. |
| **Tier 3** | **Plumbing, Conduits & Busbars** | Spline-swept braided cables, copper busbars on ribbed ceramic standoffs, coiled brass pressure pigtails, and coolant pipes—every penetration MUST seat inside a threaded gland nut, bolted circular flange, rubber grommet, or U-bolt saddle. |
| **Tier 4** | **GOST Fasteners, Gauges & Stamped Plaques** | Shared `tools/cad_forge_lib/gost_hardware.py` fasteners, `MultiMeshInstance3D` hex-bolt rings (`>= 6` repeated fasteners batched in one `MultiMesh`), `48`-seg cylindrical analog gauges, jeweled indicator bezels, and riveted **`Kremlin`** metal plaques. |

### First-Person `< 0.8 m` Hero Ergonomics & Construction Routing
1. **No Raw 90° Intersections (Collar / Bezel / Weld Law):** Never poke a lever shaft (`spaker`), cylinder, cable, or gauge barrel straight through a flat face. Seat every intersection inside a bolted bushing collar, 2-step recessed bezel lip, accordion rubber boot, or filleted weld bead.
2. **Sub-D + Edge Creases for Sheet-Metal & Castings:** Stamped cowls (`pravda84_printer`, `komrad84_crt_unit`), CRT barrel masks, molded Bakelite grips, and cast-iron yokes MUST use **Subdivision Surface + weighted edge creases (`0.75–0.88`)** or **multi-station Bezier profile lofting**.
3. **48–64 Segment Bezier Lathe Profiles (`bmesh.ops.spin`):** Turned wooden/Bakelite stamp handles, rotary contrast/brightness pots, brass UV lens barrels, and porcelain fuse caps MUST be revolved from continuous Bezier profiles with machined grooves/knurls—never stacked cones/spheres.
4. **Sculpted Keycaps & Draped Paper:** Mechanical Soviet keycaps MUST feature real **spherical top finger-dish indentations**. Tractor-feed paper (`#e6dec3`) MUST follow a smooth spline curve rather than a stiff flat plane.
5. **Soft / Cloth / Organic Routing:** Soft, cloth, and organic props (`KGB-84` buckram manual binding/fanned pages, rubber bellows, draped rags, jackets, humans, animals) MUST use headless Blender Cloth/Subsurf crease deformation or external Image-to-3D / Meshy base meshes -> quad-remesh/decimate -> Poly Haven CC0 PBR re-bind (stripping baked AI lighting)—never stacked geometric primitives.

### Flush Backing-Plate & Zero Floating `Label3D` Law
- `Label3D` text must **NEVER** float in mid-air or clip into panel faces.
- Every label MUST sit `0.002m` proud of an explicit dark matte/anodized stamped aluminum or enamel backing plate (`SPECULAR_DISABLED` or rough etched face so raking tungsten light never washes out Cyrillic lettering), using `res://assets/fonts/kremlin.ttf` for plaques, `VT323` for Nixie/CRT readouts, and `Courier Prime` for paper/stamps, flanked by corner rivets and backed by a physical analytical collider.
- **Plaque Font Glyph Guard (`kremlin.ttf`):** `res://assets/fonts/kremlin.ttf` lacks `•`, `/`, and `&` glyphs — always use `-` on stamped metal plaques.

---

## 2. Blender 5.3 CAD Forge, `COLOR.rgb` Wear Bake & Bright-Clay QC Pipeline

Use headless Blender 5.3 CLI (`py tools/blender_skills/blender-core/scripts/run_in_blender.py` or `blender.exe --background --python-exit-code 1 --python <script>.py`) and the `blender` MCP server (`execute_blender_code`, `get_scene_info`, `look`) to forge `.glb` assemblies inside the caller's authorized domain folder (`assets/models/{reactor,terminal,inspector,shared}/`):

1. **Units, Radial Segments & Orientation:**
   - Build in metric meters (`1 Blender unit = 1 Godot meter`), `Z`-up converted to Godot `-Z` forward on glTF export (`export_yup=True`), with origin grounded cleanly on the mounting base (`Y = 0.0` at floor or desk contact).
   - Use machined `32–48` radial segments on cylindrical/domed shells, gauges, pressure vessels, drums, and valves (`48–64` segments on close-up lathe-turned desk/console handles).
2. **Shared GOST Hardware (`tools/cad_forge_lib/gost_hardware.py`):**
   - Import standardized Soviet M6–M24 hex bolts + washers, captive slotted instrument screws, Bakelite toggle switches, accordion rubber dust boots, cable glands, and riveted plaques from `tools/cad_forge_lib/gost_hardware.py` rather than improvising ad-hoc fasteners per script.
3. **Bevels, Weighted Normals & `TriangulateNgons` Order:**
   - Apply `BEVEL` (`width = 0.002–0.004`, `segments = 2`, `limit_method = 'ANGLE'`) -> `WEIGHTED_NORMAL` (`keep_sharp = True`) -> `TRIANGULATE` (`TriangulateNgons`: `min_vertices = 5`, `keep_custom_normals = True`) before evaluating/applying final export meshes.
   - Mark hard creases sharp so smooth-shaded cylinders and brake-formed cabinets catch crisp Forward+ specular highlights without pillow shading.
4. **Named Material Slots -> Poly Haven PBR + Sector 84 Shaders (Zero Flat Toy Plastic):**
   - Assign clean semantic slot names (`mat_bakelite_black` `#141414`, `mat_soviet_green` `#23332b`, `mat_soviet_accent` `#364940`, `mat_hazard_yellow` `#ffb000`, `mat_alarm_red` `#ff2a2a`, `mat_aged_paper` `#e6dec3`, `mat_cast_iron`, `mat_machined_brass`, `mat_copper_bus`).
   - **Never ship bare solid-color `Principled BSDF` / `_make_std()` materials in Godot:** bind every visible world/prop slot to Poly Haven CC0 `nor_gl` (+Y OpenGL normal) + `arm` ORM textures (`tools/polyhaven_forge_mcp/`) or layered Sector 84 shaders (`soviet_machinery_enamel.gdshader` / `weathered_industrial_metal.gdshader`), using object-space UVs on moving props/vehicles so textures never swim.
5. **Mandatory Assembly `COLOR.rgb` Wear Bake (`tools/cad_forge_lib/vertex_wear_baker.py`):**
   - After applying modifiers/`TriangulateNgons` and **before** glTF export, call `bake_assembly_wear_colors(mesh_objects)` to write linear `FLOAT_COLOR` corner attributes (`COLOR_0` -> `COLOR.rgb` in Godot `.gdshader`, avoiding sRGB gamma-warp; add `5–10 mm` inset support loops on flat panels or use `bake_maps.py`, and set opt-in `vertex_wear_strength > 0.0` in Godot materials since `0.0` is the backward-compatible default):
     - `COLOR.r` = signed convex dihedral edge mask -> drives `#68251a` red-oxide primer and bare steel (`metallic = 0.92`) chipping specifically along real machined edges.
     - `COLOR.g` = multi-part BVH raycast contact & crevice AO -> bakes dark contact shadow/grease underneath bolt heads, riveted plaques, and gauge bezels.
     - `COLOR.b` = concave seam & downward-lip drip seed -> anchors vertical gravity oil/soot drip streaks.
6. **Mandatory Headless Cycles Bright-Clay Macro Gate (`tools/cad_forge_lib/clay_qc_gate.py`):**
   - Dark bunker chiaroscuro (`0.03–0.06` ambient) hides sloppy silhouettes. Before importing into Godot, render `<appDataDir>/brain/<conversation-id>/<asset>_clay_qc.png` at `1600x1200` via `render_headless_clay_qc()` (Cycles neutral semi-gloss studio clay + `ShaderNodeBevel` + raking key light, headless `-b` with zero desktop popups).
   - Visually inspect `<asset>_clay_qc.png` (and `look` in live MCP when interactive): reject and fix any un-collared 90° pokes, boxy ergonomic parts, floating screws, or shading pinches before exporting `.glb` (`export_vertex_color='ACTIVE'`, `export_all_vertex_colors=True`, `export_tangents=True`, `export_yup=True`, then run `verify_glb_contract(..., require_color0=True)` asserting `missing_uv = 0`, `missing_tan = 0`, `doubleSided = 0`, `missing_color0 = 0`).

---

## 2B. Organic & Architectural Room Overhaul Benchmark (Blender 5.3 CLI)

Match or exceed the density of Floor 1 Lobby (`7718619`), Floor 3 K.O.M.R.A.D.-84 Server Room (`a85e6d8`), and Floor 2 Control Room A (`a85e6d8`) whenever overhauling full rooms or exterior landmarks:

1. **Dual-Layer Organic + Industrial Modeling:** Pair monumental structural kits (ribbed arch columns, board-formed concrete with `~3m × 3m` expansion joints, coffered ceilings, Unistrut-clamped conduit runs every `1.8m`, overhead gantry cranes, mezzanine catwalks) with organic lived-in props (potted plants, slatted leather seating, draped jackets, thermoses, rags, catenary cable bundles routed lengthwise through bolted rubber cable ramps).
2. **Human & Animal Scope Boundary:** Do NOT build realistic humans or animals from procedural Blender primitives; use dedicated external/Meshy `.glb` assets re-bound to clean PBR materials and imported through BasisU (`=2`).
3. **Sloped `MultiMeshInstance3D` Transform Invariant:** When batching angled stairs, stringers, or railings, always scale locally via `b.scaled_local(size)` — NEVER `b.scaled(size)`, which shears non-axis-aligned geometry.

---

## 2C. Blender 5.3 QA, UV, Baking & Export Toolkit (`tools/blender_skills/` + `tools/cad_forge_lib/`)

A curated **7-skill, 13-tool** headless/MCP `bpy` suite vendored from `EL4CTEO/blender-skills` (MIT, commit `164b01d`) lives under `tools/blender_skills/` alongside Sector 84's shared CAD library in `tools/cad_forge_lib/` (`gost_hardware.py`, `vertex_wear_baker.py`, `clay_qc_gate.py`) so `.agent/skills/` stays strictly `komrad-*`.

- **Windows Runner:** Invoke with `py tools/blender_skills/blender-core/scripts/run_in_blender.py` (never bare `python`, which hits the Windows Store alias stub). `run_in_blender.py` auto-detects `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`; set `BLENDER_EXE` if overriding the binary.
- **Blender 5.3 API Reference:** Check `tools/blender_skills/blender-core/references/api-changes-5x.md` before writing `bpy` modifiers, Geometry Nodes inputs, `sharp_face` / `smooth_by_angle`, `mesh.corner_normals`, or EEVEE/Compositor code (avoid removed/deprecated pre-5.x calls like `mesh.use_auto_smooth`, `mesh.calc_normals_split()`, or `material.use_nodes`).

| Toolkit Path / Skill | Tools / Modules | Sector 84 Use Case |
| :--- | :--- | :--- |
| `tools/cad_forge_lib/` | `gost_hardware`, `vertex_wear_baker`, `clay_qc_gate` | Shared Soviet M6–M24 bolts/bezels/boots/switches, `FLOAT_COLOR` `COLOR.rgb` edge+AO baker, `1600x1200` headless Cycles raking-light clay QC gate, `verify_glb_contract` (`missing_uv`/`missing_tan`/`doubleSided`/`COLOR_0`) |
| `blender-core` | `env_report` | Inspect installed Blender 5.3 build, units, and scene inventory |
| `blender-asset-qa` | `qa_check`, `review_shots` | Catch Z-fighting, floating parts, flipped normals, bad UVs, Non-Color mismatches; render multi-angle contact sheets |
| `blender-retopology-uv` | `uv_pack`, `texel_density`, `auto_retopo` | Quad-remesh external organic meshes; normalize `px/m` texel density across Poly Haven panels; pack UVs with mip padding |
| `blender-hardsurface-modeling` | `apply_stack` | Non-destructive `Boolean (EXACT/MANIFOLD) -> Bevel -> WeightedNormal -> Triangulate` stacks |
| `blender-texture-baking` | `bake_maps` | Optional unique Cycles baking (`normal`, `ao`, `curvature`) + `--pack-orm` (`R=AO, G=Rough, B=Metal`) when converting AI/sculpted high-poly organics |
| `blender-export-pipelines` | `export_asset`, `check_export` | Re-import exported `.glb` in a clean scene to verify dims, pivots, materials, UVs, skins, and motion (pair with `verify_glb_contract` for tangents, `doubleSided`, and `COLOR_0`) |
| `blender-environment-kits` | `kit_check`, `scatter`, `terrain` | Snap-grid, pivot, seam, and density audits on modular wall/floor architectural kits |

### Headless CLI & Live MCP Commands

```powershell
# 1. Forge CAD, bake COLOR.rgb wear, render 1600x1200 Cycles bright-clay QC, and export .glb (exits 1 on any error)
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --python-exit-code 1 --python assets/models/inspector/forge_pravda84_printer.py

# 2. Pre-export geometric & material QA + Workbench wire/material contact sheet
py tools/blender_skills/blender-core/scripts/run_in_blender.py --blend asset.blend --tool qa_check --require-pass -- --objects ConsoleBody --profile game
py tools/blender_skills/blender-core/scripts/run_in_blender.py --blend asset.blend --tool review_shots -- --objects ConsoleBody --mode wire --res 512 --out .qa_shots/blender_wire_review.png

# 3. Texel density audit/normalization & UV packing
py tools/blender_skills/blender-core/scripts/run_in_blender.py --blend asset.blend --tool texel_density -- --objects ConsoleBody --res 2048 --set 512 --margin-px 12 --save uv_scaled.blend
py tools/blender_skills/blender-core/scripts/run_in_blender.py --blend asset.blend --tool uv_pack -- --objects ConsoleBody --method seams --res 2048 --margin-px 12 --save uv_packed.blend

# 4. Exported .glb round-trip verification
py tools/blender_skills/blender-core/scripts/run_in_blender.py --empty --tool check_export --require-pass -- --file assets/models/inspector/pravda84_printer.glb --require uv materials
```

Live Blender MCP (`execute_blender_code`) import snippet:

```python
import sys
from pathlib import Path
repo_root = Path(r"<repo_root>")  # e.g. Path.cwd() when launched from MELTDOWN
for p in (
    str(repo_root / "tools"),
    str(repo_root / "tools" / "blender_skills" / "blender-asset-qa" / "scripts"),
):
    if p not in sys.path:
        sys.path.insert(0, p)

import qa_check
from cad_forge_lib import vertex_wear_baker, clay_qc_gate
print(qa_check.run(objects=["ConsoleBody"], profile="game"))
```

> [!IMPORTANT]
> **Sector 84 Precedence Guard:** MELTDOWN project rules always override generic upstream notes inside `tools/blender_skills/`:
> - Use **Jolt analytical collision proxies** (`BoxShape3D` / `CylinderShape3D` / `SphereShape3D`) in Godot — **never** `-col` trimesh collision suffixes or runtime `create_trimesh_collision()` on high-poly CAD.
> - Enforce `gltf/embedded_image_handling=2` (Basis Universal VRAM compression) on every `.glb.import`.
> - Enforce Poly Haven API `nor_gl` (+Y OpenGL normals, NEVER `nor_dx`) + `arm` ORM PBR textures (`tools/polyhaven_forge_mcp/`) modulated by baked `COLOR.rgb` assembly wear.
> - `tools/cad_forge_lib/` belongs to the **Shared Contract** — keep edits additive, minimal, and domain-neutral across `Komrad-Kristianov` and `Komrad-Oleg`.
> - **Companion Toolkits (`komrad-visual-dream-loop`):** Use `tools/procedural_blender_nodes/` (`nodekit` + `39` `NK` groups) for parametric Blender 5.3 Geometry/Shader Node setups (curves, cables, fences, foliage/snow scatter), `tools/anyone3d/` for offline `--local` / existing-GLB portrait heads, `tools/shader_art_coding/` + `tools/godot_skills/` (`shader_check.py`) for `.gdshader` VFX, and `.agent/skills/komrad-visual-dream-loop/SKILL.md` for Nano Banana target + critic visual loops.

---

## 3. Godot 4.7 `SurfaceTool` & `MultiMeshInstance3D` Pattern

Batch every repeated group of `>= 6` identical bolts, rivets, cooling fins, keycaps, or louvers into a single `MultiMeshInstance3D` (`100%` statically typed GDScript, `gdscript/warnings/untyped_declaration=2`):

```gdscript
class_name AtomgradCADKit
extends RefCounted


static func spawn_bolt_ring(
	parent: Node3D,
	ring_name: String,
	bolt_mesh: Mesh,
	bolt_material: Material,
	center: Vector3,
	normal_dir: Vector3,
	radius: float,
	bolt_count: int
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = ring_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bolt_mesh
	mm.instance_count = bolt_count

	var up_axis: Vector3 = normal_dir.normalized()
	var ref_axis: Vector3 = Vector3.RIGHT if absf(up_axis.dot(Vector3.UP)) > 0.9 else Vector3.UP
	var tangent: Vector3 = ref_axis.cross(up_axis).normalized()
	var bitangent: Vector3 = up_axis.cross(tangent).normalized()
	var basis_align: Basis = Basis(tangent, up_axis, bitangent)

	for i: int in range(bolt_count):
		var angle: float = TAU * float(i) / float(bolt_count)
		var radial: Vector3 = (tangent * cos(angle) + bitangent * sin(angle)) * radius
		mm.set_instance_transform(i, Transform3D(basis_align, center + radial))

	mmi.multimesh = mm
	mmi.material_override = bolt_material
	parent.add_child(mmi)
	return mmi


static func build_chamfered_plate_mesh(size: Vector3, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var b: float = minf(bevel, minf(hx, minf(hy, hz)) * 0.45)
	# Front recessed-bevel face (+Z) with crisp normal generation
	var corners: Array[Vector3] = [
		Vector3(-hx + b, -hy + b, hz),
		Vector3(hx - b, -hy + b, hz),
		Vector3(hx - b, hy - b, hz),
		Vector3(-hx + b, hy - b, hz),
	]
	st.set_normal(Vector3.BACK)
	st.add_vertex(corners[0])
	st.add_vertex(corners[1])
	st.add_vertex(corners[2])
	st.add_vertex(corners[0])
	st.add_vertex(corners[2])
	st.add_vertex(corners[3])
	st.generate_tangents()
	return st.commit()
```

---

## 4. BasisU VRAM Compression & Jolt Analytical Proxy Laws

1. **`.glb.import` Basis Universal Law:**
   - Every imported `.glb.import` file MUST set:
     ```ini
     gltf/embedded_image_handling=2
     ```
     (`2` = Basis Universal VRAM compression with shared deduplicated materials).
   - **NEVER** leave `gltf/embedded_image_handling=1` (uncompressed RGBA8) and **NEVER** write runtime CPU texture downscaling loops.
2. **Jolt Physics 3D Analytical Proxy Law (`3d/physics_engine="Jolt Physics"`):**
   - **NEVER** call `create_trimesh_collision()` at runtime on high-poly CAD meshes.
   - Attach cached, shared analytical `BoxShape3D`, `CylinderShape3D`, or `SphereShape3D` collision shapes onto a `StaticBody3D` / `AnimatableBody3D` assigned to the station's exact physics layer (`Layer 2 = ReactorControls`, `Layer 3 = TerminalControls`, `Layer 4 = InspectorDesk`, `Layer 5 = Documents`, `Layer 6 = WorldItems`, `Layer 7 = SatchelSlots`).
   - **NEVER** scale `CollisionShape3D` nodes via `.scale`; adjust the shape's own `size`, `radius`, or `height`.

---

## 5. 1-Asset-Per-Turn Circuit Breaker & Verification Gate

1. Pick **at most ONE** queued item from `res://CAD_BUILD_QUEUE.md` per turn and follow its per-asset *CAD Construction Spec*.
2. Run the **Blender 5.3 Bright-Clay & Geometric QA Gate** before Godot import:
   - Bake `COLOR.rgb` wear attributes (`vertex_wear_baker.py`) and render `<appDataDir>/brain/<conversation-id>/<asset>_clay_qc.png` (`clay_qc_gate.py`). Visually inspect the clay render to verify compound-curved housings, transition collars, and zero stacked primitive boxes.
   - Run `qa_check --require-pass -- --objects <Targets> --profile game` + `check_export --require-pass -- --file <exported.glb> --require uv materials` (`missing_uv=0`, `missing_tan=0`, `doubleSided=0`).
3. Verify `.glb` import (`gltf/embedded_image_handling=2`) and pass the **Headless Zero-Leak Lint Gate** (`0` untyped warnings, `0` ObjectDB/resource/StringName leaks):
   ```powershell
   godot --path . --headless --import --quit
   godot --path . --headless --quit <target_scene.tscn>
   ```
4. Launch live Vulkan/Forward+ QA off-screen (never `--headless` for visual checks, always `--position 10000,10000` and `Input.MOUSE_MODE_VISIBLE` so the user's desktop and cursor are never disrupted):
   ```powershell
   godot --path . --no-focus --windowed --position 10000,10000 --resolution 1920x1080 -- --qa-smoke
   ```
5. Copy `<asset>_clay_qc.png` and every `.png` screenshot from `res://.qa_shots/` into `<appDataDir>/brain/<conversation-id>/` and embed them using **forward slashes** (`C:/...` or `file:///C:/...`) in a `UserFacing: true`, `RequestFeedback: false` Walkthrough Markdown Artifact.
6. Confirm zero floating parts, zero Z-fighting, authentic `#68251a` edge-primer & contact-AO wear, `>= 60 FPS` at native 4K, and mark `[x]` in `res://CAD_BUILD_QUEUE.md`.