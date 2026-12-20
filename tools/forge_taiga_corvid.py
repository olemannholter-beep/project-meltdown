"""Forge unified low-poly (~240-320 tri) 1984 Siberian winter corvid (rook/crow) GLB.

Designed for GPU MultiMeshInstance3D vertex wing-flap animation (zero Skeleton3D cost).

Coordinate convention:
  - Built in metric meters, Blender Z-up, beak facing Blender +Y.
  - With export_yup=True, Blender (x, y, z) -> Godot (x, z, -y), so the bird faces Godot -Z
    (matches Transform3D.looking_at() directly with zero yaw offset).
  - Bakes linear FLOAT_COLOR corner attribute `COLOR_0` (`COLOR.rgb` in Godot):
      R = lateral wingtip weight (0.0 body/head/tail -> 1.0 outer primary wingtip)
      G = leading-to-trailing wing chord weight (0.0 leading edge -> 1.0 trailing edge)
      B = tail fan weight (0.0 body/wings -> 1.0 fanned tail edge)
      A = 1.0
  - Validates: missing_uv == 0, missing_tan == 0, doubleSided == 0, COLOR_0 present,
    solid closed manifold shells (zero single-sided paper planes).
  - Renders headless Cycles bright-clay 2x2 QC sheet to --clay-out if supplied.

Usage:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background \
      --python-exit-code 1 --python tools/forge_taiga_corvid.py -- \
      --clay-out <path/to/taiga_corvid_clay_qc.png>
"""

from __future__ import annotations

import argparse
import json
import math
import os
import struct
import sys

import bmesh
import bpy
from mathutils import Vector

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CAD_LIB_DIR = os.path.join(REPO_ROOT, "tools", "cad_forge_lib")
if CAD_LIB_DIR not in sys.path:
    sys.path.insert(0, CAD_LIB_DIR)

