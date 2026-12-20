"""Sector 84 Winter Taiga Understory Micro-Ecology Forge (Blender 5.3 CLI).

Run via Blender 5.3 CLI:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/forge_taiga_understory_props.py

Outputs into assets/models/taiga_flora_v1/:
  1. prop_taiga_snow_boulder.glb    (~480-750 tris: sculpted granite + draped rounded snow cap)
  2. prop_taiga_fallen_log.glb      (~600-850 tris: rotted birch/pine deadfall + snow cradle + sedge cards)
  3. prop_taiga_winter_brush.glb    (~320-480 tris: crooked woody twigs + frosted sedge/scrub cards)
  4. prop_taiga_sapling_cluster.glb (~750-1050 tris: 3 young snow-heavy spruces 0.85m/1.45m/2.10m)

Also writes BasisU `.glb.import` sidecars (`gltf/embedded_image_handling=2`), verifies
`missing_uv=0`, `missing_tan=0`, `missing_col=0`, `doubleSided=0`, and renders a headless
Cycles bright-clay 2x2 QC contact sheet via `tools/cad_forge_lib/clay_qc_gate.py`.
"""

from __future__ import annotations

import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

REPO_ROOT: Path = Path(__file__).resolve().parents[1]
TOOLS_DIR: Path = REPO_ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))
if str(REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(REPO_ROOT))

import taiga_botanical_forge as tbf  # noqa: E402
from tools.cad_forge_lib.clay_qc_gate import render_headless_clay_qc  # noqa: E402

OUT_DIR: Path = REPO_ROOT / "assets" / "models" / "taiga_flora_v1"
CLAY_QC_OUT: Path = Path(
    r"C:/Users/olema/.gemini/antigravity/brain/ed5caeb1-19f2-4e2f-b0b2-b8efe61208ac/taiga_understory_clay_qc.png"
)


def _clamp01(v: float) -> float:
    return 0.0 if v < 0.0 else (1.0 if v > 1.0 else v)


def _smoothstep(e0: float, e1: float, x: float) -> float:
    t = _clamp01((x - e0) / max(e1 - e0, 1e-6))
    return t * t * (3.0 - 2.0 * t)


def _pseudo_noise3(p: Vector, seed_off: float) -> float:
    a = math.sin(p.x * 2.71 + p.y * 1.93 + p.z * 3.17 + seed_off)
    b = math.cos(p.x * 5.13 - p.y * 4.21 + p.z * 2.47 - seed_off * 0.7)
    c = math.sin(p.x * 8.31 + p.y * 6.89 - p.z * 5.03 + seed_off * 1.4)
    return a * 0.52 + b * 0.31 + c * 0.17


def _set_linear_color_and_box_uv(
    obj: bpy.types.Object,
    uv_scale: float,
    color_fn,
) -> None:
    """Assign distortion-free box-projected UVMap + linear FLOAT_COLOR COLOR_0 attribute."""
    me = obj.data
    if not me.uv_layers:
        uv_layer = me.uv_layers.new(name="UVMap")
    else:
        uv_layer = me.uv_layers[0]
        uv_layer.name = "UVMap"

    col_attr = me.color_attributes.get("COLOR_0")
    if col_attr is None:
        col_attr = me.color_attributes.new(name="COLOR_0", type="FLOAT_COLOR", domain="CORNER")
    me.color_attributes.active_color = col_attr
    me.color_attributes.render_color_index = list(me.color_attributes).index(col_attr)

    for poly in me.polygons:
        n = poly.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            co = me.vertices[vi].co
            vn = me.vertices[vi].normal
            if az >= ax and az >= ay:
                uv_layer.data[li].uv = (co.x * uv_scale, co.y * uv_scale)
            elif ax >= ay:
                uv_layer.data[li].uv = (co.y * uv_scale, co.z * uv_scale)
            else:
                uv_layer.data[li].uv = (co.x * uv_scale, co.z * uv_scale)
            c = color_fn(co, vn)
            col_attr.data[li].color = (
                _clamp01(c[0]),
                _clamp01(c[1]),
                _clamp01(c[2]),
                _clamp01(c[3]),
            )


