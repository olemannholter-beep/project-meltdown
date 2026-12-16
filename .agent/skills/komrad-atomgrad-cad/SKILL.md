---
name: komrad-atomgrad-cad
description: >-
  Canonical 80–140+ part 1984 Soviet RBMK-1000 hard-surface CAD standard for Meltdown is Propaganda v2
  in Godot 4.7 Forward+ and Jolt Physics 3D. Use when authoring Blender MCP .glb assemblies, procedural
  SurfaceTool / MultiMeshInstance3D hex-bolt hardware, riveted Kremlin plaques, BasisU .glb.import
  settings, Jolt analytical collision proxies, or checking off CAD_BUILD_QUEUE.md.
---

# Komrad Atomgrad CAD — 1984 RBMK-1000 Hard-Surface Standard

> **Binding Benchmark:** Every hero assembly, reactor console, CRT chassis, printer, bulkhead, and desk prop in **Meltdown is Propaganda v2** MUST achieve **80–140+ distinct mechanical parts** with crisp `0.002m–0.004m` bevels, `WeightedNormal` shading, recessed seams, and rich PBR surface contrast. Bare `BoxMesh` or `CylinderMesh` greyboxes are strictly forbidden.

---

## 1. Mandatory 4-Tier Mechanical Anatomy (80–140+ Parts)

Every hero asset—whether forged in **Blender MCP** (`assets/models/{reactor,terminal,inspector,shared}/*.glb`) or built procedurally in Godot 4.7 (`SurfaceTool` + `MultiMeshInstance3D`)—MUST include all 4 physical tiers:

| Tier | Engineering Layer | Required Geometric Details |
| :--- | :--- | :--- |
| **Tier 1** | **Cast / Welded Structural Mass** | Chamfered housings, stepped steel plinths, external stiffening ribs, 45° corner gussets, and `0.003m–0.006m` recessed panel seam reveals. Never a single unchamfered box or cylinder. |
| **Tier 2** | **Mechanical Sub-Assemblies** | Bolted inspection hatches, cooling fin stacks, knurled Bakelite collars, hinged Plexiglas `AZ-5` safety covers, spoked rotary valve wheels, angled console ledges, and stamped louvered vents. |
| **Tier 3** | **Plumbing, Conduits & Busbars** | Braided cables, copper busbars on ribbed ceramic standoffs, coiled brass pressure pigtails, and coolant pipes—every pipe/conduit MUST terminate in a bolted circular collar flange or U-bolt saddle. |
| **Tier 4** | **Fasteners, Gauges & Stamped Plaques** | `MultiMeshInstance3D` hex-bolt rings (`>= 6` repeated fasteners batched in one `MultiMesh`), recessed cylindrical analog gauges, jeweled indicator bezels, and riveted metal plaques in **`Kremlin`** font. |

### Flush Backing-Plate & Zero Floating `Label3D` Law
- `Label3D` text must **NEVER** float in mid-air or clip into panel faces.
- Every label MUST sit `0.002m` proud of an explicit stamped aluminum/enamel backing plate (`res://assets/fonts/kremlin.ttf` for plaques, `VT323` for Nixie/CRT readouts, `Courier Prime` for paper/stamps) flanked by corner rivets and backed by a physical collider.

---

## 2. Blender MCP Hard-Surface Forge Workflow (`blender` MCP)

Use the `blender` MCP server (`execute_blender_code`, `get_scene_info`, `look`) to build hero `.glb` assemblies inside the caller's authorized domain folder (`assets/models/reactor/`, `assets/models/terminal/`, `assets/models/inspector/`, or `assets/models/shared/`):

1. **Units & Orientation:** Build in metric meters (`1 Blender unit = 1 Godot meter`), `Z`-up converted to Godot `-Z` forward on glTF export (`export_yup=True`), with origin grounded cleanly on the mounting base (`Y = 0.0` at floor or desk contact).
2. **Bevels & Weighted Normals:**
   - Apply `BEVEL` modifier (`width = 0.0025`, `segments = 2`, `limit_method = 'ANGLE'`) followed by `WEIGHTED_NORMAL` (`keep_sharp = True`) on every machined metal and Bakelite piece.
   - Mark hard creases sharp so smooth-shaded cylinders and chamfered cabinets catch crisp Forward+ specular highlights without pillow shading.
