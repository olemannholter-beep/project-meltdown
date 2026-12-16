"""Reproducible Blender 5.3 CLI generator for Dramatic Organic Collapsed Tunnel No. 4 (ТОННЕЛЬ №4).

Builds a 300+ part high-detail hero assembly centered at TUNNEL_CENTER (-1640.0, 4.40, -112.0):
  - Sculpted 3D organic Siberian granite mountain cliff massif, grounded flank snowdrifts & canyon walls
  - Monolithic 1978 Soviet brutalist arched tunnel portal with battered piers, stepped arch,
    fractured crown notch, dangling bent rebar, 3D Soviet Red Star medallion, and flush frieze frame
  - Deep 18m vaulted concrete interior bore lined with 10 arched tunnel ribs, side walkways,
    sheared vent duct, and a crooked dangling sodium lamp illuminating the collapse from behind
  - Dramatic rockslide catastrophe: 55 multi-plane cleaved granite boulders, 4 tilted shattered
    reinforced-concrete ceiling slabs with bent rebar, 2 buckled steel I-beam ribs & 22 scree stones
  - Authentic 1984 Soviet roadblock: sculpted New-Jersey tapered concrete barriers w/ forklift pockets &
    rebar lifting loops, L-angle bolted wood sawhorses, 3-leg beacon tripods w/ battery box & Fresnel cage,
    organic sagging tied-ear burlap sandbags, dented 32-seg 200L bung oil drums, W-beam guardrails,
    parody warning billboard frame, crooked bark pine snags, and 7.8m lattice sodium floodlight mast
"""

from __future__ import annotations

import json
import math
import os
import random
import struct

import bpy
import bmesh
from mathutils import Euler, Matrix, Vector

DST_GLB: str = (
    r"c:\Users\olema\Downloads\MELTDOWN\assets\models\exterior\soviet_blocked_tunnel_portal.glb"
)


def g2b(x: float, y: float, z: float) -> Vector:
    """Convert Godot (X, Y-up, Z) into Blender (X, -Z, Y) for Y-up GLTF export."""
    return Vector((x, -z, y))


def rot_g(rx_deg: float, ry_deg: float, rz_deg: float) -> Euler:
    """Convert Godot XYZ Euler (in degrees) cleanly into Blender object orientation."""
    ge = Euler((math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)), "YXZ").to_matrix()
    p = Matrix(((1.0, 0.0, 0.0), (0.0, 0.0, -1.0), (0.0, 1.0, 0.0)))
    bm_rot = p @ ge @ p.inverted()
    return bm_rot.to_euler("XYZ")


# ---------------------------------------------------------------------------
# Deterministic 3D Granite & Cloth Noise Helpers
# ---------------------------------------------------------------------------
def _hash3(ix: int, iy: int, iz: int) -> float:
    n = (ix * 374761393 + iy * 668265263 + iz * 1442695041) & 0x7FFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
    n = n ^ (n >> 16)
    return float(n & 0x7FFFFFFF) / 2147483647.0


def _vnoise3(x: float, y: float, z: float) -> float:
    ix, iy, iz = int(math.floor(x)), int(math.floor(y)), int(math.floor(z))
    fx, fy, fz = x - ix, y - iy, z - iz
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    uz = fz * fz * (3.0 - 2.0 * fz)

    def lp(a: float, b: float, t: float) -> float:
        return a + (b - a) * t

    c000 = _hash3(ix, iy, iz)
    c100 = _hash3(ix + 1, iy, iz)
    c010 = _hash3(ix, iy + 1, iz)
    c110 = _hash3(ix + 1, iy + 1, iz)
    c001 = _hash3(ix, iy, iz + 1)
    c101 = _hash3(ix + 1, iy, iz + 1)
    c011 = _hash3(ix, iy + 1, iz + 1)
    c111 = _hash3(ix + 1, iy + 1, iz + 1)
    return lp(
        lp(lp(c000, c100, ux), lp(c010, c110, ux), uy),
        lp(lp(c001, c101, ux), lp(c011, c111, ux), uy),
        uz,
    )


def fbm3(x: float, y: float, z: float, octaves: int = 3) -> float:
    val = 0.0
    amp = 0.52
    norm = 0.0
    px, py, pz = x, y, z
    for _ in range(octaves):
        val += _vnoise3(px, py, pz) * amp
        norm += amp
        px, py, pz = px * 2.07 + 7.1, py * 2.03 - 11.3, pz * 2.11 + 5.7
        amp *= 0.49
    return val / max(norm, 1e-5)


def ridged3(x: float, y: float, z: float, octaves: int = 3) -> float:
    val = 0.0
    amp = 0.55
    norm = 0.0
    px, py, pz = x, y, z
    for _ in range(octaves):
        n = 1.0 - abs(_vnoise3(px, py, pz) * 2.0 - 1.0)
        val += (n * n) * amp
        norm += amp
        px, py, pz = px * 2.13 + 13.4, py * 2.09 + 3.9, pz * 2.05 - 9.2
        amp *= 0.48
    return val / max(norm, 1e-5)


# ---------------------------------------------------------------------------
# Material Palette (Single-Sided Backface Culled, Slot-Matched for Godot)
# ---------------------------------------------------------------------------
def make_mat(
    name: str,
    color=(0.5, 0.5, 0.5, 1.0),
    metallic: float = 0.0,
    roughness: float = 0.65,
    emission=None,
    em_str: float = 0.0,
) -> bpy.types.Material:
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    m.use_backface_culling = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission is not None and em_str > 0.0:
        bsdf.inputs["Emission Color"].default_value = emission
        bsdf.inputs["Emission Strength"].default_value = em_str
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return m


# ---------------------------------------------------------------------------
# Primitive & Organic Mesh Builders
# ---------------------------------------------------------------------------
def link_obj(
    col: bpy.types.Collection,
    obj: bpy.types.Object,
    mat: bpy.types.Material | None = None,
    smooth: bool = False,
) -> bpy.types.Object:
    col.objects.link(obj)
    if mat is not None:
        if len(obj.data.materials) == 0:
            obj.data.materials.append(mat)
        else:
            obj.data.materials[0] = mat
    if smooth:
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj


def add_box(
    col: bpy.types.Collection,
    name: str,
    size: tuple[float, float, float],
    pos_g: tuple[float, float, float],
    mat: bpy.types.Material,
    rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    bevel_w: float = 0.025,
    smooth: bool = False,
) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((size[0], size[2], size[1])), verts=bm.verts)
    if bevel_w > 0.002:
        bmesh.ops.bevel(
            bm,
            geom=list(bm.edges),
            offset=min(bevel_w, min(size) * 0.22),
            segments=1,
            affect="EDGES",
            clamp_overlap=True,
        )
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(*rot_deg)
    return link_obj(col, obj, mat, smooth=smooth)


def add_cyl(
    col: bpy.types.Collection,
    name: str,
    r_bot: float,
    r_top: float,
    height: float,
    pos_g: tuple[float, float, float],
    mat: bpy.types.Material,
    segs: int = 16,
    rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    smooth: bool = True,
) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=segs,
        radius1=r_bot,
        radius2=r_top,
        depth=height,
    )
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(*rot_deg)
    return link_obj(col, obj, mat, smooth=smooth)