def _apply_triangulate_and_smooth(obj: bpy.types.Object) -> None:
    """Ensure clean TriangulateNgons + smooth shading before glTF tangent export."""
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    # Apply any pending modifiers (Subsurf / Decimate)
    for mod in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)

    # Triangulate any n-gons / quads cleanly preserving normals
    tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri.min_vertices = 4
    tri.quad_method = "SHORTEST_DIAGONAL"
    tri.ngon_method = "BEAUTY"
    if hasattr(tri, "keep_custom_normals"):
        tri.keep_custom_normals = True
    bpy.ops.object.modifier_apply(modifier=tri.name)

    me = obj.data
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    me.update()


def _write_glb_import_sidecar(glb_path: Path) -> None:
    """Ensure Basis Universal VRAM compression (gltf/embedded_image_handling=2) on sidecar."""
    imp_path = glb_path.with_suffix(".glb.import")
    if imp_path.exists():
        txt = imp_path.read_text(encoding="utf-8")
        if "gltf/embedded_image_handling=2" in txt:
            return
        lines = []
        replaced = False
        for line in txt.splitlines():
            if line.startswith("gltf/embedded_image_handling="):
                lines.append("gltf/embedded_image_handling=2")
                replaced = True
            else:
                lines.append(line)
        if not replaced:
            lines.append("gltf/embedded_image_handling=2")
        imp_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
        return

    # Minimal valid Godot 4.7 GLB import sidecar (Godot will populate remap/uid cleanly on --import)
    sidecar = (
        '[remap]\n\n'
        'importer="scene"\n'
        'importer_version=1\n'
        'type="PackedScene"\n\n'
        '[deps]\n\n'
        f'source_file="res://assets/models/taiga_flora_v1/{glb_path.name}"\n\n'
        '[params]\n\n'
        'nodes/root_type=""\n'
        'nodes/root_name=""\n'
        'nodes/root_script=null\n'
        'array_mesh/deduplicate_surfaces=true\n'
        'nodes/apply_root_scale=true\n'
        'nodes/root_scale=1.0\n'
        'meshes/ensure_tangents=true\n'
        'meshes/generate_lods=true\n'
        'meshes/create_shadow_meshes=true\n'
        'meshes/light_baking=1\n'
        'meshes/force_disable_compression=false\n'
        'gltf/naming_version=2\n'
        'gltf/embedded_image_handling=2\n'
        'gltf/texture_map_mode=1\n'
    )
    imp_path.write_text(sidecar, encoding="utf-8")


# =============================================================================
# 1. prop_taiga_snow_boulder (angular granite + draped rounded snow cap)
# =============================================================================