3. **Named Material Slots (Sector 84 Palette):**
   - `mat_bakelite_black` (`#141414`, roughness `0.28`)
   - `mat_soviet_green` (`#23332b`, metallic `0.15`, roughness `0.52`)
   - `mat_soviet_accent` (`#364940`, metallic `0.20`, roughness `0.48`)
   - `mat_hazard_yellow` (`#ffb000`, roughness `0.45`)
   - `mat_alarm_red` (`#ff2a2a`, roughness `0.35`)
   - `mat_aged_paper` (`#e6dec3`, roughness `0.85`)
   - `mat_cast_iron` / `mat_machined_brass` / `mat_copper_bus`
4. **Viewport Inspection Before Export:** Call `look` from oblique and close-up angles in Blender to confirm zero Z-fighting, zero floating screws, and crisp silhouettes before exporting `.glb`.

---

## 2B. Organic & Architectural Room Overhaul Benchmark (Blender 5.3 CLI)

Match the density of Floor 1 Lobby, Floor 3 K.O.M.R.A.D.-84 Server Room, and Floor 2 Control Room A whenever overhauling full rooms or exterior landmarks:

1. **Dual-Layer Organic + Industrial Modeling:** Pair monumental structural kits (ribbed arch columns, coffered ceilings, overhead gantry cranes, mezzanine catwalks) with organic lived-in props (potted fiddle-leaf figs/ferns/rubber plants, slatted leather seating, draped jackets on wheeled chairs, brass samovars, briefing tables, catenary cable bundles).
2. **Blender 5.3 CLI Export Gate:** Run headless Blender (`blender.exe --background --python-exit-code 1 --python <script>.py`) with a `TriangulateNgons` modifier (`min_vertices = 5`, `keep_custom_normals = True`) evaluated before applying modifiers, and assert `missing_uv = 0`, `missing_tan = 0`, and `doubleSided = 0` on every exported `.glb`.
3. **Human & Animal Scope Boundary:** Do NOT attempt realistic humans or animals from procedural Blender primitives; use dedicated external/Meshy `.glb` assets imported through BasisU (`=2`) instead.
4. **Sloped `MultiMeshInstance3D` Transform Invariant:** When batching angled stairs, stringers, or railings, always scale locally via `b.scaled_local(size)` — NEVER `b.scaled(size)`, which shears non-axis-aligned geometry.
5. **Plaque Font Glyph Guard (`kremlin.ttf`):** `res://assets/fonts/kremlin.ttf` lacks `•`, `/`, and `&` glyphs — always use `-` on stamped metal plaques.

---

## 3. Godot 4.7 `SurfaceTool` & `MultiMeshInstance3D` Pattern

Batch every repeated group of `>= 6` identical bolts, rivets, cooling fins, or louvers into a single `MultiMeshInstance3D` (`100%` statically typed GDScript):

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
   - Attach cached, shared analytical `BoxShape3D`, `CylinderShape3D`, or `SphereShape3D` collision shapes onto a `StaticBody3D` assigned to the station's exact physics layer (`Layer 2 = ReactorControls`, `Layer 3 = TerminalControls`, `Layer 4 = InspectorDesk`, `Layer 5 = Documents`).
   - **NEVER** scale `CollisionShape3D` nodes via `.scale`; adjust the shape's own `size`, `radius`, or `height`.

---

## 5. 1-Asset-Per-Turn Circuit Breaker & Verification Gate

1. Pick **at most ONE** queued item from `res://CAD_BUILD_QUEUE.md` per turn.
2. Verify `.glb` import with zero warnings via `Godot_v4.7.2-stable_win64_console.exe --path . --headless --import --quit`.
3. Launch live Vulkan/Forward+ QA (never `--headless` for visual checks):
   ```powershell
   godot --path . --no-focus --windowed --resolution 1920x1080 -- --qa-smoke
   ```
4. Inspect every `.png` screenshot in `res://.qa_shots/` (copying into `<appDataDir>/brain/<conversation-id>/` and embedding with forward slashes in a `UserFacing: true` Walkthrough artifact).
5. Confirm zero floating parts, zero Z-fighting, crisp bevel speculars, `>= 60 FPS`, and mark `[x]` in `res://CAD_BUILD_QUEUE.md`.