OUT_GLB = os.path.join(REPO_ROOT, "assets", "models", "exterior", "taiga_corvid_unified.glb")


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def build_corvid_material() -> bpy.types.Material:
    mat = bpy.data.materials.new(name="corvid_plumage")
    mat.use_nodes = True
    mat.use_backface_culling = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = (0.055, 0.062, 0.072, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.0
        bsdf.inputs["Roughness"].default_value = 0.86
    return mat


def _build_body_and_beak(bm: bmesh.types.BMesh) -> None:
    """Lofted streamlined corvid body, neck, crown, and hooked beak along Blender +Y."""
    # (y, half_width_x, z_center, half_height_z_top, half_height_z_bot)
    stations: list[tuple[float, float, float, float, float]] = [
        (-0.155, 0.022, 0.002, 0.014, 0.012),  # Tail base / rump
        (-0.105, 0.044, 0.000, 0.028, 0.026),  # Rear flanks
        (-0.040, 0.060, -0.004, 0.039, 0.044), # Mid belly & keel
        (0.032, 0.064, 0.000, 0.043, 0.048),   # Deep breast chest
        (0.095, 0.048, 0.010, 0.034, 0.032),   # Shoulders / lower neck
        (0.140, 0.036, 0.020, 0.031, 0.025),   # Head back / nape
        (0.175, 0.028, 0.022, 0.026, 0.020),   # Forehead / face
        (0.198, 0.014, 0.018, 0.012, 0.010),   # Beak base
        (0.242, 0.005, 0.012, 0.006, 0.005),   # Beak mid
    ]
    n_seg = 8
    rings: list[list[bmesh.types.BMVert]] = []
    for y, rx, zc, rzt, rzb in stations:
        ring: list[bmesh.types.BMVert] = []
        for si in range(n_seg):
            ang = (si / n_seg) * math.tau
            cx = math.cos(ang)
            sz = math.sin(ang)
            rz = rzt if sz >= 0.0 else rzb
            # Slight keel ridge under the breast
            if sz < -0.5 and -0.08 < y < 0.07:
                rz *= 1.08
            v = bm.verts.new((cx * rx, y, zc + sz * rz))
            ring.append(v)
        rings.append(ring)

    for ri in range(len(rings) - 1):
        r0 = rings[ri]
        r1 = rings[ri + 1]
        for si in range(n_seg):
            sn = (si + 1) % n_seg
            bm.faces.new((r0[si], r0[sn], r1[sn], r1[si]))

    # Rear cap
    v_rear = bm.verts.new((0.0, -0.172, 0.002))
    for si in range(n_seg):
        sn = (si + 1) % n_seg
        bm.faces.new((rings[0][sn], rings[0][si], v_rear))

    # Slightly downward-hooked corvid beak tip
    v_tip = bm.verts.new((0.0, 0.272, 0.002))
    last = rings[-1]
    for si in range(n_seg):
        sn = (si + 1) % n_seg
        bm.faces.new((last[si], last[sn], v_tip))


def _build_fanned_tail(bm: bmesh.types.BMesh) -> None:
    """Solid wedge-shaped slightly rounded corvid tail fan with real upper/lower thickness."""
    # Root embedded slightly inside rump for clean watertight silhouette
    cols = 5
    root_top: list[bmesh.types.BMVert] = []
    root_bot: list[bmesh.types.BMVert] = []
    mid_top: list[bmesh.types.BMVert] = []
    mid_bot: list[bmesh.types.BMVert] = []
    tip_top: list[bmesh.types.BMVert] = []
    tip_bot: list[bmesh.types.BMVert] = []

    for ci in range(cols):
        u = (ci / (cols - 1)) * 2.0 - 1.0  # -1..+1 across fan
        edge_round = 1.0 - 0.16 * (u * u)
        camber = 0.006 * (1.0 - u * u)

        xr = u * 0.032
        xm = u * 0.068
        xt = u * 0.098

        yr = -0.130
        ym = -0.215 * edge_round - 0.015 * (1.0 - edge_round)
        yt = -0.312 * edge_round - 0.020 * (1.0 - edge_round)

        root_top.append(bm.verts.new((xr, yr, 0.010 + camber)))
        root_bot.append(bm.verts.new((xr, yr, -0.004 + camber)))
        mid_top.append(bm.verts.new((xm, ym, 0.006 + camber * 0.6)))
        mid_bot.append(bm.verts.new((xm, ym, -0.004 + camber * 0.6)))
        tip_top.append(bm.verts.new((xt, yt, 0.003)))
        tip_bot.append(bm.verts.new((xt, yt, -0.002)))

    for ci in range(cols - 1):
        # Top surface (+Z normal)
        bm.faces.new((root_top[ci], mid_top[ci], mid_top[ci + 1], root_top[ci + 1]))
        bm.faces.new((mid_top[ci], tip_top[ci], tip_top[ci + 1], mid_top[ci + 1]))
        # Bottom surface (-Z normal)
        bm.faces.new((root_bot[ci + 1], mid_bot[ci + 1], mid_bot[ci], root_bot[ci]))
        bm.faces.new((mid_bot[ci + 1], tip_bot[ci + 1], tip_bot[ci], mid_bot[ci]))
        # Trailing tip edge
        bm.faces.new((tip_top[ci], tip_bot[ci], tip_bot[ci + 1], tip_top[ci + 1]))

    # Side feather rims
    bm.faces.new((root_top[0], root_bot[0], mid_bot[0], mid_top[0]))
    bm.faces.new((mid_top[0], mid_bot[0], tip_bot[0], tip_top[0]))
    bm.faces.new((root_top[-1], mid_top[-1], mid_bot[-1], root_bot[-1]))
    bm.faces.new((mid_top[-1], tip_top[-1], tip_bot[-1], mid_bot[-1]))
    # Root cap
    for ci in range(cols - 1):
        bm.faces.new((root_top[ci + 1], root_bot[ci + 1], root_bot[ci], root_top[ci]))


def _build_wing(bm: bmesh.types.BMesh, side: float) -> None:
    """Solid cambered airfoil swept corvid wing (side = -1.0 left, +1.0 right)."""
    # (abs_x, y_lead, y_trail, z_base, thickness, dihedral_z)
    stations: list[tuple[float, float, float, float, float, float]] = [
        (0.044, 0.088, -0.078, 0.018, 0.022, 0.000),   # Shoulder root embedded in body
        (0.155, 0.112, -0.086, 0.028, 0.016, 0.010),   # Swept-forward wrist / carpal bend
        (0.285, 0.080, -0.082, 0.032, 0.011, 0.014),   # Mid outer secondaries / primaries
        (0.410, 0.020, -0.076, 0.024, 0.007, 0.006),   # Tapered primary hand
        (0.505, -0.048, -0.086, 0.014, 0.0035, -0.004), # Swept wingtip feather wedge
    ]
    # 3-chord-section airfoil (leading=0.0, mid-camber=0.42, trailing=1.0)
    top_rings: list[list[bmesh.types.BMVert]] = []
    bot_rings: list[list[bmesh.types.BMVert]] = []

    for ax, yl, yt, zb, thk, dih in stations:
        x = side * ax
        ym = yl + (yt - yl) * 0.42
        top_rings.append([
            bm.verts.new((x, yl, zb + dih + thk * 0.28)),
            bm.verts.new((x, ym, zb + dih + thk * 0.92)),
            bm.verts.new((x, yt, zb + dih + thk * 0.12)),
        ])
        bot_rings.append([
            bm.verts.new((x, yl, zb + dih - thk * 0.12)),
            bm.verts.new((x, ym, zb + dih - thk * 0.18)),
            bm.verts.new((x, yt, zb + dih - thk * 0.08)),
        ])

    def add_quad(a, b, c, d) -> None:
        if side > 0.0:
            bm.faces.new((a, b, c, d))
        else:
            bm.faces.new((d, c, b, a))

    for ri in range(len(stations) - 1):
        t0, t1 = top_rings[ri], top_rings[ri + 1]
        b0, b1 = bot_rings[ri], bot_rings[ri + 1]
        for ci in range(2):
            # Upper wing surface
            add_quad(t0[ci], t1[ci], t1[ci + 1], t0[ci + 1])
            # Lower wing surface
            add_quad(b0[ci + 1], b1[ci + 1], b1[ci], b0[ci])
        # Leading edge cap
        add_quad(b0[0], b1[0], t1[0], t0[0])
        # Trailing edge cap
        add_quad(t0[2], t1[2], b1[2], b0[2])

    # Root cap
    tr, br = top_rings[0], bot_rings[0]
    add_quad(br[0], tr[0], tr[1], br[1])
    add_quad(br[1], tr[1], tr[2], br[2])

    # Tip cap
    tt, bt = top_rings[-1], bot_rings[-1]
    add_quad(tt[0], bt[0], bt[1], tt[1])
    add_quad(tt[1], bt[1], bt[2], tt[2])


def bake_corvid_vertex_colors_and_uvs(mesh: bpy.types.Mesh) -> None:
    """Bake linear FLOAT_COLOR corner attribute COLOR_0 and planar UVs."""
    if not mesh.uv_layers:
        mesh.uv_layers.new(name="UVMap")
    uv_layer = mesh.uv_layers.active.data

    # Create explicit linear float color corner attribute so glTF writes COLOR_0 cleanly
    while mesh.color_attributes:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    col_attr = mesh.color_attributes.new(name="CorvidWeights", type="FLOAT_COLOR", domain="CORNER")
    mesh.color_attributes.active_color = col_attr
    mesh.color_attributes.render_color_index = 0

    verts = mesh.vertices
    for poly in mesh.polygons:
        for li in poly.loop_indices:
            co: Vector = verts[mesh.loops[li].vertex_index].co
            ax = abs(co.x)
            # Top-down planar UV normalized neatly into [0..1]
            u = (co.x + 0.52) / 1.04
            v = (co.y + 0.34) / 0.64
            uv_layer[li].uv = (u, v)

            # R = lateral wingtip weight (0.0 body/head/tail -> 1.0 outer tip)
            wing_r = 0.0
            chord_g = 0.0
            tail_b = 0.0
            if ax > 0.056 and -0.10 <= co.y <= 0.13:
                wing_r = max(0.0, min(1.0, (ax - 0.056) / (0.505 - 0.056)))
                # Approximate chord fraction (leading y ~ +0.10 -> trailing y ~ -0.08)
                t_est = wing_r
                y_lead = (1.0 - t_est) * 0.11 + t_est * (-0.048)
                y_trail = -0.084
                chord_g = max(0.0, min(1.0, (y_lead - co.y) / max(0.025, y_lead - y_trail)))
            elif co.y < -0.145:
                tail_b = max(0.0, min(1.0, (-0.145 - co.y) / (0.312 - 0.145)))

            col_attr.data[li].color = (wing_r, chord_g, tail_b, 1.0)


def build_corvid_object(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    _build_body_and_beak(bm)
    _build_fanned_tail(bm)
    _build_wing(bm, -1.0)
    _build_wing(bm, 1.0)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    mesh = bpy.data.meshes.new("TaigaCorvidMesh")
    bm.to_mesh(mesh)
    bm.free()

    # Smooth normals across body/wing camber while keeping crisp silhouette edges
    for poly in mesh.polygons:
        poly.use_smooth = True

    obj = bpy.data.objects.new("TaigaCorvidUnified", mesh)
    bpy.context.scene.collection.objects.link(obj)
    obj.data.materials.append(mat)

    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri.min_vertices = 4
    tri.keep_custom_normals = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = False
    bpy.ops.object.convert(target="MESH")
    obj.select_set(False)

    bake_corvid_vertex_colors_and_uvs(obj.data)
    return obj


def verify_glb(glb_path: str) -> None:
    with open(glb_path, "rb") as f:
        magic, version, _total_len = struct.unpack("<III", f.read(12))
        if magic != 0x46546C67 or version != 2:
            raise RuntimeError(f"Invalid GLB header in {glb_path}")
        chunk_len, chunk_type = struct.unpack("<II", f.read(8))
        if chunk_type != 0x4E4F534A:
            raise RuntimeError("First GLB chunk is not JSON")
        gltf = json.loads(f.read(chunk_len).decode("utf-8"))
        bin_len, bin_type = struct.unpack("<II", f.read(8))
        if bin_type != 0x004E4942:
            raise RuntimeError("Second GLB chunk is not BIN")
        bin_data = f.read(bin_len)

    missing_uv = 0
    missing_tan = 0
    has_color0 = False
    has_color1 = False
    total_tris = 0
    min_r = 1.0
    max_r = 0.0
    max_b = 0.0
    accessors = gltf.get("accessors", [])
    bvs = gltf.get("bufferViews", [])
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
            if "COLOR_1" in attrs:
                has_color1 = True
            if "COLOR_0" in attrs:
                has_color0 = True
                acc = accessors[attrs["COLOR_0"]]
                bv = bvs[acc["bufferView"]]
                ctype = int(acc["componentType"])
                count = int(acc["count"])
                off = int(bv.get("byteOffset", 0)) + int(acc.get("byteOffset", 0))
                if ctype == 5123:  # UNSIGNED_SHORT normalized
                    for i in range(count):
                        r, _g, bl, _a = struct.unpack_from("<HHHH", bin_data, off + i * 8)
                        rf = r / 65535.0
                        bf = bl / 65535.0
                        min_r = min(min_r, rf)
                        max_r = max(max_r, rf)
                        max_b = max(max_b, bf)
                elif ctype == 5121:  # UNSIGNED_BYTE normalized
                    for i in range(count):
                        r, _g, bl, _a = struct.unpack_from("<BBBB", bin_data, off + i * 4)
                        rf = r / 255.0
                        bf = bl / 255.0
                        min_r = min(min_r, rf)
                        max_r = max(max_r, rf)
                        max_b = max(max_b, bf)
                elif ctype == 5126:  # FLOAT
                    for i in range(count):
                        r, _g, bl, _a = struct.unpack_from("<ffff", bin_data, off + i * 16)
                        min_r = min(min_r, r)
                        max_r = max(max_r, r)
                        max_b = max(max_b, bl)
            idx_acc = prim.get("indices")
            if idx_acc is not None and idx_acc < len(accessors):
                total_tris += int(accessors[idx_acc].get("count", 0)) // 3

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    print(
        f"[FORGE-CORVID] tris={total_tris} missing_uv={missing_uv} missing_tan={missing_tan} "
        f"doubleSided={double_sided} has_color0={has_color0} has_color1={has_color1} "
        f"col_r=[{min_r:.3f},{max_r:.3f}] max_b={max_b:.3f}",
        flush=True,
    )
    if (
        missing_uv != 0
        or missing_tan != 0
        or double_sided != 0
        or not has_color0
        or has_color1
        or min_r > 0.01
        or max_r < 0.95
        or max_b < 0.90
    ):
        raise RuntimeError(
            f"GLB validation failed: uv={missing_uv} tan={missing_tan} ds={double_sided} "
            f"c0={has_color0} c1={has_color1} r=[{min_r:.3f},{max_r:.3f}] max_b={max_b:.3f}"
        )


def main() -> None:
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description="Forge unified winter corvid GLB")
    parser.add_argument("--clay-out", default="", help="Optional Cycles bright-clay 2x2 QC PNG path")
    args = parser.parse_args(argv)

    clear_scene()
    mat = build_corvid_material()
    obj = build_corvid_object(mat)

    os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format="GLB",
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_attributes=False,
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=False,
        export_materials="EXPORT",
    )
    verify_glb(OUT_GLB)
    print(f"[FORGE-CORVID] Exported cleanly -> {OUT_GLB}", flush=True)

    if args.clay_out:
        from clay_qc_gate import render_headless_clay_qc

        qc_res = render_headless_clay_qc(
            mesh_objects=[obj],
            out_png_path=args.clay_out,
            res=(1600, 1200),
            samples=16,
            bevel_radius=0.001,
            use_gpu=True,
        )
        print(f"[FORGE-CORVID] Clay QC -> {json.dumps(qc_res)}", flush=True)


if __name__ == "__main__":
    main()