def build_snow_boulder(
    col: bpy.types.Collection,
    mat_rock: bpy.types.Material,
    mat_snow: bpy.types.Material,
    seed: int = 198421,
) -> list[bpy.types.Object]:
    rng = random.Random(seed)
    # --- Granite body (angular glacial cleavage planes + organic Sub-D + ridged displacement) ---
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    me_rock = bpy.data.meshes.new("SnowBoulder_Rock_Granite")
    bm.to_mesh(me_rock)
    bm.free()

    rock_obj = bpy.data.objects.new("SnowBoulder_Rock_Granite", me_rock)
    col.objects.link(rock_obj)

    sub = rock_obj.modifiers.new("SubD", "SUBSURF")
    sub.levels = 1
    sub.render_levels = 1
    bpy.context.view_layer.objects.active = rock_obj
    rock_obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=sub.name)

    planes = [
        (Vector((0.18, 0.14, 0.97)).normalized(), 0.44, 0.88),
        (Vector((0.88, 0.28, 0.36)).normalized(), 0.46, 0.86),
        (Vector((-0.80, 0.44, 0.34)).normalized(), 0.48, 0.84),
        (Vector((0.26, -0.89, 0.32)).normalized(), 0.44, 0.84),
        (Vector((-0.30, 0.85, 0.38)).normalized(), 0.48, 0.80),
        (Vector((-0.56, -0.54, 0.62)).normalized(), 0.50, 0.78),
        (Vector((0.62, -0.42, 0.66)).normalized(), 0.52, 0.78),
    ]
    scale_v = Vector((1.12, 0.88, 0.84))
    phase = rng.uniform(0.0, 6.28)
    for v in rock_obj.data.vertices:
        p = v.co.copy()
        for n, d, st in planes:
            proj = p.dot(n)
            if proj > d:
                p -= n * ((proj - d) * st)
        frac = abs(_pseudo_noise3(p * 1.35, phase))
        p *= (0.88 + 0.22 * frac)
        p.x *= scale_v.x
        p.y *= scale_v.y
        p.z = p.z * scale_v.z + 0.34
        if p.z < -0.22:
            p.z = -0.22 + (p.z + 0.22) * 0.12
        v.co = p
    rock_obj.data.update()

    # Decimate cleanly to ~300-420 tris
    dec = rock_obj.modifiers.new("Decimate", "DECIMATE")
    dec.ratio = 0.54
    bpy.ops.object.modifier_apply(modifier=dec.name)
    _apply_triangulate_and_smooth(rock_obj)
    rock_obj.data.materials.append(mat_rock)

    def rock_col(co: Vector, vn: Vector) -> tuple[float, float, float, float]:
        ao = _clamp01(0.42 + 0.42 * _smoothstep(-0.14, 0.55, co.z) + 0.16 * max(vn.z, 0.0))
        return (0.0, 0.0, 0.5, ao)

    _set_linear_color_and_box_uv(rock_obj, 0.55, rock_col)

    # --- Asymmetric sculpted snow pillow draped tightly into top/leeward granite slope ---
    bm_s = bmesh.new()
    bmesh.ops.create_icosphere(bm_s, subdivisions=2, radius=1.0)
    me_snow = bpy.data.meshes.new("SnowBoulder_SnowCap")
    bm_s.to_mesh(me_snow)
    bm_s.free()

    snow_obj = bpy.data.objects.new("SnowBoulder_SnowCap", me_snow)
    col.objects.link(snow_obj)

    for v in snow_obj.data.vertices:
        p = v.co.copy()
        # Offset snow pillow onto the top/leeward crest so craggy dark rock faces remain boldly exposed!
        if p.z >= -0.05:
            pz_norm = _clamp01((p.z + 0.05) / 1.05)
            puff = 1.0 + 0.14 * _pseudo_noise3(p * 1.85, phase + 2.1)
            px = p.x * 0.72 * puff - 0.14
            py = p.y * 0.58 * puff + 0.06
            # Taper height smoothly toward front/east exposed rock face
            slope_drop = 0.14 * max(0.0, p.x) - 0.10 * max(0.0, -p.x)
            r_xy = math.sqrt((p.x / 0.92) ** 2 + (p.y / 0.88) ** 2)
            pz = 0.56 + pz_norm * 0.22 - slope_drop - _smoothstep(0.45, 1.02, r_xy) * 0.22
            p = Vector((px, py, pz))
        else:
            # Tuck underside deeply inside the granite volume (zero overhanging bun waist!)
            p = Vector((p.x * 0.48 - 0.14, p.y * 0.38 + 0.06, 0.34))
        v.co = p
    snow_obj.data.update()

    sub_s = snow_obj.modifiers.new("SubD", "SUBSURF")
    sub_s.levels = 1
    sub_s.render_levels = 1
    bpy.context.view_layer.objects.active = snow_obj
    bpy.ops.object.select_all(action="DESELECT")
    snow_obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=sub_s.name)

    dec_s = snow_obj.modifiers.new("Decimate", "DECIMATE")
    dec_s.ratio = 0.28
    bpy.ops.object.modifier_apply(modifier=dec_s.name)
    _apply_triangulate_and_smooth(snow_obj)
    snow_obj.data.materials.append(mat_snow)

    def snow_col(co: Vector, vn: Vector) -> tuple[float, float, float, float]:
        ao = _clamp01(0.76 + 0.24 * max(vn.z, 0.0))
        return (0.0, 0.0, 0.5, ao)

    _set_linear_color_and_box_uv(snow_obj, 0.48, snow_col)

    return [rock_obj, snow_obj]