def add_sculpted_boulder(
    col: bpy.types.Collection,
    name: str,
    pos_g: tuple[float, float, float],
    scale_g: tuple[float, float, float],
    rot_deg: tuple[float, float, float],
    seed: float,
    mat: bpy.types.Material,
    subdivs: int = 3,
    sharp_cleavage: bool = True,
    smooth: bool = True,
    ground_skirt: bool = False,
) -> bpy.types.Object:
    """Create a realistic fractured granite boulder from displaced icosphere + multi-plane angular cleavage."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdivs, radius=1.0)
    rng = random.Random(int(seed * 997.0) + 17)
    cleave_planes = []
    n_planes = 6 if sharp_cleavage else 2
    for _ in range(n_planes):
        nz_min = -0.15 if ground_skirt else -0.75
        n = Vector((rng.uniform(-1.0, 1.0), rng.uniform(nz_min, 1.0), rng.uniform(-1.0, 1.0))).normalized()
        if ground_skirt and n.z <= -0.15:
            n.z = abs(n.z)
            n.normalize()
        d = rng.uniform(0.46, 0.72)
        cleave_planes.append((n, d))

    for v in bm.verts:
        p = v.co.copy()
        f1 = fbm3(p.x * 1.9 + seed, p.y * 1.9 - seed * 0.7, p.z * 1.9 + seed * 1.3, 3)
        r1 = ridged3(p.x * 3.4 - seed * 1.1, p.y * 3.4 + seed * 0.4, p.z * 3.4 - seed * 0.8, 3)
        strata = math.sin((p.y * 4.2 + p.x * 1.3) + seed * 0.5) * 0.065
        disp = 0.64 + 0.30 * f1 + 0.34 * r1 + strata
        p *= disp
        for cn, cd in cleave_planes:
            proj = p.dot(cn)
            if proj > cd:
                p -= cn * (proj - cd) * 0.88
        if ground_skirt and p.z < 0.0:
            flare = 1.0 + 0.32 * min(1.0, -p.z)
            p.x *= flare
            p.y *= flare
            p.z *= 1.25
        v.co = Vector((p.x * scale_g[0], p.y * scale_g[2], p.z * scale_g[1]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(*rot_deg)
    return link_obj(col, obj, mat, smooth=smooth)


def add_curved_tube(
    col: bpy.types.Collection,
    name: str,
    pts_g: list[tuple[float, float, float]],
    r0_val: float,
    r1_val: float,
    mat: bpy.types.Material,
    segs: int = 8,
    smooth: bool = True,
) -> bpy.types.Object:
    """Sweep a circular or tapered tube along Godot waypoints."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    b_pts = [g2b(*p) for p in pts_g]
    rings: list[list[bmesh.types.BMVert]] = []
    n_pts = max(len(b_pts) - 1, 1)
    for i, p in enumerate(b_pts):
        if i == 0:
            t = (b_pts[1] - p).normalized()
        elif i == len(b_pts) - 1:
            t = (p - b_pts[i - 1]).normalized()
        else:
            t = (b_pts[i + 1] - b_pts[i - 1]).normalized()
        up = Vector((0.0, 0.0, 1.0)) if abs(t.z) < 0.92 else Vector((1.0, 0.0, 0.0))
        u = t.cross(up).normalized()
        w = t.cross(u).normalized()
        rad = r0_val + (r1_val - r0_val) * (i / n_pts)
        ring = []
        for s in range(segs):
            a = (s / segs) * math.tau
            vo = p + (u * math.cos(a) + w * math.sin(a)) * rad
            ring.append(bm.verts.new(vo))
        rings.append(ring)
    for ri in range(len(rings) - 1):
        r_a, r_b = rings[ri], rings[ri + 1]
        for s in range(segs):
            ns = (s + 1) % segs
            bm.faces.new((r_a[s], r_a[ns], r_b[ns], r_b[s]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    return link_obj(col, obj, mat, smooth=smooth)


def add_curved_rebar(
    col: bpy.types.Collection,
    name: str,
    pts_g: list[tuple[float, float, float]],
    radius: float,
    mat: bpy.types.Material,
    segs: int = 8,
) -> bpy.types.Object:
    return add_curved_tube(col, name, pts_g, radius, radius, mat, segs=segs, smooth=True)


def add_fractured_slab(
    col: bpy.types.Collection,
    name: str,
    width: float,
    length: float,
    thick: float,
    pos_g: tuple[float, float, float],
    rot_deg: tuple[float, float, float],
    seed: float,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    """Sculpted broken reinforced concrete arch/ceiling slab with jagged fractured perimeter."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    nx, nz = 10, 10
    top_v: list[list[bmesh.types.BMVert]] = []
    bot_v: list[list[bmesh.types.BMVert]] = []
    for ix in range(nx + 1):
        row_t, row_b = [], []
        ux = (ix / nx) * 2.0 - 1.0
        for iz in range(nz + 1):
            uz = (iz / nz) * 2.0 - 1.0
            edge_dist = max(abs(ux), abs(uz))
            jag = 1.0
            if edge_dist > 0.72:
                jag += (fbm3(ux * 3.2 + seed, uz * 3.2 - seed, seed, 2) - 0.5) * 0.42
            lx = ux * (length * 0.5) * jag
            lz = uz * (width * 0.5) * jag
            arch_y = (1.0 - uz * uz) * 0.24
            surf_n = (fbm3(lx * 1.4 + seed, lz * 1.4, 2.3, 2) - 0.5) * 0.14
            dt = thick * (0.68 + 0.45 * fbm3(lx * 2.1 - seed, lz * 2.1, 7.1, 2))
            if edge_dist > 0.88:
                dt *= 0.68
            row_t.append(bm.verts.new(Vector((lx, -lz, arch_y + dt * 0.5 + surf_n))))
            row_b.append(bm.verts.new(Vector((lx, -lz, arch_y - dt * 0.5 - surf_n * 0.5))))
        top_v.append(row_t)
        bot_v.append(row_b)

    for ix in range(nx):
        for iz in range(nz):
            bm.faces.new((top_v[ix][iz], top_v[ix + 1][iz], top_v[ix + 1][iz + 1], top_v[ix][iz + 1]))
            bm.faces.new((bot_v[ix][iz], bot_v[ix][iz + 1], bot_v[ix + 1][iz + 1], bot_v[ix + 1][iz]))
    for ix in range(nx):
        bm.faces.new((bot_v[ix][0], bot_v[ix + 1][0], top_v[ix + 1][0], top_v[ix][0]))
        bm.faces.new((top_v[ix][nz], top_v[ix + 1][nz], bot_v[ix + 1][nz], bot_v[ix][nz]))
    for iz in range(nz):
        bm.faces.new((top_v[0][iz], top_v[0][iz + 1], bot_v[0][iz + 1], bot_v[0][iz]))
        bm.faces.new((bot_v[nx][iz], bot_v[nx][iz + 1], top_v[nx][iz + 1], top_v[nx][iz]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(*rot_deg)
    return link_obj(col, obj, mat, smooth=False)


# ---------------------------------------------------------------------------
# Organic Sculpted Roadblock Prop Helpers (Sandbags, Dented Drums, Barriers, Sawhorses)
# ---------------------------------------------------------------------------
def add_organic_sandbag(
    col: bpy.types.Collection,
    name: str,
    size_g: tuple[float, float, float],
    pos_g: tuple[float, float, float],
    rot_deg: tuple[float, float, float],
    seed: float,
    mat: bpy.types.Material,
    mat_twine: bpy.types.Material,
) -> list[bpy.types.Object]:
    """Sculpted rectangular burlap sandbag with flat slumped base, stitched dog-ears, gathered twine-tied neck & cloth folds."""
    objs: list[bpy.types.Object] = []
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=list(bm.edges), cuts=8, use_grid_fill=True)

    hx, hy, hz = size_g[0] * 0.5, size_g[1] * 0.5, size_g[2] * 0.5
    neck_y_off = 0.12
    for v in bm.verts:
        # Box normalized coordinates in [-1, +1]^3 mapped right-handed: u=X depth, v=Y up, w=Z length
        u, vv, w = v.co.x, v.co.z, -v.co.y

        # Rectangular pillow cross-section with soft corners and wide slumped belly
        u_s = u * (1.0 - 0.11 * (vv * vv))
        v_s = vv * (1.0 - 0.15 * (u * u))

        # Grounded heavy gravity slump: flat bottom & wide lower shoulder, slight top saddle depression
        if v_s < 0.0:
            u_s *= 1.0 + 0.09 * min(1.0, -v_s) * (1.0 - 0.45 * (w * w))
            v_s *= 0.88
            if v_s < -0.56:
                v_s = -0.56 + (v_s + 0.56) * 0.52
        else:
            saddle = 1.0 - 0.13 * max(0.0, 1.0 - (w * w) * 1.4) * (1.0 - 0.45 * (u * u))
            v_s *= saddle

        # Closed stitched rear end (w < -0.55): pinched seam with flared outer corner dog-ears
        if w < -0.55:
            st_t = min(1.0, (-0.55 - w) / 0.45)
            v_s *= 1.0 - 0.88 * (st_t ** 1.35)
            u_s *= 1.0 + 0.19 * (st_t ** 1.35) * (abs(u) ** 1.15)

        # Tied gathered neck (w ~ +0.78) + pleated ruffled open cuff (w = +0.78..+1.00)
        w_s = w
        if w > 0.45:
            if w <= 0.78:
                cinch_t = (w - 0.45) / 0.33
                cinch_s = cinch_t * cinch_t * (3.0 - 2.0 * cinch_t)
                r_u = 1.0 - 0.74 * cinch_s
                r_v = 1.0 - 0.64 * cinch_s
                y_lift = neck_y_off * cinch_s
                pleat_amp = 0.06 * cinch_s
            else:
                cuff_t = (w - 0.78) / 0.22
                r_u = 0.26 + 0.22 * (cuff_t ** 0.85)
                r_v = 0.36 + 0.20 * (cuff_t ** 0.85)
                y_lift = neck_y_off * (1.0 + 0.18 * cuff_t)
                pleat_amp = 0.22 * (0.45 + 0.55 * cuff_t)
                w_s = 0.78 + (w - 0.78) * 1.18
            ang = math.atan2(v_s, u_s)
            pleat = 1.0 + pleat_amp * math.sin(ang * 7.0 + seed * 1.7)
            u_s = u_s * r_u * pleat
            v_s = v_s * r_v * pleat + y_lift

        # Stitched burlap side-seam welt & cloth wrinkle folds
        tie_fade = 1.0 - max(0.0, (w - 0.45) / 0.55) * 0.75
        seam_welt = 0.042 * max(0.0, 1.0 - abs(vv) * 3.6) * (1.0 if abs(u) > 0.84 else 0.0) * tie_fade
        w_n = fbm3(u * 3.8 + seed, vv * 4.2 - seed, w * 4.6 + seed * 0.5, 3) - 0.5
        r_n = ridged3(u * 5.5 - seed, vv * 5.0, w * 5.2 - seed, 2) - 0.42
        fold = (w_n * 0.65 + r_n * 0.35) * (1.0 - 0.45 * max(0.0, (w - 0.60) / 0.40))

        gx = (u_s + math.copysign(seam_welt, u)) * hx + fold * 0.014
        gy = v_s * hy + fold * 0.010
        gz = w_s * hz + fold * 0.012
        v.co = Vector((gx, -gz, gy))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(*rot_deg)
    objs.append(link_obj(col, obj, mat, smooth=True))

    # 3D twisted twine / wire tie ring seated flush inside the pinched neck groove (w = 0.78)
    tw_mesh = bpy.data.meshes.new(f"{name}_Twine")
    tbm = bmesh.new()
    n_ring = 16
    n_prof = 6
    rx_t = 0.265 * hx
    ry_t = 0.365 * hy
    wz_t = 0.78 * hz
    wy_t = neck_y_off * hy
    r_wire = 0.0085
    rings_tw: list[list[bmesh.types.BMVert]] = []
    for ri in range(n_ring):
        a = (ri / n_ring) * math.tau
        cx_l = math.cos(a) * rx_t
        cy_l = wy_t + math.sin(a) * ry_t
        cz_l = wz_t + math.sin(a * 2.0 + seed) * 0.004
        c_pos = g2b(cx_l, cy_l, cz_l)
        radial = g2b(math.cos(a), math.sin(a), 0.0).normalized()
        tangent = Vector((0.0, -1.0, 0.0))  # along Z/blender -Y axis
        ring_v = []
        for pi in range(n_prof):
            pa = (pi / n_prof) * math.tau
            vo = c_pos + (radial * math.cos(pa) + tangent * math.sin(pa)) * r_wire
            ring_v.append(tbm.verts.new(vo))
        rings_tw.append(ring_v)
    for ri in range(n_ring):
        r0 = rings_tw[ri]
        r1 = rings_tw[(ri + 1) % n_ring]
        for pi in range(n_prof):
            npi = (pi + 1) % n_prof
            tbm.faces.new((r0[pi], r0[npi], r1[npi], r1[pi]))
    bmesh.ops.recalc_face_normals(tbm, faces=tbm.faces)
    tbm.normal_update()
    tbm.to_mesh(tw_mesh)
    tbm.free()
    tw_obj = bpy.data.objects.new(f"{name}_Twine", tw_mesh)
    tw_obj.location = g2b(*pos_g)
    tw_obj.rotation_euler = rot_g(*rot_deg)
    objs.append(link_obj(col, tw_obj, mat_twine, smooth=True))
    return objs


def add_dented_oil_drum(
    col: bpy.types.Collection,
    name: str,
    pos_g: tuple[float, float, float],
    yaw_deg: float,
    seed: float,
    mat_body: bpy.types.Material,
    mat_bung: bpy.types.Material,
) -> list[bpy.types.Object]:
    """32-segment revolved 200L Soviet steel drum with rolled swage hoops, localized side dents, and recessed bung lid."""
    objs: list[bpy.types.Object] = []
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    segs = 32
    r_base = 0.285
    # Profile stations (y_godot, radius) bottom rim -> body -> hoops -> recessed lid
    profile = [
        (0.000, 0.268),
        (0.005, 0.296),
        (0.022, 0.296),
        (0.026, 0.285),
        (0.160, 0.285),
        (0.280, 0.285),
        (0.292, 0.302),
        (0.306, 0.302),
        (0.318, 0.285),
        (0.450, 0.285),
        (0.575, 0.285),
        (0.587, 0.302),
        (0.601, 0.302),
        (0.613, 0.285),
        (0.750, 0.285),
        (0.858, 0.285),
        (0.864, 0.298),
        (0.882, 0.298),
        (0.882, 0.278),
        (0.858, 0.276),
    ]
    rings: list[list[bmesh.types.BMVert]] = []
    dent_ang_a = (seed * 2.17) % math.tau
    dent_ang_b = (dent_ang_a + 1.95) % math.tau
    for yi, (yg, rad) in enumerate(profile):
        ring = []
        is_wall = 3 <= yi <= 15
        for si in range(segs):
            a = (si / segs) * math.tau
            r_cur = rad
            if is_wall:
                # Localized hammered steel dent & panel oil-canning
                da = abs(math.atan2(math.sin(a - dent_ang_a), math.cos(a - dent_ang_a)))
                db = abs(math.atan2(math.sin(a - dent_ang_b), math.cos(a - dent_ang_b)))
                dent_a = max(0.0, 1.0 - da / 0.72) * max(0.0, 1.0 - abs(yg - 0.44) / 0.24)
                dent_b = max(0.0, 1.0 - db / 0.65) * max(0.0, 1.0 - abs(yg - 0.72) / 0.16)
                buck = (fbm3(math.cos(a) * 2.4 + seed, yg * 3.1, math.sin(a) * 2.4, 2) - 0.5) * 0.008
                r_cur = rad - 0.024 * (dent_a * dent_a) - 0.016 * (dent_b * dent_b) + buck
            vx = math.cos(a) * r_cur
            vz = math.sin(a) * r_cur
            ring.append(bm.verts.new(Vector((vx, -vz, yg))))
        rings.append(ring)

    for yi in range(len(rings) - 1):
        r0, r1 = rings[yi], rings[yi + 1]
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((r0[si], r1[si], r1[ns], r0[ns]))

    bot_c = bm.verts.new(Vector((0.0, 0.0, 0.014)))
    top_c = bm.verts.new(Vector((0.0, 0.0, 0.858)))
    for si in range(segs):
        ns = (si + 1) % segs
        bm.faces.new((rings[0][si], rings[0][ns], bot_c))
        bm.faces.new((rings[-1][ns], rings[-1][si], top_c))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(*pos_g)
    obj.rotation_euler = rot_g(0.0, yaw_deg, 0.0)
    objs.append(link_obj(col, obj, mat_body, smooth=True))

    # Recessed top bung caps (2" fill bung & 3/4" vent bung)
    rad_y = math.radians(yaw_deg)
    for b_idx, (lx, lz, br) in enumerate(((0.145, 0.06, 0.032), (-0.135, -0.07, 0.019))):
        wx = pos_g[0] + lx * math.cos(rad_y) + lz * math.sin(rad_y)
        wz = pos_g[2] - lx * math.sin(rad_y) + lz * math.cos(rad_y)
        objs.append(add_cyl(col, f"{name}_Bung_{b_idx}", br, br * 0.92, 0.026, (wx, pos_g[1] + 0.868, wz), mat_bung, segs=6, rot_deg=(0.0, yaw_deg, 0.0), smooth=False))
    return objs


def add_detailed_jersey_barrier(
    col: bpy.types.Collection,
    name: str,
    bx: float,
    bz: float,
    byaw: float,
    stripe_mat: bpy.types.Material,
    has_stencil: bool,
    mats: dict[str, bpy.types.Material],
) -> list[bpy.types.Object]:
    """Extruded sloped New-Jersey concrete barrier profile w/ forklift pockets, rebar lifting loops & chipped wear."""
    objs: list[bpy.types.Object] = []
    mat_jersey = mats["jersey_concrete"]
    mat_rust = mats["rusted_iron"]
    mat_plaque = mats["plaque_pad"]

    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    # Cross-section profile (x_local, y_godot) -> extruded along local Z in [-1.06, +1.06]
    prof = [
        (-0.38, 0.00),
        (0.38, 0.00),
        (0.38, 0.14),
        (0.24, 0.34),
        (0.14, 0.96),
        (0.11, 1.04),
        (-0.11, 1.04),
        (-0.14, 0.96),
        (-0.24, 0.34),
        (-0.38, 0.14),
    ]
    z_slices = [-1.06, -0.78, -0.52, -0.22, 0.22, 0.52, 0.78, 1.06]
    rings: list[list[bmesh.types.BMVert]] = []
    for zi, zl in enumerate(z_slices):
        ring = []
        for px_l, py_g in prof:
            chip = (fbm3(px_l * 7.2 + bx, py_g * 5.1, zl * 4.3 + bz, 2) - 0.5) * 0.018
            # Recessed forklift pockets on underside sections (-0.78..-0.52 & +0.52..+0.78)
            y_val = py_g
            if py_g < 0.02 and (zi in (1, 2, 5, 6)):
                y_val = 0.09
            ring.append(bm.verts.new(Vector((px_l + chip, -zl, max(0.0, y_val + chip * 0.4)))))
        rings.append(ring)

    np = len(prof)
    for zi in range(len(rings) - 1):
        r0, r1 = rings[zi], rings[zi + 1]
        for pi in range(np):
            npi = (pi + 1) % np
            bm.faces.new((r0[pi], r0[npi], r1[npi], r1[pi]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    obj.location = g2b(bx, 0.0, bz)
    obj.rotation_euler = rot_g(0.0, byaw, 0.0)
    objs.append(link_obj(col, obj, mat_jersey, smooth=False))

    # Top painted hazard band & rusted steel lifting rebar loops
    rad = math.radians(byaw)
    def j2g(lx: float, ly: float, lz: float) -> tuple[float, float, float]:
        return (bx + lx * math.cos(rad) + lz * math.sin(rad), ly, bz - lx * math.sin(rad) + lz * math.cos(rad))

    objs.append(add_box(col, f"{name}_Stripe", (0.235, 0.085, 2.02), j2g(0.0, 1.005, 0.0), stripe_mat, (0.0, byaw, 0.0), bevel_w=0.012))
    for li, lz_loop in enumerate((-0.68, 0.68)):
        pts = [
            j2g(0.0, 1.01, lz_loop - 0.075),
            j2g(0.0, 1.12, lz_loop - 0.055),
            j2g(0.0, 1.15, lz_loop),
            j2g(0.0, 1.12, lz_loop + 0.055),
            j2g(0.0, 1.01, lz_loop + 0.075),
        ]
        objs.append(add_curved_rebar(col, f"{name}_LiftLoop_{li}", pts, 0.014, mat_rust, segs=6))

    if has_stencil:
        px = 11.38 + math.cos(rad) * 0.018
        pz = -1.35 - math.sin(rad) * 0.018
        objs.append(add_box(col, "JerseyStencilSteelPlate", (0.026, 0.50, 1.94), (px, 0.66, pz), mat_plaque, (0.0, byaw, 0.0), bevel_w=0.008))
    return objs


def add_detailed_sawhorse(
    col: bpy.types.Collection,
    name: str,
    sx: float,
    sz: float,
    syaw: float,
    mats: dict[str, bpy.types.Material],
) -> list[bpy.types.Object]:
    """Detailed L-angle steel A-frame sawhorse w/ footplates, bolts, gussets & twin weathered timber plank rails."""
    objs: list[bpy.types.Object] = []
    mat_steel = mats["forged_steel"]
    mat_rust = mats["rusted_iron"]
    mat_wood_r = mats["wood_barricade_red"]
    mat_wood_w = mats["wood_barricade_white"]
    mat_lamp = mats["lamp_lens"]
    rad = math.radians(syaw)

    def l2g(lx: float, ly: float, lz: float) -> tuple[float, float, float]:
        return (sx + lx * math.cos(rad) + lz * math.sin(rad), ly, sz - lx * math.sin(rad) + lz * math.cos(rad))

    for side_idx, lz in enumerate((-0.82, 0.82)):
        # Welded steel footplates + A-frame angle legs + gusset bracket + spreader tie
        objs.append(add_box(col, f"{name}_FootF_{side_idx}", (0.14, 0.025, 0.14), l2g(0.29, 0.0125, lz), mat_rust, (0.0, syaw, 0.0), bevel_w=0.005))
        objs.append(add_box(col, f"{name}_FootB_{side_idx}", (0.14, 0.025, 0.14), l2g(-0.29, 0.0125, lz), mat_rust, (0.0, syaw, 0.0), bevel_w=0.005))
        objs.append(add_box(col, f"{name}_LegF_{side_idx}", (0.052, 1.06, 0.052), l2g(0.16, 0.52, lz), mat_rust, (0.0, syaw, -15.5), bevel_w=0.006))
        objs.append(add_box(col, f"{name}_LegB_{side_idx}", (0.052, 1.06, 0.052), l2g(-0.16, 0.52, lz), mat_rust, (0.0, syaw, 15.5), bevel_w=0.006))
        objs.append(add_box(col, f"{name}_Spreader_{side_idx}", (0.42, 0.042, 0.042), l2g(0.0, 0.36, lz), mat_steel, (0.0, syaw, 0.0), bevel_w=0.005))
        objs.append(add_box(col, f"{name}_TopCrownBracket_{side_idx}", (0.12, 0.14, 0.075), l2g(0.0, 1.01, lz), mat_steel, (0.0, syaw, 0.0), bevel_w=0.008))

    # Diagonal sway brace across rear legs
    objs.append(add_box(col, f"{name}_SwayBrace", (0.036, 0.036, 1.72), l2g(-0.14, 0.56, 0.0), mat_rust, (16.0, syaw, 0.0), bevel_w=0.004))

    # Twin weathered timber barricade cross-planks (upper striped rail + lower warning rail) w/ end carriage bolts
    for seg_i in range(5):
        off_z = -0.84 + seg_i * 0.42
        wmat = mat_wood_r if seg_i % 2 == 0 else mat_wood_w
        objs.append(add_box(col, f"{name}_UpperPlank_{seg_i}", (0.052, 0.21, 0.412), l2g(0.06, 0.94, off_z), wmat, (0.0, syaw, 0.0), bevel_w=0.008))
        objs.append(add_box(col, f"{name}_LowerPlank_{seg_i}", (0.048, 0.14, 0.412), l2g(0.09, 0.62, off_z), wmat, (0.0, syaw, 0.0), bevel_w=0.007))
    for bz in (-0.82, 0.82):
        for by in (0.94, 0.62):
            objs.append(add_cyl(col, f"{name}_Bolt_{int(bz*10)}_{int(by*10)}", 0.016, 0.016, 0.09, l2g(0.06, by, bz), mat_steel, segs=6, rot_deg=(0.0, syaw, 90.0), smooth=False))
        objs.append(add_cyl(col, f"{name}_Reflector_{int(bz*10)}", 0.042, 0.042, 0.024, l2g(0.092, 0.94, bz * 0.72), mat_lamp, segs=12, rot_deg=(0.0, syaw, 90.0), smooth=True))
    return objs


def add_detailed_beacon_tripod(
    col: bpy.types.Collection,
    bi: int,
    bx: float,
    bz: float,
    mats: dict[str, bpy.types.Material],
) -> list[bpy.types.Object]:
    """Detailed Soviet 3-leg hazard beacon tripod w/ battery box, cable, Fresnel dome & wire protective cage."""
    objs: list[bpy.types.Object] = []
    mat_steel = mats["forged_steel"]
    mat_rust = mats["rusted_iron"]
    mat_yellow = mats["hazard_yellow"]
    mat_olive = mats["enamel_olive"]
    mat_lamp = mats["lamp_lens"]

    # 3 folding splayed steel legs with ground pads meeting at Y=0.72 collar
    for li in range(3):
        ang = math.radians(li * 120.0 + bi * 25.0)
        dx, dz = math.cos(ang), math.sin(ang)
        foot_p = (bx + dx * 0.34, 0.015, bz + dz * 0.34)
        collar_p = (bx + dx * 0.04, 0.74, bz + dz * 0.04)
        objs.append(add_curved_tube(col, f"BeaconTripodLeg_{bi}_{li}", [foot_p, collar_p], 0.016, 0.014, mat_steel, segs=8))
        objs.append(add_cyl(col, f"BeaconTripodFoot_{bi}_{li}", 0.045, 0.036, 0.025, foot_p, mat_rust, segs=10))

    # Central collar, telescoping mast, suspended AKB-12V battery box + power cable
    objs.append(add_cyl(col, f"BeaconCollar_{bi}", 0.062, 0.058, 0.09, (bx, 0.74, bz), mat_rust, segs=12))
    objs.append(add_cyl(col, f"BeaconMastTube_{bi}", 0.024, 0.022, 0.88, (bx, 0.84, bz), mat_yellow, segs=12))
    objs.append(add_box(col, f"BeaconBatteryBox_{bi}", (0.18, 0.22, 0.14), (bx, 0.48, bz), mat_olive, (0.0, bi * 35.0, 0.0), bevel_w=0.015))
    objs.append(add_curved_tube(col, f"BeaconPowerCord_{bi}", [(bx + 0.04, 0.59, bz), (bx + 0.07, 0.88, bz + 0.02), (bx + 0.02, 1.24, bz)], 0.008, 0.008, mat_steel, segs=6))

    # Lamp base cup, 24-seg Fresnel amber dome centered at Y=1.44, wire cage & flanged steel hood
    objs.append(add_cyl(col, f"HazardBeaconHousing_{bi}", 0.135, 0.125, 0.14, (bx, 1.28, bz), mat_steel, segs=18))
    objs.append(add_cyl(col, f"HazardBeaconDome_{bi}", 0.105, 0.082, 0.19, (bx, 1.44, bz), mat_lamp, segs=24))
    objs.append(add_cyl(col, f"HazardBeaconCap_{bi}", 0.145, 0.115, 0.045, (bx, 1.555, bz), mat_steel, segs=18))
    for gi in range(6):
        ga = (gi / 6.0) * math.tau
        gx = bx + math.cos(ga) * 0.122
        gz = bz + math.sin(ga) * 0.122
        objs.append(add_cyl(col, f"HazardBeaconCageBar_{bi}_{gi}", 0.007, 0.007, 0.21, (gx, 1.44, gz), mat_rust, segs=6))
    return objs


def add_corrugated_guardrail(
    col: bpy.types.Collection,
    tag: str,
    y_beam: float,
    z_rail: float,
    x0: float,
    x1: float,
    mats: dict[str, bpy.types.Material],
) -> list[bpy.types.Object]:
    """Authentic double-wave extruded W-beam highway guardrail with flanged H-posts and offset blockouts."""
    objs: list[bpy.types.Object] = []
    mat_galv = mats["guardrail_galv"]
    mat_rust = mats["rusted_iron"]
    in_s = -1.0 if z_rail > 0 else 1.0  # inward road face direction

    # Extruded double-wave W-beam rail along X in [x0, x1]
    mesh = bpy.data.meshes.new(f"GuardrailWBeam_{tag}")
    bm = bmesh.new()
    # Profile (dz_offset_toward_road, dy_offset)
    w_prof = [
        (0.00, 0.155),
        (0.055 * in_s, 0.125),
        (0.055 * in_s, 0.055),
        (0.00, 0.000),
        (0.055 * in_s, -0.055),
        (0.055 * in_s, -0.125),
        (0.00, -0.155),
    ]
    nx = 14
    front_rows = []
    back_rows = []
    for xi in range(nx + 1):
        wx = x0 + (x1 - x0) * (xi / nx)
        fr, br = [], []
        for dz, dy in w_prof:
            fr.append(bm.verts.new(Vector((wx, -(z_rail + dz), y_beam + dy))))
            br.append(bm.verts.new(Vector((wx, -(z_rail + dz - 0.016 * in_s), y_beam + dy))))
        front_rows.append(fr)
        back_rows.append(br)
    np = len(w_prof)
    for xi in range(nx):
        for pi in range(np - 1):
            if in_s < 0:
                bm.faces.new((front_rows[xi][pi], front_rows[xi][pi + 1], front_rows[xi + 1][pi + 1], front_rows[xi + 1][pi]))
                bm.faces.new((back_rows[xi][pi], back_rows[xi + 1][pi], back_rows[xi + 1][pi + 1], back_rows[xi][pi + 1]))
            else:
                bm.faces.new((front_rows[xi][pi], front_rows[xi + 1][pi], front_rows[xi + 1][pi + 1], front_rows[xi][pi + 1]))
                bm.faces.new((back_rows[xi][pi], back_rows[xi][pi + 1], back_rows[xi + 1][pi + 1], back_rows[xi + 1][pi]))
        # Top and bottom longitudinal caps closing the W-beam profile
        bm.faces.new((front_rows[xi][0], front_rows[xi + 1][0], back_rows[xi + 1][0], back_rows[xi][0]))
        bm.faces.new((front_rows[xi][-1], back_rows[xi][-1], back_rows[xi + 1][-1], front_rows[xi + 1][-1]))
    # Cap X=0 and X=nx ends between front_rows and back_rows
    for pi in range(np - 1):
        bm.faces.new((front_rows[0][pi], back_rows[0][pi], back_rows[0][pi + 1], front_rows[0][pi + 1]))
        bm.faces.new((front_rows[nx][pi], front_rows[nx][pi + 1], back_rows[nx][pi + 1], back_rows[nx][pi]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()
    beam_obj = bpy.data.objects.new(f"GuardrailWBeam_{tag}", mesh)
    objs.append(link_obj(col, beam_obj, mat_galv, smooth=False))

    # Flanged H-beam posts & offset spacers
    for pi in range(4):
        gx = x0 + 0.35 + pi * ((x1 - x0 - 0.70) / 3.0)
        z_post = z_rail - 0.09 * in_s
        objs.append(add_box(col, f"GuardrailPostWeb_{tag}_{pi}", (0.04, 0.88, 0.12), (gx, 0.44, z_post), mat_rust, bevel_w=0.005))
        objs.append(add_box(col, f"GuardrailPostFlgF_{tag}_{pi}", (0.12, 0.88, 0.025), (gx, 0.44, z_post + 0.055), mat_rust, bevel_w=0.004))
        objs.append(add_box(col, f"GuardrailPostFlgB_{tag}_{pi}", (0.12, 0.88, 0.025), (gx, 0.44, z_post - 0.055), mat_rust, bevel_w=0.004))
        objs.append(add_box(col, f"GuardrailBlockout_{tag}_{pi}", (0.12, 0.24, 0.10), (gx, y_beam, z_rail - 0.04 * in_s), mat_galv, bevel_w=0.008))
    return objs


# ---------------------------------------------------------------------------
# A. Sculpted 3D Organic Mountain Cliff Massif Enclosing Portal + Grounded Snowdrifts
# ---------------------------------------------------------------------------
def build_cliff_massif_and_snow(
    col: bpy.types.Collection,
    mat_cliff: bpy.types.Material,
    mat_snow: bpy.types.Material,
) -> list[bpy.types.Object]:
    objs: list[bpy.types.Object] = []

    nu = 26
    nv = 64
    xs_u = [-19.0 + (30.5 * (i / (nu - 1)) ** 1.15) for i in range(nu)]
    mesh_c = bpy.data.meshes.new("MountainCliffMassifShell")
    bm = bmesh.new()
    grid_v: list[list[bmesh.types.BMVert]] = []

    for iu, gx_base in enumerate(xs_u):
        u_t = iu / (nu - 1)
        row: list[bmesh.types.BMVert] = []
        for iv in range(nv):
            v_t = iv / (nv - 1)
            ang = (v_t - 0.5) * math.pi
            spur_taper = max(0.0, (u_t - 0.56) / 0.44)
            if abs(ang) < 0.72:
                r_z = 8.0 + 2.4 * (1.0 - u_t)
                gx = gx_base - spur_taper * (1.0 - abs(ang) / 0.72) * 5.2
                crest_h = 10.55 + 5.3 * math.sin(min(1.0, max(0.0, (1.0 - u_t) * 1.15)) * math.pi * 0.72)
                if u_t < 0.25:
                    crest_h -= (0.25 - u_t) / 0.25 * 4.0
                base_y = crest_h
                gz = -math.sin(ang) * (r_z + abs(ang) * 7.2)
            else:
                side_s = -1.0 if ang > 0.0 else 1.0
                wall_p = (abs(ang) - 0.72) / (math.pi * 0.5 - 0.72)
                gz = side_s * (7.2 + (wall_p ** 1.18) * 20.5)
                gx = gx_base - (1.0 - wall_p) * spur_taper * 2.2
                shoulder_h = 11.1 + 4.4 * math.sin(u_t * math.pi)
                base_y = shoulder_h * (1.0 - wall_p ** 0.72) - 1.5 * (wall_p ** 1.35)

            s_fac = 1.0
            if gx > 4.2 and abs(gz) < 7.4 and base_y < 10.65:
                s_fac = 0.0
            crag = (ridged3(gx * 0.16 + 2.1, base_y * 0.16, gz * 0.16 - 4.7, 3) - 0.38) * 2.3
            strata = (fbm3(gx * 0.30 - 1.3, base_y * 0.44, gz * 0.30 + 3.1, 3) - 0.48) * 1.3
            strata_step = math.sin(base_y * 0.95 + fbm3(gx * 0.15, 0.0, gz * 0.15, 2) * 2.4) * 0.40
            disp = (crag + strata + strata_step) * s_fac

            fx = gx + disp * 0.30
            fy = base_y + max(disp * 0.42, -0.35)
            fz = gz + (-1.0 if gz < 0.0 else 1.0) * disp * 0.30

            # Smoothly pull MountainCliffMassifShell behind PortalCrownParapetCoping (X=5.52, Y=10.32) over portal face
            if abs(fz) < 8.5 and base_y < 11.4:
                edge_z = max(0.0, min(1.0, (8.5 - abs(fz)) / 2.2))
                edge_y = max(0.0, min(1.0, (11.4 - base_y) / 1.4))
                pull = edge_z * edge_y
                fx = fx * (1.0 - pull) + min(fx, 4.4) * pull
                fy = max(fy, 10.65 * pull)

            row.append(bm.verts.new(g2b(fx, fy, fz)))
        grid_v.append(row)

    for iu in range(nu - 1):
        for iv in range(nv - 1):
            bm.faces.new((grid_v[iu][iv], grid_v[iu + 1][iv], grid_v[iu + 1][iv + 1], grid_v[iu][iv + 1]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bm.to_mesh(mesh_c)
    bm.free()
    shell_obj = bpy.data.objects.new("MountainCliffMassifShell", mesh_c)
    objs.append(link_obj(col, shell_obj, mat_cliff, smooth=True))

    # 15 Sculpted Organic Granite Cliff Crags & Rock-Cut Canyon Walls (grounded below grade with flared skirts!)
    crag_specs = [
        ("CliffBrowCrag_0", (4.8, 12.4, -5.6), (2.2, 1.5, 2.8), (8.0, 14.0, -10.0), 11.1),
        ("CliffBrowCrag_1", (4.6, 12.5, -1.6), (2.0, 1.4, 2.5), (-6.0, -9.0, 10.0), 12.4),
        ("CliffBrowCrag_2", (4.7, 12.6, 2.4), (2.1, 1.4, 2.6), (11.0, 6.0, -8.0), 13.7),
        ("CliffBrowCrag_3", (4.8, 12.3, 5.8), (2.3, 1.5, 2.8), (-9.0, 18.0, 9.0), 14.9),
        ("CliffUpperRidge_0", (0.2, 14.2, -7.8), (4.6, 2.6, 5.2), (10.0, -14.0, 6.0), 16.2),
        ("CliffUpperRidge_1", (-1.5, 14.7, 0.0), (5.0, 2.8, 5.8), (-7.0, 8.0, -8.0), 17.5),
        ("CliffUpperRidge_2", (0.2, 14.3, 8.2), (4.6, 2.6, 5.2), (9.0, 22.0, 8.0), 18.8),
        ("CanyonWall_N0", (7.4, 3.4, -9.4), (2.6, 5.4, 2.9), (5.0, -18.0, 7.0), 21.3),
        ("CanyonWall_N1", (9.6, 2.2, -11.8), (2.8, 4.8, 3.1), (-8.0, -24.0, -5.0), 22.6),
        ("CanyonWall_N2", (11.6, 1.1, -14.4), (3.0, 3.8, 3.3), (10.0, -12.0, 9.0), 23.9),
        ("CanyonWall_N3", (4.6, 7.2, -12.8), (3.6, 4.6, 3.9), (-4.0, 11.0, -8.0), 25.1),
        ("CanyonWall_S0", (7.4, 3.5, 9.4), (2.6, 5.4, 2.9), (-6.0, 16.0, -9.0), 26.4),
        ("CanyonWall_S1", (9.8, 2.3, 11.8), (2.8, 4.8, 3.1), (9.0, 26.0, 6.0), 27.7),
        ("CanyonWall_S2", (11.9, 1.1, 14.6), (3.0, 3.8, 3.3), (-11.0, 14.0, -7.0), 29.0),
        ("CanyonWall_S3", (4.8, 7.3, 12.9), (3.6, 4.6, 3.9), (6.0, -13.0, 8.0), 30.3),
    ]
    for cname, cpos, csc, crot, cseed in crag_specs:
        is_hero_fg = cname.startswith("CanyonWall_") or cname.startswith("CliffBrowCrag_")
        objs.append(add_sculpted_boulder(
            col, cname, cpos, csc, crot, cseed,
            mat_cliff, subdivs=4 if is_hero_fg else 3, sharp_cleavage=True, smooth=True, ground_skirt=True
        ))

    # 4 Grounded Organic Wind-Packed Snowdrifts nestled strictly along outer cliff bases (|Z| >= 6.4, edge sunk -0.14m below grade!)
    drift_specs = [
        ("FlankSnowdrift_N0", (9.2, -8.2), 3.4, 2.4, 0.72, 71.2),
        ("FlankSnowdrift_N1", (13.4, -9.8), 3.8, 2.8, 0.65, 74.5),
        ("FlankSnowdrift_S0", (9.4, 8.4), 3.4, 2.4, 0.74, 78.1),
        ("FlankSnowdrift_S1", (14.2, 10.6), 3.6, 2.7, 0.58, 82.4),
    ]
    for dname, (dx, dz), rx, rz, d_h, dseed in drift_specs:
        dm = bpy.data.meshes.new(dname)
        dbm = bmesh.new()
        nr, nc = 14, 14
        dv: list[list[bmesh.types.BMVert]] = []
        for ir in range(nr + 1):
            row_d = []
            ux = (ir / nr) * 2.0 - 1.0
            for ic in range(nc + 1):
                uz = (ic / nc) * 2.0 - 1.0
                r2 = min(1.0, ux * ux + uz * uz)
                edge = (1.0 - r2) ** 1.4
                n_val = fbm3(ux * 2.2 + dseed, uz * 2.2 - dseed, dseed, 2)
                y_d = -0.14 + (d_h + 0.14) * edge * (0.76 + 0.42 * n_val)
                row_d.append(dbm.verts.new(g2b(dx + ux * rx, y_d, dz + uz * rz)))
            dv.append(row_d)
        for ir in range(nr):
            for ic in range(nc):
                dbm.faces.new((dv[ir][ic], dv[ir][ic + 1], dv[ir + 1][ic + 1], dv[ir + 1][ic]))
        bmesh.ops.recalc_face_normals(dbm, faces=dbm.faces)
        dbm.normal_update()
        dbm.to_mesh(dm)
        dbm.free()
        d_obj = bpy.data.objects.new(dname, dm)
        objs.append(link_obj(col, d_obj, mat_snow, smooth=True))

    return objs


# ---------------------------------------------------------------------------
# B. Monolithic 1978 Soviet Tunnel Portal & Deep Vaulted Interior Bore
# ---------------------------------------------------------------------------
def build_portal_and_interior_bore(col: bpy.types.Collection, mats: dict[str, bpy.types.Material]) -> list[bpy.types.Object]:
    objs: list[bpy.types.Object] = []
    mat_conc = mats["concrete_dark"]
    mat_pre = mats["precast_concrete"]
    mat_steel = mats["forged_steel"]
    mat_rust = mats["rusted_iron"]
    mat_red = mats["alarm_red"]
    mat_brass = mats["brass"]
    mat_plaque = mats["plaque_pad"]
    mat_lamp = mats["lamp_lens"]
    mat_flicker = mats["lamp_lens_flicker"]

    # 1. Deep Vaulted Interior Concrete Tunnel Lining Shell (X = -11.5 .. +6.2, Span 11.2m, Crown Y=7.35m)
    mesh_bore = bpy.data.meshes.new("TunnelInteriorVaultShell")
    bm = bmesh.new()
    arch_segs = 26
    x_stations = [-11.5, -8.5, -5.5, -2.5, 0.5, 3.5, 6.2]
    r_w = 5.60
    h_spring = 3.25
    h_crown = 4.10

    inner_rings: list[list[bmesh.types.BMVert]] = []
    outer_rings: list[list[bmesh.types.BMVert]] = []
    for xs in x_stations:
        r_in, r_out = [], []
        pts_yz: list[tuple[float, float]] = [(-r_w, 0.0)]
        for si in range(arch_segs + 1):
            a = math.pi * (1.0 - si / arch_segs)
            pz = math.cos(a) * r_w
            py = h_spring + math.sin(a) * h_crown
            pts_yz.append((pz, py))
        pts_yz.append((r_w, 0.0))

        for pz, py in pts_yz:
            r_in.append(bm.verts.new(g2b(xs, py, pz)))
            out_z = pz + (0.65 if pz > 0.2 else (-0.65 if pz < -0.2 else 0.0))
            out_y = py + (0.65 if py > h_spring * 0.5 else 0.0)
            r_out.append(bm.verts.new(g2b(xs, out_y, out_z)))
        inner_rings.append(r_in)
        outer_rings.append(r_out)

    n_prof = len(inner_rings[0])
    for xi in range(len(x_stations) - 1):
        for pi in range(n_prof - 1):
            bm.faces.new((inner_rings[xi][pi], inner_rings[xi][pi + 1], inner_rings[xi + 1][pi + 1], inner_rings[xi + 1][pi]))
            bm.faces.new((outer_rings[xi][pi], outer_rings[xi + 1][pi], outer_rings[xi + 1][pi + 1], outer_rings[xi][pi + 1]))

    back_floor = bm.verts.new(g2b(-11.5, 0.0, 0.0))
    for pi in range(n_prof - 1):
        bm.faces.new((inner_rings[0][pi], back_floor, inner_rings[0][pi + 1]))

    bm.normal_update()
    bm.to_mesh(mesh_bore)
    bm.free()
    bore_obj = bpy.data.objects.new("TunnelInteriorVaultShell", mesh_bore)
    objs.append(link_obj(col, bore_obj, mat_conc, smooth=True))

    # 2. 10 Heavy Arched Precast Concrete Tunnel Ribs + Raised Side Maintenance Walkways
    for ri in range(10):
        rx = -10.2 + ri * 1.72
        for si in range(16):
            a0 = math.pi * (si / 16.0)
            a1 = math.pi * ((si + 1) / 16.0)
            am = 0.5 * (a0 + a1)
            pz = math.cos(am) * (r_w - 0.16)
            py = h_spring + math.sin(am) * (h_crown - 0.16)
            seg_len = math.hypot(
                (math.cos(a1) - math.cos(a0)) * r_w,
                (math.sin(a1) - math.sin(a0)) * h_crown
            ) + 0.08
            tilt_x = math.degrees(math.atan2((math.cos(a1) - math.cos(a0)) * r_w, (math.sin(a1) - math.sin(a0)) * h_crown))
            objs.append(add_box(
                col, f"VaultRib_{ri}_{si}", (0.34, 0.36, seg_len),
                (rx, py, pz), mat_pre, (tilt_x + 90.0, 0.0, 0.0), bevel_w=0.02
            ))
        for sz in (-1.0, 1.0):
            objs.append(add_box(
                col, f"VaultPilaster_{ri}_{'N' if sz < 0 else 'S'}",
                (0.34, h_spring + 0.1, 0.38), (rx, h_spring * 0.5, sz * (r_w - 0.16)),
                mat_pre, bevel_w=0.02
            ))

    for sz in (-1.0, 1.0):
        tag = "N" if sz < 0 else "S"
        objs.append(add_box(col, f"TunnelWalkwayCurb_{tag}", (18.2, 0.48, 0.92), (-2.4, 0.24, sz * 5.05), mat_pre, bevel_w=0.03))
        objs.append(add_box(col, f"TunnelCableTray_{tag}", (17.5, 0.14, 0.24), (-2.2, 2.95, sz * 5.38), mat_rust, bevel_w=0.01))
        for ci in range(4):
            objs.append(add_cyl(
                col, f"ConduitPipe_{tag}_{ci}", 0.045, 0.045, 17.5,
                (-2.2, 2.52 + (ci % 2) * 0.18, sz * 5.42),
                mat_steel if ci < 2 else mat_rust, segs=8, rot_deg=(0.0, 0.0, 90.0)
            ))

    objs.append(add_box(col, "TunnelBoreAsphaltBed", (18.5, 0.24, 9.6), (-2.4, -0.10, 0.0), mat_conc, bevel_w=0.0))

    # 3. Monolithic 1978 Brutalist Concrete Portal Headwall (X=4.6..6.48, piers & stepped arch + crown fracture!)
    for sz in (-1.0, 1.0):
        tag = "N" if sz < 0 else "S"
        objs.append(add_box(col, f"PortalMainPier_{tag}", (2.15, 10.25, 2.95), (5.42, 5.12, sz * 6.95), mat_pre, bevel_w=0.045))
        objs.append(add_box(col, f"PortalPilasterRib_{tag}", (0.48, 10.30, 0.98), (6.52, 5.15, sz * 6.20), mat_pre, bevel_w=0.035))
        objs.append(add_box(col, f"PortalWingWall_{tag}", (1.55, 7.60, 7.20), (5.10, 3.80, sz * 10.60),
                            mat_pre, (0.0, sz * -18.0, 0.0), bevel_w=0.04))
        objs.append(add_box(col, f"PortalWingCap_{tag}", (1.75, 0.34, 7.40), (5.10, 7.72, sz * 10.60),
                            mat_conc, (0.0, sz * -18.0, 0.0), bevel_w=0.03))
        objs.append(add_box(col, f"PortalPierPlinth_{tag}", (2.45, 0.95, 3.25), (5.52, 0.47, sz * 6.95), mat_conc, bevel_w=0.04))

    objs.append(add_box(col, "PortalUpperHeaderBeam", (2.10, 2.85, 16.8), (5.42, 8.85, 0.0), mat_pre, bevel_w=0.045))
    objs.append(add_box(col, "PortalCrownParapetCoping", (2.48, 0.44, 17.3), (5.52, 10.32, 0.0), mat_conc, bevel_w=0.035))

    for ai in range(22):
        a = math.pi * ((ai + 0.5) / 22.0)
        pz = math.cos(a) * 5.88
        py = h_spring + math.sin(a) * 4.25
        if ai in (12, 13, 14):
            continue
        ang_deg = math.degrees(a)
        objs.append(add_box(
            col, f"PortalVoussoir_{ai}", (0.58, 0.92, 0.96),
            (6.48, py, pz), mat_conc, (90.0 - ang_deg, 0.0, 0.0), bevel_w=0.025
        ))
        if py < 7.20:
            fill_h = max(0.3, 7.30 - py)
            objs.append(add_box(
                col, f"PortalSpandrelFill_{ai}", (1.85, fill_h, 0.95),
                (5.48, py + fill_h * 0.5, pz), mat_pre, bevel_w=0.02
            ))

    crown_rebar_pts = [
        [(5.9, 7.45, -2.1), (6.1, 6.75, -1.9), (6.3, 6.15, -1.55)],
        [(5.6, 7.50, -1.6), (5.8, 6.60, -1.45), (5.95, 5.85, -1.10)],
        [(6.1, 7.48, -1.2), (6.35, 6.80, -0.95), (6.50, 6.30, -0.70)],
        [(5.5, 7.52, -0.85), (5.75, 6.55, -0.60), (6.05, 5.95, -0.35)],
        [(5.8, 7.48, -0.45), (6.15, 6.85, -0.25), (6.40, 6.20, 0.05)],
        [(5.2, 7.30, -2.45), (5.45, 6.45, -2.25), (5.70, 5.75, -1.85)],
        [(4.9, 7.35, -1.35), (5.15, 6.25, -1.10), (5.45, 5.55, -0.90)],
        [(5.0, 7.38, -0.65), (5.25, 6.35, -0.50), (5.55, 5.65, -0.30)],
    ]
    for rbi, rpts in enumerate(crown_rebar_pts):
        objs.append(add_curved_rebar(col, f"CrownShatteredRebar_{rbi}", rpts, 0.026, mat_rust, segs=7))
    objs.append(add_sculpted_boulder(col, "CrownSpalledConcreteChunk_0", (6.15, 7.22, -2.65), (0.72, 0.45, 0.65), (12, -18, 22), 55.1, mat_conc, subdivs=2))
    objs.append(add_sculpted_boulder(col, "CrownSpalledConcreteChunk_1", (6.05, 7.34, -0.15), (0.65, 0.42, 0.58), (-14, 15, -18), 56.3, mat_conc, subdivs=2))

    # 4. Exact Flush Portal Frieze Plaque Frame (front face at local X=6.58, center Y=8.48, Z=0.0) & 3D Red Star Emblem
    objs.append(add_box(col, "PortalFriezeBezel", (0.20, 1.06, 7.34), (6.48, 8.48, 0.0), mat_steel, bevel_w=0.02))
    objs.append(add_box(col, "PortalFriezePlaquePad", (0.12, 0.92, 7.12), (6.52, 8.48, 0.0), mat_plaque, bevel_w=0.01))
    for ri in range(10):
        rz = -3.42 + ri * 0.76
        for ry in (8.01, 8.95):
            objs.append(add_cyl(col, f"FriezeRivet_{ri}_{int(ry*10)}", 0.028, 0.028, 0.05,
                                (6.59, ry, rz), mat_brass, segs=6, rot_deg=(0.0, 0.0, 90.0), smooth=False))

    objs.append(add_cyl(col, "StarMedallionRing", 0.54, 0.54, 0.14, (6.56, 9.52, 0.0), mat_brass, segs=24, rot_deg=(0.0, 0.0, 90.0)))
    objs.append(add_cyl(col, "StarMedallionBack", 0.45, 0.45, 0.16, (6.58, 9.52, 0.0), mat_plaque, segs=20, rot_deg=(0.0, 0.0, 90.0)))
    for si in range(5):
        ang = math.radians(90.0 + si * 72.0)
        sz_p = math.cos(ang) * 0.18
        sy_p = 9.52 + math.sin(ang) * 0.18
        objs.append(add_box(col, f"SovietStarRay_{si}", (0.14, 0.36, 0.11),
                            (6.65, sy_p, sz_p), mat_red, (si * 72.0, 0.0, 0.0), bevel_w=0.01))

    # 5. Dangling Crooked Front Sodium Bore Lamp + 2 Deeper Vault Fixtures
    objs.append(add_cyl(col, "DanglingLampChain", 0.022, 0.022, 1.75, (3.85, 6.45, -0.55), mat_rust, segs=8, rot_deg=(16.0, 0.0, -8.0)))
    objs.append(add_box(col, "DanglingLampHood", (0.85, 0.16, 0.34), (3.80, 5.62, -0.35), mat_steel, (26.0, 12.0, -32.0), bevel_w=0.02))
    objs.append(add_box(col, "DanglingLampBulbLens", (0.72, 0.11, 0.22), (3.80, 5.51, -0.35), mat_flicker, (26.0, 12.0, -32.0), bevel_w=0.01))
    for li, lx in enumerate((-0.4, -4.8)):
        objs.append(add_box(col, f"DeepBoreLampHood_{li}", (0.82, 0.15, 0.32), (lx, 7.10, 0.0), mat_steel, bevel_w=0.02))
        objs.append(add_box(col, f"DeepBoreLampBulb_{li}", (0.70, 0.10, 0.20), (lx, 7.00, 0.0), mat_lamp, bevel_w=0.01))

    # 6. Sheared Hanging Ventilation Duct on South Tunnel Throat
    objs.append(add_cyl(col, "ShearedVentDuct_Upper", 0.38, 0.38, 3.8, (-1.8, 5.45, 3.55),
                        mat_steel, segs=14, rot_deg=(0.0, 0.0, 90.0)))
    objs.append(add_cyl(col, "ShearedVentDuct_Bent", 0.36, 0.34, 2.6, (0.9, 4.90, 3.35),
                        mat_rust, segs=14, rot_deg=(-14.0, 0.0, 62.0)))

    return objs


# ---------------------------------------------------------------------------
# C. Dramatic Organic Rockslide & Shattered Vault Collapse
# ---------------------------------------------------------------------------
def build_collapse_rockslide(col: bpy.types.Collection, mats: dict[str, bpy.types.Material]) -> list[bpy.types.Object]:
    objs: list[bpy.types.Object] = []
    mat_rock = mats["granite_rock"]
    mat_cliff = mats["cliff_rock"]
    mat_conc = mats["concrete_dark"]
    mat_pre = mats["precast_concrete"]
    mat_rust = mats["rusted_iron"]

    rng = random.Random(198404)

    # 55 cleaved granite boulders piled inside tunnel mouth & forward toe
    for bi in range(55):
        if bi < 16:
            bx = rng.uniform(-1.0, 4.2)
            bz = rng.uniform(-4.6, 4.6)
            max_h = 5.45 - abs(bz) * 0.22
            by = rng.uniform(0.7, max(1.4, max_h))
            sc_base = rng.uniform(1.15, 2.05)
        elif bi < 38:
            bx = rng.uniform(3.6, 8.2)
            bz = rng.uniform(-4.8, 4.8)
            t_x = (bx - 3.6) / 4.6
            by = rng.uniform(0.5, max(1.1, (4.8 - t_x * 2.6) - abs(bz) * 0.20))
            sc_base = rng.uniform(0.85, 1.65)
        else:
            bx = rng.uniform(7.6, 10.9)
            bz = rng.uniform(-4.9, 4.9)
            by = rng.uniform(0.28, 1.45)
            sc_base = rng.uniform(0.55, 1.12)

        bsc = (
            sc_base * rng.uniform(0.82, 1.32),
            sc_base * rng.uniform(0.62, 1.08),
            sc_base * rng.uniform(0.82, 1.32),
        )
        brot = (rng.uniform(-45, 45), rng.uniform(0, 360), rng.uniform(-45, 45))
        # Sheltered tunnel rockslide uses mat_rock (zero snow) and smooth=True for organic fractured ledges
        objs.append(add_sculpted_boulder(
            col, f"CollapseBoulder_{bi}", (bx, by, bz), bsc, brot,
            100.0 + bi * 3.17, mat_rock,
            subdivs=3, sharp_cleavage=True, smooth=True
        ))

    # 22 Smaller Angular Scree Stones spilling past the toe around barricades (clear of drums, tripods & sandbags)
    clear_spots = (
        (13.20, -1.05),
        (13.25, 4.78),
        (12.25, -0.45),
        (12.35, 2.65),
        (12.90, -3.84),
        (12.32, 3.84),
    )
    for si in range(22):
        sx = rng.uniform(9.8, 13.6)
        sz = rng.uniform(-5.4, 5.4)
        ss = rng.uniform(0.22, 0.52)
        if any(math.hypot(sx - cx, sz - cz) < 0.85 for cx, cz in clear_spots):
            continue
        objs.append(add_sculpted_boulder(
            col, f"ScreeRock_{si}", (sx, ss * 0.42, sz),
            (ss * rng.uniform(0.9, 1.4), ss * 0.68, ss * rng.uniform(0.8, 1.3)),
            (rng.uniform(-35, 35), rng.uniform(0, 360), rng.uniform(-35, 35)),
            300.0 + si * 2.31, mat_rock, subdivs=2, sharp_cleavage=True, smooth=True
        ))

    # 4 Fractured Reinforced-Concrete Ceiling Arch Slabs Pitched Dramatically Across Collapse
    slab_specs = [
        ("CollapsedCeilingSlab_0", 4.1, 4.6, 0.44, (4.8, 3.65, -1.6), (-18.0, 14.0, -34.0), 401.2),
        ("CollapsedCeilingSlab_1", 3.8, 4.2, 0.42, (5.9, 3.15, 1.9), (22.0, -16.0, -28.0), 408.7),
        ("CollapsedCeilingSlab_2", 3.2, 3.5, 0.38, (7.6, 1.75, -0.4), (8.0, 9.0, -24.0), 415.3),
        ("CollapsedCeilingSlab_3", 2.9, 3.1, 0.36, (2.2, 4.40, 0.6), (-12.0, -11.0, 31.0), 421.9),
    ]
    for sl_name, w, l, t, spos, srot, sseed in slab_specs:
        objs.append(add_fractured_slab(col, sl_name, w, l, t, spos, srot, sseed, mat_pre if int(sseed) % 2 == 0 else mat_conc))

    slab_rebar = [
        [(5.6, 4.2, -2.0), (6.3, 4.85, -1.6), (7.0, 5.25, -1.25)],
        [(5.9, 4.0, -1.1), (6.7, 4.55, -0.8), (7.3, 4.80, -0.45)],
        [(6.3, 3.6, 1.4), (7.1, 4.30, 1.85), (7.6, 4.55, 2.2)],
        [(6.5, 3.4, 2.3), (7.4, 4.05, 2.7), (7.9, 4.20, 3.0)],
        [(7.8, 2.2, -0.6), (8.6, 2.90, -0.2), (9.1, 3.05, 0.1)],
        [(4.2, 4.6, 0.3), (4.8, 5.45, 0.6), (5.3, 5.95, 0.8)],
    ]
    for sri, srpts in enumerate(slab_rebar):
        objs.append(add_curved_rebar(col, f"SlabBentRebar_{sri}", srpts, 0.025, mat_rust, segs=7))

    # 2 Crushed Twisted Steel I-Beam Tunnel Ribs Buckled Across Mouth
    objs.append(add_curved_rebar(
        col, "BuckledSteelArchRib_S",
        [(5.2, 0.4, 4.9), (6.1, 2.2, 3.9), (6.6, 3.1, 2.2), (7.3, 2.3, 0.8), (8.6, 0.7, 0.2)],
        0.13, mat_rust, segs=6
    ))
    objs.append(add_curved_rebar(
        col, "BuckledSteelArchRib_N",
        [(5.4, 0.5, -4.8), (6.2, 2.8, -3.5), (6.7, 3.9, -1.8), (6.0, 3.1, -0.5)],
        0.13, mat_rust, segs=6
    ))

    return objs


# ---------------------------------------------------------------------------
# D. 1984 Soviet Emergency Roadblock, Billboard Frame & Floodlight Mast
# ---------------------------------------------------------------------------
def build_roadblock_and_mast(col: bpy.types.Collection, mats: dict[str, bpy.types.Material]) -> list[bpy.types.Object]:
    objs: list[bpy.types.Object] = []
    mat_conc = mats["concrete_dark"]
    mat_steel = mats["forged_steel"]
    mat_rust = mats["rusted_iron"]
    mat_olive = mats["enamel_olive"]
    mat_yellow = mats["hazard_yellow"]
    mat_red = mats["alarm_red"]
    mat_plaque = mats["plaque_pad"]
    mat_lamp = mats["lamp_lens"]
    mat_burlap = mats["burlap_sandbag"]
    mat_twine = mats["burlap_twine"]
    mat_drum_g = mats["drum_olive_rust"]
    mat_drum_r = mats["drum_rust_red"]

    # 1. 4 Sculpted Sloped New-Jersey Concrete Barriers across threshold (Z=-4.4..+4.4)
    barrier_specs = [
        (11.35, -3.65, 6.0, False),
        (11.32, -1.35, -3.0, True),   # matches JerseyStencilMount exact coordinates!
        (11.42, 0.95, 2.0, False),
        (11.55, 3.25, -7.0, False),
    ]
    for bi, (bx, bz, byaw, has_stencil) in enumerate(barrier_specs):
        smat = mat_yellow if bi % 2 == 0 else mat_red
        objs.extend(add_detailed_jersey_barrier(col, f"JerseyBarrier_{bi}", bx, bz, byaw, smat, has_stencil, mats))

    # 2. Twin Detailed Sawhorse Barricades + 3-Leg Hazard Beacon Tripods at (12.25, 1.44, -0.45) & (12.35, 1.44, 2.65)
    for shi, (sx, sz, syaw) in enumerate(((12.55, -2.15, 6.0), (12.55, 1.35, -5.0))):
        objs.extend(add_detailed_sawhorse(col, f"Sawhorse_{shi}", sx, sz, syaw, mats))

    for bi, (bx, bz) in enumerate(((12.25, -0.45), (12.35, 2.65))):
        objs.extend(add_detailed_beacon_tripod(col, bi, bx, bz, mats))

    # 3. Hero Parody Roadblock Billboard Frame at exact local (12.60, 0.0, -4.30), rot_y=-18 deg
    b_cx, b_cz, b_yaw = 12.60, -4.30, -18.0
    b_rad = math.radians(b_yaw)

    def m2l(mx: float, my: float, mz: float) -> tuple[float, float, float]:
        wx = b_cx + mx * math.cos(b_rad) + mz * math.sin(b_rad)
        wz = b_cz - mx * math.sin(b_rad) + mz * math.cos(b_rad)
        return (wx, my, wz)

    for sz in (-2.05, 2.05):
        objs.append(add_box(col, f"BillboardFooting_{int(sz*10)}", (0.58, 0.34, 0.58), m2l(0.0, 0.17, sz), mat_conc, (0.0, b_yaw, 0.0), bevel_w=0.03))
        objs.append(add_box(col, f"BillboardPost_{int(sz*10)}", (0.18, 4.05, 0.18), m2l(-0.14, 2.02, sz), mat_rust, (0.0, b_yaw, 0.0), bevel_w=0.015))
        objs.append(add_box(col, f"BillboardBrace_{int(sz*10)}", (0.10, 1.85, 0.10), m2l(-0.62, 0.92, sz), mat_rust, (0.0, b_yaw, -28.0), bevel_w=0.01))

    objs.append(add_box(col, "BillboardMainBackingPlate", (0.10, 2.48, 4.74), m2l(0.015, 2.74, 0.0), mat_plaque, (0.0, b_yaw, 0.0), bevel_w=0.015))
    objs.append(add_box(col, "BillboardHeaderBand", (0.04, 0.38, 4.64), m2l(0.068, 3.68, 0.0), mat_red, (0.0, b_yaw, 0.0), bevel_w=0.008))
    objs.append(add_box(col, "BillboardFrameTop", (0.28, 0.16, 4.92), m2l(0.10, 4.00, 0.0), mat_steel, (0.0, b_yaw, 0.0), bevel_w=0.015))
    objs.append(add_box(col, "BillboardFrameBot", (0.18, 0.14, 4.92), m2l(0.05, 1.46, 0.0), mat_steel, (0.0, b_yaw, 0.0), bevel_w=0.015))
    for sz in (-2.41, 2.41):
        objs.append(add_box(col, f"BillboardFrameSide_{int(sz*10)}", (0.18, 2.62, 0.14), m2l(0.05, 2.74, sz), mat_steel, (0.0, b_yaw, 0.0), bevel_w=0.015))
    for lsz in (-1.35, 1.35):
        objs.append(add_cyl(col, f"BillboardLampArm_{int(lsz*10)}", 0.03, 0.03, 1.15, m2l(0.55, 4.12, lsz), mat_steel, segs=8, rot_deg=(0.0, b_yaw, 72.0)))
        objs.append(add_cyl(col, f"BillboardLampShade_{int(lsz*10)}", 0.16, 0.08, 0.18, m2l(1.08, 3.96, lsz), mat_olive, segs=16, rot_deg=(0.0, b_yaw, -24.0)))
        objs.append(add_cyl(col, f"BillboardLampBulb_{int(lsz*10)}", 0.11, 0.11, 0.06, m2l(1.04, 3.88, lsz), mat_lamp, segs=12, rot_deg=(0.0, b_yaw, -24.0)))

    # 4. Tightly Interlocked Double-Course Brick-Bond Burlap Sandbag Stacks & Dented 32-Seg 200L Oil Drums
    rng_sb = random.Random(8404)
    # Each stack: 9 bags (5 bottom, 3 middle, 1 top cap) with alternating tied necks & zero gaps
    south_stack_specs = [
        (0, 12.14, 0.068, 3.32, 0.0),
        (0, 12.14, 0.068, 3.84, 180.0),
        (0, 12.14, 0.068, 4.36, 0.0),
        (0, 12.48, 0.068, 3.58, 180.0),
        (0, 12.48, 0.068, 4.10, 0.0),
        (1, 12.17, 0.200, 3.58, 180.0),
        (1, 12.17, 0.200, 4.10, 0.0),
        (1, 12.49, 0.198, 3.84, 180.0),
        (2, 12.22, 0.330, 3.84, 0.0),
    ]
    north_stack_specs = [
        (0, 12.74, 0.068, -3.32, 180.0),
        (0, 12.74, 0.068, -3.84, 0.0),
        (0, 12.74, 0.068, -4.36, 180.0),
        (0, 13.08, 0.068, -3.58, 0.0),
        (0, 13.08, 0.068, -4.10, 180.0),
        (1, 12.77, 0.200, -3.58, 0.0),
        (1, 12.77, 0.200, -4.10, 180.0),
        (1, 13.09, 0.198, -3.84, 0.0),
        (2, 12.82, 0.330, -3.84, 180.0),
    ]
    for pile_i, stack_list in enumerate((north_stack_specs, south_stack_specs)):
        for bi, (row_y, sb_x, sb_y, sb_z, base_yaw) in enumerate(stack_list):
            jx = rng_sb.uniform(-0.012, 0.012)
            jz = rng_sb.uniform(-0.014, 0.014)
            rot_p = (
                rng_sb.uniform(-2.5, 2.5),
                base_yaw + rng_sb.uniform(-5.5, 5.5),
                rng_sb.uniform(-2.5, 2.5),
            )
            objs.extend(add_organic_sandbag(
                col, f"RoadblockSandbag_{pile_i}_{row_y}_{bi}",
                (0.35, 0.165, 0.60), (sb_x + jx, sb_y, sb_z + jz),
                rot_p, 600.0 + pile_i * 50.0 + bi * 5.7, mat_burlap, mat_twine
            ))

    objs.extend(add_dented_oil_drum(col, "OilDrum_Rust_0", (13.20, 0.0, -1.05), 24.0, 701.2, mat_drum_r, mat_steel))
    objs.extend(add_dented_oil_drum(col, "OilDrum_Olive_1", (13.25, 0.0, 4.78), -38.0, 715.8, mat_drum_g, mat_steel))

    # 5. Authentic Extruded W-Beam Guardrails framing flanks into Rock Cut
    for sz in (-1.0, 1.0):
        tag = "N" if sz < 0 else "S"
        objs.extend(add_corrugated_guardrail(col, tag, 0.62, sz * 5.60, 8.2, 14.8, mats))

    # 6. 7.8m Lattice Steel Sodium Floodlight Truss Mast on South Shoulder (13.8, 0.0, +7.2)
    mx, mz = 13.8, 7.2
    objs.append(add_box(col, "FloodMastConcreteBase", (1.20, 0.46, 1.20), (mx, 0.23, mz), mat_conc, bevel_w=0.03))
    objs.append(add_box(col, "FloodMastSteelCollar", (0.76, 0.12, 0.76), (mx, 0.48, mz), mat_steel, bevel_w=0.02))
    leg_offs = ((-0.24, -0.24), (0.24, -0.24), (-0.24, 0.24), (0.24, 0.24))
    for li, (ox, oz) in enumerate(leg_offs):
        objs.append(add_cyl(col, f"FloodMastCornerLeg_{li}", 0.042, 0.034, 7.15, (mx + ox, 4.02, mz + oz), mat_rust, segs=8))
    for ti in range(9):
        ty = 0.95 + ti * 0.82
        objs.append(add_box(col, f"FloodMastRingN_{ti}", (0.50, 0.04, 0.04), (mx, ty, mz - 0.24), mat_steel, bevel_w=0.005))
        objs.append(add_box(col, f"FloodMastRingS_{ti}", (0.50, 0.04, 0.04), (mx, ty, mz + 0.24), mat_steel, bevel_w=0.005))
        objs.append(add_box(col, f"FloodMastRingW_{ti}", (0.04, 0.04, 0.50), (mx - 0.24, ty, mz), mat_steel, bevel_w=0.005))
        objs.append(add_box(col, f"FloodMastRingE_{ti}", (0.04, 0.04, 0.50), (mx + 0.24, ty, mz), mat_steel, bevel_w=0.005))
    objs.append(add_box(col, "FloodMastCrossbar", (0.14, 0.14, 1.35), (mx - 0.12, 7.62, mz - 0.15), mat_steel, (0.0, -40.0, 0.0), bevel_w=0.015))
    for fi, f_off in enumerate((-0.42, 0.42)):
        fx = mx - 0.30 + f_off * 0.64
        fz = mz - 0.30 - f_off * 0.76
        objs.append(add_box(col, f"FloodHeadHousing_{fi}", (0.42, 0.32, 0.46), (fx, 7.72, fz), mat_olive, (18.0, -42.0, 0.0), bevel_w=0.02))
        objs.append(add_box(col, f"FloodHeadLens_{fi}", (0.10, 0.24, 0.38), (fx - 0.15, 7.64, fz - 0.14), mat_lamp, (18.0, -42.0, 0.0), bevel_w=0.01))

    return objs


def add_pine_snags_on_cliff(col: bpy.types.Collection, mat_bark: bpy.types.Material) -> list[bpy.types.Object]:
    """Wind-bent gnarled curved taiga deadwood snags gripping upper granite ridges above Tunnel No. 4."""
    objs: list[bpy.types.Object] = []
    snags = [
        (3.8, 11.1, -10.5, 4.6, 0.45, -0.35),
        (1.6, 13.4, -6.5, 5.2, -0.32, 0.52),
        (1.4, 13.7, 7.0, 4.9, 0.38, 0.44),
        (4.0, 11.3, 11.2, 4.4, -0.48, -0.28),
    ]
    for si, (tx, ty, tz, h, lean_x, lean_z) in enumerate(snags):
        trunk_pts = [
            (tx, ty - 0.25, tz),
            (tx + lean_x * 0.25, ty + h * 0.32, tz + lean_z * 0.18),
            (tx + lean_x * 0.68, ty + h * 0.68, tz + lean_z * 0.56),
            (tx + lean_x * 1.15, ty + h, tz + lean_z * 1.05),
        ]
        objs.append(add_curved_tube(col, f"CliffSnagTrunk_{si}", trunk_pts, 0.22, 0.04, mat_bark, segs=10))
        for bi in range(4):
            bt = 0.42 + bi * 0.16
            bx0 = tx + lean_x * (bt * 1.1)
            by0 = ty + h * bt
            bz0 = tz + lean_z * (bt * 0.95)
            ang = math.radians(si * 74.0 + bi * 98.0)
            blen = 1.45 - bi * 0.20
            b_pts = [
                (bx0, by0, bz0),
                (bx0 + math.cos(ang) * blen * 0.52, by0 + blen * 0.22, bz0 + math.sin(ang) * blen * 0.52),
                (bx0 + math.cos(ang + 0.22) * blen, by0 + blen * 0.12, bz0 + math.sin(ang + 0.22) * blen),
            ]
            objs.append(add_curved_tube(col, f"CliffSnagLimb_{si}_{bi}", b_pts, 0.068, 0.015, mat_bark, segs=6))
    return objs


def verify_glb_contract(glb_path: str) -> None:
    """Assert zero missing UVs, zero missing tangents, and zero doubleSided materials in exported GLB."""
    with open(glb_path, "rb") as f:
        magic, version, total_len = struct.unpack("<III", f.read(12))
        if magic != 0x46546C67:
            raise RuntimeError(f"Invalid GLB magic in {glb_path}: {hex(magic)}")
        chunk_len, chunk_type = struct.unpack("<II", f.read(8))
        if chunk_type != 0x4E4F534A:
            raise RuntimeError("First GLB chunk is not JSON")
        gltf = json.loads(f.read(chunk_len).decode("utf-8"))

    missing_uv = 0
    missing_tan = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    print(f"GLB_AUDIT path={os.path.basename(glb_path)} missing_uv={missing_uv} missing_tan={missing_tan} doubleSided={double_sided}")
    if missing_uv != 0 or missing_tan != 0 or double_sided != 0:
        raise RuntimeError(
            f"GLB verification failed: missing_uv={missing_uv} missing_tan={missing_tan} doubleSided={double_sided}"
        )


def build_all() -> list[bpy.types.Object]:
    col = bpy.data.collections.new("SovietBlockedTunnel4")
    bpy.context.scene.collection.children.link(col)

    mats = {
        "cliff_rock": make_mat("cliff_rock", (0.30, 0.34, 0.38, 1.0), 0.02, 0.92),
        "granite_rock": make_mat("granite_rock", (0.26, 0.28, 0.32, 1.0), 0.02, 0.94),
        "snow_cap": make_mat("snow_cap", (0.76, 0.84, 0.92, 1.0), 0.0, 0.82),
        "concrete_dark": make_mat("concrete_dark", (0.18, 0.19, 0.19, 1.0), 0.0, 0.92),
        "precast_concrete": make_mat("precast_concrete", (0.30, 0.31, 0.30, 1.0), 0.0, 0.88),
        "jersey_concrete": make_mat("jersey_concrete", (0.34, 0.34, 0.32, 1.0), 0.0, 0.90),
        "forged_steel": make_mat("forged_steel", (0.18, 0.20, 0.21, 1.0), 0.84, 0.44),
        "guardrail_galv": make_mat("guardrail_galv", (0.36, 0.38, 0.40, 1.0), 0.78, 0.48),
        "rusted_iron": make_mat("rusted_iron", (0.34, 0.21, 0.15, 1.0), 0.68, 0.74),
        "cast_iron": make_mat("cast_iron", (0.12, 0.13, 0.14, 1.0), 0.76, 0.58),
        "enamel_olive": make_mat("enamel_olive", (0.16, 0.24, 0.19, 1.0), 0.22, 0.54),
        "burlap_sandbag": make_mat("burlap_sandbag", (0.36, 0.33, 0.26, 1.0), 0.0, 0.94),
        "burlap_twine": make_mat("burlap_twine", (0.20, 0.16, 0.11, 1.0), 0.08, 0.90),
        "wood_barricade_red": make_mat("wood_barricade_red", (0.58, 0.16, 0.13, 1.0), 0.0, 0.82),
        "wood_barricade_white": make_mat("wood_barricade_white", (0.78, 0.76, 0.70, 1.0), 0.0, 0.78),
        "drum_olive_rust": make_mat("drum_olive_rust", (0.20, 0.28, 0.22, 1.0), 0.52, 0.64),
        "drum_rust_red": make_mat("drum_rust_red", (0.42, 0.22, 0.16, 1.0), 0.50, 0.68),
        "pine_bark_snag": make_mat("pine_bark_snag", (0.28, 0.22, 0.18, 1.0), 0.0, 0.92),
        "hazard_yellow": make_mat("hazard_yellow", (0.82, 0.56, 0.10, 1.0), 0.14, 0.44),
        "alarm_red": make_mat("alarm_red", (0.64, 0.14, 0.11, 1.0), 0.24, 0.46),
        "brass": make_mat("brass", (0.72, 0.55, 0.23, 1.0), 0.86, 0.32),
        "porcelain_white": make_mat("porcelain_white", (0.82, 0.81, 0.77, 1.0), 0.04, 0.46),
        "plaque_pad": make_mat("plaque_pad", (0.07, 0.09, 0.08, 1.0), 0.16, 0.72),
        "lamp_lens": make_mat("lamp_lens", (1.0, 0.68, 0.20, 1.0), 0.05, 0.22, emission=(1.0, 0.50, 0.07, 1.0), em_str=2.6),
        "lamp_lens_flicker": make_mat("lamp_lens_flicker", (1.0, 0.66, 0.18, 1.0), 0.05, 0.22, emission=(1.0, 0.48, 0.06, 1.0), em_str=3.0),
    }

    objs: list[bpy.types.Object] = []
    objs.extend(build_cliff_massif_and_snow(col, mats["cliff_rock"], mats["snow_cap"]))
    objs.extend(build_portal_and_interior_bore(col, mats))
    objs.extend(build_collapse_rockslide(col, mats))
    objs.extend(build_roadblock_and_mast(col, mats))
    objs.extend(add_pine_snags_on_cliff(col, mats["pine_bark_snag"]))

    # Box-project clean UVs + TriangulateNgons (keep_custom_normals=True)
    for obj in objs:
        if obj.type != "MESH" or obj.data is None:
            continue
        if not obj.data.uv_layers:
            obj.data.uv_layers.new(name="UVMap")
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        uv_lay = bm.loops.layers.uv.verify()
        for f in bm.faces:
            n = f.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for l in f.loops:
                co = l.vert.co
                if az >= ax and az >= ay:
                    l[uv_lay].uv = (co.x * 0.45, co.y * 0.45)
                elif ax >= ay:
                    l[uv_lay].uv = (co.y * 0.45, co.z * 0.45)
                else:
                    l[uv_lay].uv = (co.x * 0.45, co.z * 0.45)
        bm.to_mesh(obj.data)
        bm.free()

        tri = obj.modifiers.new("TriangulateNgons", "TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        with bpy.context.temp_override(object=obj, active_object=obj, selected_objects=[obj]):
            bpy.ops.object.modifier_apply(modifier=tri.name)

    return objs


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    objs = build_all()
    os.makedirs(os.path.dirname(DST_GLB), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(
        filepath=DST_GLB,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    tris = sum(len(o.data.polygons) for o in objs if o.type == "MESH")
    print(f"TUNNEL4_CLI_OK parts={len(objs)} tris={tris}")
    verify_glb_contract(DST_GLB)


if __name__ == "__main__":
    main()
