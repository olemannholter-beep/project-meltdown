"""Blender 5.3 Hard-Surface CAD Forge: RBMK-1000 Schema E ("Elena") Channel Shield Cap.

Builds exact clean quad/tri bmesh topology (zero booleans) for a single mesh
`ElenaShieldCap` with 1 material slot `mat_elena_cast_steel` (`use_backface_culling = True`):
  - 0.246m x 0.246m outer skirt (Z = -0.045..+0.004m)
  - 6mm 45-degree perimeter chamfer (Z = +0.004..+0.010m, top flat 0.234m x 0.234m)
  - 1.2mm recessed stamped square relief border (0.202m x 0.202m inner plateau at Z = +0.010m
    with a 4mm wide x 1.2mm deep groove)
  - Central circular T-bar keyhole socket (r = 0.032m, 32-segment radial density,
    2mm top entry chamfer, depth down to Z = -0.018m) intersected cleanly by the
    orthogonal bayonet locking slot (0.088m x 0.018m, depth Z = -0.018m, internal
    bayonet locking shelf steps at Z = -0.010m on the slot ends).

Output: res://assets/models/reactor_hall/elena_shield_cap.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "elena_shield_cap.glb")
)

# Exact metric dimensions (Blender Z-up; exported with export_yup=True -> Godot Y-up)
HALF_SKIRT = 0.123
HALF_TOP = 0.117
HALF_GRV_OUT = 0.105
HALF_GRV_BOT_OUT = 0.1046
HALF_GRV_BOT_IN = 0.1014
HALF_PLATEAU = 0.101

Z_BOT = -0.045
Z_SKIRT_TOP = 0.004
Z_TOP = 0.010
Z_GRV_BOT = 0.0088
Z_CHAMFER_BOT = 0.008
Z_SHELF = -0.010
Z_SOCKET_BOT = -0.018

R_HOLE = 0.032
R_HOLE_TOP = 0.034
Y_SLOT = 0.009
Y_SLOT_TOP = 0.011
X_SLOT_END = 0.044
X_SLOT_TOP = 0.046
X_SHELF = 0.036

ARC_SEGS = 14  # 14 top + 14 bottom + 4 virtual slot spans = 32 radial segments


def make_material() -> bpy.types.Material:
    mat = bpy.data.materials.new(name="mat_elena_cast_steel")
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (0.18, 0.20, 0.21, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.78
        bsdf.inputs["Roughness"].default_value = 0.44
    return mat


def make_square_8_ring(bm: bmesh.types.BMesh, half: float, z: float) -> list:
    coords = [
        (half, 0.0, z),
        (half, half, z),
        (0.0, half, z),
        (-half, half, z),
        (-half, 0.0, z),
        (-half, -half, z),
        (0.0, -half, z),
        (half, -half, z),
    ]
    return [bm.verts.new(c) for c in coords]


def make_keyhole_loop_coords(
    r: float,
    y_slot: float,
    x_end: float,
    x_shelf: float,
    z: float,
) -> tuple:
    """Returns 42 CCW (x, y, z) coordinates around the keyhole + bayonet slot."""
    theta_s = math.asin(y_slot / r)
    pts = []

    # Top circular arc: indices 0..14 (15 verts, 14 segs)
    for k in range(ARC_SEGS + 1):
        ang = theta_s + (math.pi - 2.0 * theta_s) * (float(k) / float(ARC_SEGS))
        pts.append((r * math.cos(ang), r * math.sin(ang), z))

    # -X slot ear: indices 15..20 (6 verts)
    pts.append((-x_shelf, y_slot, z))
    pts.append((-x_end, y_slot, z))
    pts.append((-x_end, y_slot / 3.0, z))
    pts.append((-x_end, -y_slot / 3.0, z))
    pts.append((-x_end, -y_slot, z))
    pts.append((-x_shelf, -y_slot, z))

    # Bottom circular arc: indices 21..35 (15 verts, 14 segs)
    for k in range(ARC_SEGS + 1):
        ang = (math.pi + theta_s) + (math.pi - 2.0 * theta_s) * (float(k) / float(ARC_SEGS))
        pts.append((r * math.cos(ang), r * math.sin(ang), z))

    # +X slot ear: indices 36..41 (6 verts)
    pts.append((x_shelf, -y_slot, z))
    pts.append((x_end, -y_slot, z))
    pts.append((x_end, -y_slot / 3.0, z))
    pts.append((x_end, y_slot / 3.0, z))
    pts.append((x_end, y_slot, z))
    pts.append((x_shelf, y_slot, z))

    return pts, theta_s


def bridge_rings(bm: bmesh.types.BMesh, outer_ring: list, inner_ring: list, faces_out: list = None) -> None:
    """Connects two equal-length CCW rings with quads.
    Normal points toward +Z if outer_ring is outside inner_ring in XY,
    or inward if outer_ring is at higher Z above inner_ring of equal XY.
    """
    n = len(outer_ring)
    for i in range(n):
        j = (i + 1) % n
        f = bm.faces.new((outer_ring[i], outer_ring[j], inner_ring[j], inner_ring[i]))
        if faces_out is not None:
            faces_out.append(f)


def build_cap_bmesh() -> bmesh.types.BMesh:
    bm = bmesh.new()

    # 1. Exterior square rings (8 verts each, CCW in XY)
    r_bot = make_square_8_ring(bm, HALF_SKIRT, Z_BOT)
    r_skirt_top = make_square_8_ring(bm, HALF_SKIRT, Z_SKIRT_TOP)
    r_top_edge = make_square_8_ring(bm, HALF_TOP, Z_TOP)
    r_grv_out = make_square_8_ring(bm, HALF_GRV_OUT, Z_TOP)
    r_grv_bot_out = make_square_8_ring(bm, HALF_GRV_BOT_OUT, Z_GRV_BOT)
    r_grv_bot_in = make_square_8_ring(bm, HALF_GRV_BOT_IN, Z_GRV_BOT)
    r_plateau = make_square_8_ring(bm, HALF_PLATEAU, Z_TOP)

    # Bottom cap (-Z normal -> reverse CW order)
    # Split cleanly around center vertex on bottom to keep all quads/tris
    v_bot_center = bm.verts.new((0.0, 0.0, Z_BOT))
    for i in range(8):
        j = (i + 1) % 8
        bm.faces.new((v_bot_center, r_bot[j], r_bot[i]))

    # Skirt & bevel & relief groove (outward/upward normals)
    # For outward side wall (r_skirt_top above r_bot):
    # (r_bot[i], r_bot[j], r_skirt_top[j], r_skirt_top[i]) -> outward normal!
    bridge_rings(bm, r_bot, r_skirt_top)
    bridge_rings(bm, r_skirt_top, r_top_edge)
    bridge_rings(bm, r_top_edge, r_grv_out)
    bridge_rings(bm, r_grv_out, r_grv_bot_out)
    bridge_rings(bm, r_grv_bot_out, r_grv_bot_in)
    bridge_rings(bm, r_grv_bot_in, r_plateau)

    # 2. Keyhole + Bayonet Slot loops
    pts_top, _ = make_keyhole_loop_coords(R_HOLE_TOP, Y_SLOT_TOP, X_SLOT_TOP, X_SHELF, Z_TOP)
    pts_ch_bot, _ = make_keyhole_loop_coords(R_HOLE, Y_SLOT, X_SLOT_END, X_SHELF, Z_CHAMFER_BOT)
    pts_mid, _ = make_keyhole_loop_coords(R_HOLE, Y_SLOT, X_SLOT_END, X_SHELF, Z_SHELF)

    loop_top = [bm.verts.new(p) for p in pts_top]
    loop_ch_bot = [bm.verts.new(p) for p in pts_ch_bot]
    loop_mid = [bm.verts.new(p) for p in pts_mid]

    # 3. Connect 8-vertex inner plateau (r_plateau) to 42-vertex keyhole top (loop_top)
    # Anchor indices on loop_top for S[0..7] and bridge split vertex m for each octant:
    anchors = [39, 3, 7, 11, 18, 24, 28, 32]
    mids = [40, 5, 9, 16, 19, 26, 30, 37]
    n_t = len(loop_top)

    for j in range(8):
        s0 = r_plateau[j]
        s1 = r_plateau[(j + 1) % 8]
        i_start = anchors[j]
        i_mid = mids[j]
        i_end = anchors[(j + 1) % 8]

        idx = i_start
        while idx != i_mid:
            nxt = (idx + 1) % n_t
            bm.faces.new((loop_top[nxt], loop_top[idx], s0))
            idx = nxt

        bm.faces.new((loop_top[i_mid], s0, s1))

        idx = i_mid
        while idx != i_end:
            nxt = (idx + 1) % n_t
            bm.faces.new((loop_top[nxt], loop_top[idx], s1))
            idx = nxt

    # 4. Top entry chamfer (Z = +0.010 -> +0.008) and upper keyhole wall (+0.008 -> -0.010)
    chamfer_faces = []
    upper_wall_faces = []
    bridge_rings(bm, loop_top, loop_ch_bot, chamfer_faces)
    bridge_rings(bm, loop_ch_bot, loop_mid, upper_wall_faces)

    # 5. Internal bayonet locking shelf steps at Z = -0.010 on both slot ends (|x| = 0.036..0.044)
    l_sh_1 = bm.verts.new((-X_SHELF, Y_SLOT / 3.0, Z_SHELF))
    l_sh_2 = bm.verts.new((-X_SHELF, -Y_SLOT / 3.0, Z_SHELF))
    r_sh_1 = bm.verts.new((X_SHELF, -Y_SLOT / 3.0, Z_SHELF))
    r_sh_2 = bm.verts.new((X_SHELF, Y_SLOT / 3.0, Z_SHELF))

    # -X shelf floor (+Z normal)
    bm.faces.new((loop_mid[15], loop_mid[16], loop_mid[17], l_sh_1))
    bm.faces.new((l_sh_1, loop_mid[17], loop_mid[18], l_sh_2))
    bm.faces.new((l_sh_2, loop_mid[18], loop_mid[19], loop_mid[20]))

    # +X shelf floor (+Z normal)
    bm.faces.new((loop_mid[36], loop_mid[37], loop_mid[38], r_sh_1))
    bm.faces.new((r_sh_1, loop_mid[38], loop_mid[39], r_sh_2))
    bm.faces.new((r_sh_2, loop_mid[39], loop_mid[40], loop_mid[41]))

    # 6. Lower socket ring from Z = -0.010 down to Z = -0.018 (38 verts: skips the 4 end verts on each ear)
    lower_top_ring = (
        loop_mid[0:15]
        + [loop_mid[15], l_sh_1, l_sh_2, loop_mid[20]]
        + loop_mid[21:36]
        + [loop_mid[36], r_sh_1, r_sh_2, loop_mid[41]]
    )
    # Note: loop_mid[14] == (-x_s, y_slot) and loop_mid[15] == (-x_shelf, y_slot);
    # keep distinct indices without duplicates:
    lower_top_ring = (
        loop_mid[0:16]
        + [l_sh_1, l_sh_2]
        + loop_mid[20:37]
        + [r_sh_1, r_sh_2]
        + [loop_mid[41]]
    )
    lower_bot_ring = [
        bm.verts.new((v.co.x, v.co.y, Z_SOCKET_BOT)) for v in lower_top_ring
    ]

    lower_wall_faces = []
    bridge_rings(bm, lower_top_ring, lower_bot_ring, lower_wall_faces)

    # Bottom socket floor at Z = -0.018
    v_sock_center = bm.verts.new((0.0, 0.0, Z_SOCKET_BOT))
    n_low = len(lower_bot_ring)
    for i in range(n_low):
        j = (i + 1) % n_low
        bm.faces.new((v_sock_center, lower_bot_ring[i], lower_bot_ring[j]))

    # 7. Shading & sharp edges:
    # Smooth cylindrical keyhole walls; mark hard architectural/machined creases sharp.
    bm.normal_update()

    # Collect cylindrical arc vertex sets to keep vertical arc edges smooth
    # Top arc: 0..14 (interior verts 1..13), bottom arc: 21..35 (interior verts 22..34)
    cyl_smooth_set = set()
    for ring in (loop_top, loop_ch_bot, loop_mid):
        for idx in list(range(1, 14)) + list(range(22, 35)):
            cyl_smooth_set.add(ring[idx])
    # In lower_bot_ring (len 38): top arc 0..14 (interior 1..13), bottom arc 18..32 (interior 19..31)
    for idx in list(range(1, 14)) + list(range(19, 32)):
        cyl_smooth_set.add(lower_bot_ring[idx])

    for f in bm.faces:
        f.smooth = True

    for e in bm.edges:
        v0, v1 = e.verts[0], e.verts[1]
        # Keep vertical edges along the cylindrical arcs smooth, plus flat coplanar plateau edges
        n0 = e.link_faces[0].normal
        n1 = e.link_faces[1].normal
        dot = max(-1.0, min(1.0, n0.dot(n1)))
        ang_deg = math.degrees(math.acos(dot))

        is_cyl_vertical = (
            (v0 in cyl_smooth_set or v1 in cyl_smooth_set)
            and abs(v0.co.z - v1.co.z) > 1e-4
        )
        is_cyl_arc_ring = (
            abs(v0.co.z - v1.co.z) < 1e-5
            and v0 in cyl_smooth_set
            and v1 in cyl_smooth_set
            and ang_deg < 28.0
        )

        if is_cyl_vertical:
            e.smooth = True
        elif ang_deg > 28.0 and not is_cyl_arc_ring:
            e.smooth = False
        else:
            e.smooth = True

    # Integrity checks in bmesh before converting
    boundary_edges = [e for e in bm.edges if len(e.link_faces) != 2]
    assert len(boundary_edges) == 0, f"Non-manifold or boundary edges: {len(boundary_edges)}"
    vol = bm.calc_volume()
    assert vol > 0.0, f"Inverted normals (volume={vol:.8f})"
    for f in bm.faces:
        assert f.calc_area() > 1e-10, f"Degenerate face area={f.calc_area()}"

    return bm


def project_metric_box_uvs(mesh_obj: bpy.types.Object) -> None:
    bm = bmesh.new()
    bm.from_mesh(mesh_obj.data)
    uv_layer = bm.loops.layers.uv.verify()
    for face in bm.faces:
        n = face.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in face.loops:
            co = loop.vert.co
            if ax >= ay and ax >= az:
                u, v = co.y, co.z
            elif ay >= ax and ay >= az:
                u, v = co.x, co.z
            else:
                u, v = co.x, co.y
            loop[uv_layer].uv = (u, v)
    bm.to_mesh(mesh_obj.data)
    bm.free()
    mesh_obj.data.update()


def verify_glb_binary(glb_path: str) -> None:
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for m in meshes:
        for pr in m.get("primitives", []):
            prim_count += 1
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    print(
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert len(meshes) == 1, f"Expected 1 mesh, got {len(meshes)}"
    assert prim_count == 1, f"Expected 1 primitive, got {prim_count}"
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    col = bpy.context.scene.collection

    mat = make_material()
    bm = build_cap_bmesh()

    mesh = bpy.data.meshes.new("ElenaShieldCap")
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)

    obj = bpy.data.objects.new("ElenaShieldCap", mesh)
    col.objects.link(obj)

    tri_mod = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri_mod.min_vertices = 5
    tri_mod.keep_custom_normals = True

    wn_mod = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn_mod.keep_sharp = True

    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    for mod in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)

    project_metric_box_uvs(obj)

    # Count exact exported triangles via depsgraph/bmesh
    bm_check = bmesh.new()
    bm_check.from_mesh(obj.data)
    bmesh.ops.triangulate(bm_check, faces=bm_check.faces[:])
    tri_count = len(bm_check.faces)
    vert_count = len(bm_check.verts)
    bm_check.free()

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_PATH,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    verify_glb_binary(OUT_PATH)
    print(f"[FORGE] Exported {OUT_PATH} | verts={vert_count} tris={tri_count}")


if __name__ == "__main__":
    main()