# =============================================================================
# 2. prop_taiga_fallen_log (~2.8m rotted deadfall + snow cradle + sedge tufts)
# =============================================================================

def build_fallen_log(
    col: bpy.types.Collection,
    mat_log: bpy.types.Material,
    mat_snow: bpy.types.Material,
    mat_fol: bpy.types.Material,
    seed: int = 198422,
) -> list[bpy.types.Object]:
    rng = random.Random(seed)
    bark_b = tbf.TreeMeshBuilder("FallenLog_Bark_Log", mat_log)
    fol_b = tbf.TreeMeshBuilder("FallenLog_Foliage", mat_fol)

    x_levels = [-1.42, -1.10, -0.72, -0.32, 0.12, 0.56, 0.98, 1.38]
    ring_segs = 14
    rings: list[list[int]] = []

    def log_center(x: float) -> Vector:
        t = _clamp01((x + 1.42) / 2.80)
        y = 0.16 * math.sin(t * math.pi * 1.25) - 0.05 * t
        # Half-sunk into snow: settles cleanly from z=0.19m down to z=0.10m (bottom below -0.10m)
        z = 0.19 * (1.0 - t) + 0.10 * t + 0.04 * math.sin(t * math.pi)
        return Vector((x, y, z))

    for xi, x in enumerate(x_levels):
        t = _clamp01((x + 1.42) / 2.80)
        c = log_center(x)
        r_base = 0.23 * ((1.0 - t * 0.42)) + 0.025 * math.sin(t * math.pi * 2.4)
        ring: list[int] = []
        for s in range(ring_segs + 1):
            u_f = s / ring_segs
            a = u_f * 2.0 * math.pi
            # Organic rot grooves & flattened bottom settled in drift
            rot_g = 0.016 * math.sin(a * 5.0 + x * 2.4) + 0.010 * math.cos(a * 3.0 - x * 3.2)
            r = r_base + rot_g
            x_jit = rng.uniform(-0.08, 0.12) if (xi == 0 or xi == len(x_levels) - 1) else 0.0
            y_p = c.y + math.cos(a) * r
            z_p = c.z + math.sin(a) * r
            if z_p < -0.10:
                z_p = -0.10 + (z_p + 0.10) * 0.25
            ao_v = _clamp01(0.30 + 0.62 * (0.5 + 0.5 * math.sin(a)))
            ring.append(bark_b.add_vert(Vector((c.x + x_jit, y_p, z_p)), (u_f * 1.8, (x + 1.42) * 0.65), (0.0, 0.0, 0.5, ao_v)))
        rings.append(ring)

    for ri in range(len(rings) - 1):
        r0, r1 = rings[ri], rings[ri + 1]
        for s in range(ring_segs):
            bark_b.add_quad(r0[s], r0[s + 1], r1[s + 1], r1[s])

    # Recessed hollow/rotted caps at both splintered ends
    c_end = log_center(x_levels[-1]) + Vector((-0.09, 0.0, 0.0))
    idx_end = bark_b.add_vert(c_end, (0.5, 0.5), (0.0, 0.0, 0.5, 0.26))
    for s in range(ring_segs):
        bark_b.add_tri(rings[-1][s], rings[-1][s + 1], idx_end)

    c_start = log_center(x_levels[0]) + Vector((0.08, 0.0, 0.0))
    idx_start = bark_b.add_vert(c_start, (0.5, 0.5), (0.0, 0.0, 0.5, 0.28))
    for s in range(ring_segs):
        bark_b.add_tri(rings[0][s + 1], rings[0][s], idx_start)

    # 4 snapped woody branch stubs
    stub_specs = [
        (-0.82, 1.0, 0.48, 0.044, 0.016),
        (-0.18, -1.0, 0.36, 0.038, 0.014),
        (0.46, 1.0, 0.42, 0.034, 0.012),
        (0.95, -1.0, 0.30, 0.028, 0.011),
    ]
    for sx, side_y, slen, r0_s, r1_s in stub_specs:
        sc = log_center(sx)
        pts = [
            sc + Vector((0.0, side_y * 0.12, 0.04)),
            sc + Vector((0.09, side_y * (0.12 + slen * 0.48), 0.14 + slen * 0.20)),
            sc + Vector((0.18, side_y * (0.12 + slen * 0.85), 0.22 + slen * 0.34)),
        ]
        tbf.add_general_tube(
            bark_b, pts, [r0_s, (r0_s + r1_s) * 0.52, r1_s], 2.0,
            [0.0, 0.0, 0.0], 0.5, [0.42, 0.62, 0.80], sides=5, sway_scale=0.0,
        )

    # 5 subtle frosted sedge / twig cards tucked on the sheltered flanks (Tile (1,1))
    tufts = [(-1.05, 0.28), (-0.42, -0.26), (0.15, 0.27), (0.72, -0.24), (1.16, 0.22)]
    for ti, (tx, ty) in enumerate(tufts):
        tc = log_center(tx)
        orig = Vector((tc.x, tc.y + ty, -0.02))
        az = (math.pi * 0.5 if ty > 0.0 else -math.pi * 0.5) + rng.uniform(-0.45, 0.45)
        fwd = Vector((math.cos(az) * 0.48, math.sin(az) * 0.48, 0.88)).normalized()
        tbf.add_cambered_bough_card(
            fol_b, orig, fwd, rng.uniform(0.46, 0.68), rng.uniform(0.48, 0.72),
            0.09, 0.05, rng.uniform(-0.35, 0.35), 1.4,
            0.0, 0.55, rng.random(), 0.42, 0.90, long_segs=1,
            flip_u=(ti % 2 == 1), tile=(1, 1), sway_scale=0.22,
        )

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=lambda z: (Vector((0.0, 0.0, 0.0)), _clamp01(z / 0.8)))

    # --- Soft sculpted snow drift cradle hugging lower flanks & top crest ---
    bm_d = bmesh.new()
    u_segs, v_segs = 14, 9
    grid: list[list[bmesh.types.BMVert]] = []
    for iu in range(u_segs + 1):
        fu = iu / u_segs
        x = -1.32 + fu * 2.64
        c = log_center(x)
        env_x = math.sin(math.pi * fu) ** 0.55
        row: list[bmesh.types.BMVert] = []
        for iv in range(v_segs + 1):
            fv = iv / v_segs
            ang = (fv - 0.5) * 2.0  # -1..+1 across width
            # Asymmetric snow drift pillow tucked over crest and down leeward flank
            w = (0.34 + 0.14 * env_x) * (0.88 + 0.18 * math.sin(fu * 7.5))
            y = c.y + ang * w + 0.05
            crest_h = 0.23 * ((1.0 - fu * 0.32)) * env_x
            sk = max(0.0, 1.0 - ang * ang)
            # Soft lip curling deeply down into snow floor at |ang| -> 1 so zero flat skirt shows
            z = c.z + crest_h * (sk ** 0.78) + 0.045 * math.sin(fu * 8.5 + ang * 2.5) * sk - (abs(ang) ** 1.75) * 0.34
            if z < -0.14:
                z = -0.14
            row.append(bm_d.verts.new((x, y, z)))
        grid.append(row)
    for iu in range(u_segs):
        for iv in range(v_segs):
            v00 = grid[iu][iv]
            v10 = grid[iu + 1][iv]
            v11 = grid[iu + 1][iv + 1]
            v01 = grid[iu][iv + 1]
            bm_d.faces.new((v00, v10, v11, v01))
    me_drift = bpy.data.meshes.new("FallenLog_SnowDrift")
    bm_d.to_mesh(me_drift)
    bm_d.free()
    drift_obj = bpy.data.objects.new("FallenLog_SnowDrift", me_drift)
    col.objects.link(drift_obj)

    for ob in (bark_obj, fol_obj, drift_obj):
        _apply_triangulate_and_smooth(ob)

    drift_obj.data.materials.append(mat_snow)
    _set_linear_color_and_box_uv(
        drift_obj, 0.55, lambda co, vn: (0.0, 0.0, 0.5, _clamp01(0.74 + 0.26 * max(vn.z, 0.0)))
    )
    return [bark_obj, drift_obj, fol_obj]


# =============================================================================
# 3. prop_taiga_winter_brush (crooked woody twigs + dry rust sedge/scrub cards)
# =============================================================================

def build_winter_brush(
    col: bpy.types.Collection,
    mat_twig: bpy.types.Material,
    mat_fol: bpy.types.Material,
    seed: int = 198423,
) -> list[bpy.types.Object]:
    rng = random.Random(seed)
    h_ref = 1.25
    bark_b = tbf.TreeMeshBuilder("WinterBrush_Bark_Twig", mat_twig)
    fol_b = tbf.TreeMeshBuilder("WinterBrush_Foliage", mat_fol)

    # 8 crooked forked woody stems rising 0.45..1.20m out of snow (zero sway at z <= 0!)
    n_stems = 8
    for si in range(n_stems):
        az = si * (2.0 * math.pi / n_stems) + rng.uniform(-0.32, 0.32)
        slen = rng.uniform(0.55, 1.18)
        lean = rng.uniform(0.32, 0.72)
        phase = rng.random()
        r_off = rng.uniform(0.03, 0.14)
        p0 = Vector((math.cos(az) * r_off, math.sin(az) * r_off, -0.08))
        p1 = p0 + Vector((math.cos(az) * slen * lean * 0.42, math.sin(az) * slen * lean * 0.42, slen * 0.48))
        p2 = p1 + Vector((math.cos(az + rng.uniform(-0.3, 0.3)) * slen * lean * 0.48, math.sin(az + rng.uniform(-0.3, 0.3)) * slen * lean * 0.48, slen * 0.44))
        tbf.add_general_tube(
            bark_b, [p0, p1, p2], [0.015, 0.009, 0.003], h_ref,
            [0.0, 0.42, 0.88], phase, [0.34, 0.62, 0.88], sides=4, sway_scale=0.65,
        )
        # Small lateral fork on taller stems
        if si % 2 == 0:
            faz = az + rng.uniform(0.55, 1.05) * (1.0 if si % 4 == 0 else -1.0)
            flen = slen * rng.uniform(0.36, 0.52)
            fp1 = p1 + Vector((math.cos(faz) * flen, math.sin(faz) * flen, flen * rng.uniform(0.32, 0.68)))
            tbf.add_general_tube(
                bark_b, [p1, fp1], [0.008, 0.0025], h_ref,
                [0.42, 0.88], phase, [0.58, 0.86], sides=3, sway_scale=0.65,
            )

    # 18 intersecting cambered cards: Tile (1,1) alder/sedge + Tile (0,1) bare frosted birch twigs
    n_cards = 18
    for ci in range(n_cards):
        is_inner = ci < 8
        use_twig_tile = (ci % 3 == 0)
        tile = (0, 1) if use_twig_tile else (1, 1)
        az = ci * 2.39996 + rng.uniform(-0.20, 0.20)
        r_off = rng.uniform(0.02, 0.16) if is_inner else rng.uniform(0.14, 0.36)
        orig = Vector((math.cos(az) * r_off, math.sin(az) * r_off, -0.05))
        pitch = rng.uniform(0.62, 0.90) if is_inner else rng.uniform(0.24, 0.58)
        horiz = math.sqrt(max(0.04, 1.0 - pitch * pitch))
        fwd = Vector((math.cos(az) * horiz, math.sin(az) * horiz, pitch)).normalized()
        c_len = rng.uniform(0.68, 1.18) if is_inner else rng.uniform(0.52, 0.92)
        c_w = c_len * rng.uniform(0.76, 1.08)
        tbf.add_cambered_bough_card(
            fol_b, orig, fwd, c_len, c_w, c_w * 0.12, c_len * 0.09,
            rng.uniform(-0.48, 0.48), h_ref,
            0.0, 0.88, rng.random(),
            0.36 if is_inner else 0.48, 0.94,
            long_segs=1, flip_u=(ci % 2 == 1), tile=tile, sway_scale=0.65,
        )

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=lambda z: (Vector((0.0, 0.0, 0.0)), _clamp01(z / h_ref)))
    for ob in (bark_obj, fol_obj):
        _apply_triangulate_and_smooth(ob)
    return [bark_obj, fol_obj]


# =============================================================================
# 4. prop_taiga_sapling_cluster (3 young snow-heavy spruces: 0.85m, 1.45m, 2.10m)
# =============================================================================

def build_sapling_cluster(
    col: bpy.types.Collection,
    mat_bark: bpy.types.Material,
    mat_fol: bpy.types.Material,
    seed: int = 198424,
) -> list[bpy.types.Object]:
    rng = random.Random(seed)
    bark_b = tbf.TreeMeshBuilder("SaplingCluster_Bark_Pine", mat_bark)
    fol_b = tbf.TreeMeshBuilder("SaplingCluster_Foliage", mat_fol)

    # 3 staggered young spruces bridging floor -> tall canopy (0.85m..2.10m)
    sap_specs = [
        # (offset_x, offset_y, height, base_rad, lean_x, lean_y, whorls)
        (0.00, 0.00, 2.10, 0.044, 0.06, 0.03, 9),
        (-0.56, 0.34, 1.45, 0.034, -0.07, 0.05, 7),
        (0.48, -0.36, 0.85, 0.025, 0.05, -0.04, 5),
    ]

    for si, (ox, oy, h, r0, lx, ly, n_whorls) in enumerate(sap_specs):
        base_off = Vector((ox, oy, 0.0))

        def sp_spine(z: float, _o=base_off, _h=h, _lx=lx, _ly=ly) -> Vector:
            t = _clamp01(z / _h)
            return _o + Vector((_lx * math.sin(t * math.pi * 1.15), _ly * (t ** 1.4), z))

        z_levels = [-0.14, 0.0, h * 0.25, h * 0.55, h * 0.82, h]
        tbf.add_curved_trunk_with_buttresses(
            bark_b, h, base_radius=r0, tip_radius=0.008, flare_height=h * 0.22, flare_amp=r0 * 0.55,
            spine_fn=sp_spine, z_levels=z_levels, ring_segs=6, rng=rng, u_tiles=1.0, v_scale=0.9,
            sway_scale=0.55,
        )

        z_min_c = h * 0.16
        z_max_c = h * 0.94
        for wi in range(n_whorls):
            wt = wi / max(n_whorls - 1, 1)
            bz = z_min_c + (z_max_c - z_min_c) * (wt ** 0.92)
            r_env = (h * 0.38) * ((1.0 - wt) ** 0.80) + 0.12
            n_br = 5 if wt < 0.55 else 4
            whorl_az = (wi * 2.39996) + si * 1.1 + rng.uniform(-0.22, 0.22)
            for bi in range(n_br):
                b_az = whorl_az + (2.0 * math.pi * bi / n_br) + rng.uniform(-0.22, 0.22)
                b_len = r_env * rng.uniform(0.84, 1.16)
                b_phase = rng.random()
                sag = 0.07 * (1.0 - wt) + 0.02
                upturn = 0.09 * (1.0 - wt) + 0.03
                droop = -0.14 * (1.0 - wt) + 0.16 * (wt ** 1.2)
                b_root = sp_spine(bz) + Vector((math.cos(b_az), math.sin(b_az), 0.0)) * 0.018
                p0 = tbf.eval_branch_curve(b_root, b_az, b_len, 0.04, sag, upturn, droop)
                p1 = tbf.eval_branch_curve(b_root, b_az, b_len, 1.04, sag, upturn, droop)
                c_len = max(0.20, (p1 - p0).length)
                c_w = c_len * rng.uniform(1.02, 1.24)
                tbf.add_curved_bough_card(
                    fol_b, b_root, b_az, b_len, 0.04, 1.04, sag, upturn, droop,
                    c_w, c_w * 0.14, rng.uniform(-0.24, 0.24), h, b_phase,
                    0.38 + 0.18 * wt, 0.90 + 0.10 * wt,
                    long_segs=1, z_offset=0.012, flip_u=(bi % 2 == 1), tile=(0, 0),
                    sway_scale=0.55,
                )

        # Compact spire leader tuft
        apex_b = sp_spine(h * 0.86)
        for ai in range(2):
            a_az = ai * math.pi + si * 0.6
            a_fwd = Vector((math.cos(a_az) * 0.22, math.sin(a_az) * 0.22, 0.97)).normalized()
            tbf.add_cambered_bough_card(
                fol_b, apex_b, a_fwd, h * 0.24, h * 0.18, 0.05, 0.02, 0.0, h,
                0.0, 0.85, rng.random(), 0.72, 1.0, long_segs=1, flip_u=(ai == 1), tile=(0, 0),
                sway_scale=0.55,
            )

    bark_obj = bark_b.to_object(col)
    fol_obj = fol_b.to_object(col, spherize_spine_fn=lambda z: (Vector((0.0, 0.0, 0.0)), _clamp01(z / 2.10)))
    for ob in (bark_obj, fol_obj):
        _apply_triangulate_and_smooth(ob)
    return [bark_obj, fol_obj]


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    col = bpy.data.collections.new("TaigaUnderstoryProps")
    scene.collection.children.link(col)

    mat_rock = tbf.make_clean_export_material("mat_taiga_rock_granite", (0.34, 0.35, 0.36, 1.0), 0.88)
    mat_snow = tbf.make_clean_export_material("mat_taiga_snow_cap", (0.82, 0.87, 0.93, 1.0), 0.78)
    mat_log = tbf.make_clean_export_material("mat_taiga_bark_log", (0.28, 0.22, 0.17, 1.0), 0.90)
    mat_twig = tbf.make_clean_export_material("mat_taiga_bark_twig", (0.32, 0.26, 0.22, 1.0), 0.90)
    mat_pine = tbf.make_clean_export_material("mat_taiga_bark_pine", (0.24, 0.18, 0.13, 1.0), 0.88)
    mat_fol = tbf.make_clean_export_material("mat_taiga_foliage", (0.14, 0.24, 0.16, 1.0), 0.64)

    specs = [
        ("prop_taiga_snow_boulder", build_snow_boulder(col, mat_rock, mat_snow), (300, 950), Vector((-4.2, 0.0, 0.0))),
        ("prop_taiga_fallen_log", build_fallen_log(col, mat_log, mat_snow, mat_fol), (350, 1050), Vector((-1.2, 0.0, 0.0))),
        ("prop_taiga_winter_brush", build_winter_brush(col, mat_twig, mat_fol), (200, 750), Vector((2.0, 0.0, 0.0))),
        ("prop_taiga_sapling_cluster", build_sapling_cluster(col, mat_pine, mat_fol), (500, 1450), Vector((4.6, 0.0, 0.0))),
    ]

    all_qc_objs: list[bpy.types.Object] = []
    for name, objs, (min_t, max_t), qc_offset in specs:
        glb_path = OUT_DIR / f"{name}.glb"
        tbf.export_selected_glb(objs, glb_path)
        tbf.verify_glb(glb_path, min_t, max_t)
        _write_glb_import_sidecar(glb_path)
        for o in objs:
            o.location += qc_offset
            all_qc_objs.append(o)

    # Render headless Cycles bright-clay 2x2 macro QC contact sheet of all 4 props lined up
    qc_res = render_headless_clay_qc(
        mesh_objects=all_qc_objs,
        out_png_path=str(CLAY_QC_OUT),
        res=(1600, 1200),
        samples=24,
        bevel_radius=0.004,
        use_gpu=True,
    )
    print(f"[TAIGA-UNDERSTORY] CLAY_QC={qc_res}")


if __name__ == "__main__":
    main()
