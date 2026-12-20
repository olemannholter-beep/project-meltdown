"""Standardized 1984 Soviet GOST hardware builders and GLB contract verifier for Blender 5.3.

Every generated mesh includes outward face normals, smooth shading + WeightedNormal,
single-sided material backface culling (doubleSided=0), and triplanar box-projected UVs
so missing_uv=0 holds out of the box.
"""

import json
import math
import struct
from pathlib import Path
from typing import Iterable, Optional, Sequence, Tuple

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

# Standard Soviet GOST 7798-70 / 11371-78 metric hex bolt + washer dimensions (meters)
GOST_HEX_DIMS = {
    "M6": {"shank_d": 0.006, "across_flats": 0.010, "head_h": 0.0040, "washer_od": 0.0125, "washer_h": 0.0016},
    "M8": {"shank_d": 0.008, "across_flats": 0.013, "head_h": 0.0053, "washer_od": 0.0170, "washer_h": 0.0016},
    "M10": {"shank_d": 0.010, "across_flats": 0.017, "head_h": 0.0064, "washer_od": 0.0210, "washer_h": 0.0020},
    "M12": {"shank_d": 0.012, "across_flats": 0.019, "head_h": 0.0075, "washer_od": 0.0240, "washer_h": 0.0025},
    "M16": {"shank_d": 0.016, "across_flats": 0.024, "head_h": 0.0100, "washer_od": 0.0300, "washer_h": 0.0030},
    "M20": {"shank_d": 0.020, "across_flats": 0.030, "head_h": 0.0125, "washer_od": 0.0370, "washer_h": 0.0030},
    "M24": {"shank_d": 0.024, "across_flats": 0.036, "head_h": 0.0150, "washer_od": 0.0440, "washer_h": 0.0040},
}


def _default_material(
    name: str = "mat_gost_steel",
    rgba: Tuple[float, float, float, float] = (0.24, 0.25, 0.26, 1.0),
    metallic: float = 0.78,
    roughness: float = 0.42,
) -> bpy.types.Material:
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name=name)
        mat.use_backface_culling = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF") if mat.node_tree else None
        if bsdf is not None:
            bsdf.inputs["Base Color"].default_value = rgba
            bsdf.inputs["Metallic"].default_value = metallic
            bsdf.inputs["Roughness"].default_value = roughness
    return mat


def ensure_box_uvs(bm: bmesh.types.BMesh, scale: float = 2.0) -> None:
    """Assign clean triplanar box-projected UVs to every face loop in `bm`."""
    uv_layer = bm.loops.layers.uv.verify()
    bm.faces.ensure_lookup_table()
    for face in bm.faces:
        n = face.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in face.loops:
            co = loop.vert.co
            if ax >= ay and ax >= az:
                u, v = co.y * scale, co.z * scale
            elif ay >= az:
                u, v = co.x * scale, co.z * scale
            else:
                u, v = co.x * scale, co.y * scale
            loop[uv_layer].uv = (u + 0.5, v + 0.5)


def _link_object(
    name: str,
    bm: bmesh.types.BMesh,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
    bevel_width: float = 0.0,
    bevel_segs: int = 2,
    bevel_angle_deg: float = 35.0,
    weighted_normal: bool = True,
    uv_scale: float = 4.0,
) -> bpy.types.Object:
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    ensure_box_uvs(bm, scale=uv_scale)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()

    for poly in mesh.polygons:
        poly.use_smooth = True

    assigned_mat = mat if mat is not None else _default_material()
    mesh.materials.append(assigned_mat)

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent is not None:
        obj.parent = parent

    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = bevel_segs
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(bevel_angle_deg)
        bev.use_clamp_overlap = True

    if weighted_normal:
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True

    return obj


def add_lathe_profile(
    name: str,
    profile_rz: Sequence[Tuple[float, float]],
    segs: int = 48,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
    close_profile: bool = False,
    bevel_width: float = 0.0,
    uv_scale: float = 4.0,
) -> bpy.types.Object:
    """Revolve a 2D (radius, z) profile around local +Z to form a continuous turned solid."""
    if len(profile_rz) < 2:
        raise ValueError("profile_rz must contain at least 2 (radius, z) points")

    bm = bmesh.new()
    rings = []
    bottom_cap = None
    top_cap = None
    clean_pts = []

    for idx, (r, z_h) in enumerate(profile_rz):
        if r <= 1e-5 and not close_profile:
            if idx == 0:
                bottom_cap = bm.verts.new(Vector((0.0, 0.0, z_h)))
            elif idx == len(profile_rz) - 1:
                top_cap = bm.verts.new(Vector((0.0, 0.0, z_h)))
            else:
                clean_pts.append((0.0008, z_h))
        else:
            clean_pts.append((max(0.0008, float(r)), float(z_h)))

    for r, z_h in clean_pts:
        ring = []
        for s_i in range(segs):
            ang = 2.0 * math.pi * s_i / float(segs)
            ring.append(bm.verts.new(Vector((r * math.cos(ang), r * math.sin(ang), z_h))))
        rings.append(ring)

    ring_pairs = len(rings) if close_profile else len(rings) - 1
    for ri in range(ring_pairs):
        r_next = (ri + 1) % len(rings)
        for s_i in range(segs):
            ns = (s_i + 1) % segs
            bm.faces.new((rings[ri][s_i], rings[ri][ns], rings[r_next][ns], rings[r_next][s_i]))

    if not close_profile and rings:
        if bottom_cap is not None:
            for s_i in range(segs):
                ns = (s_i + 1) % segs
                bm.faces.new((bottom_cap, rings[0][ns], rings[0][s_i]))
        else:
            bm.faces.new(list(reversed(rings[0])))

        if top_cap is not None:
            for s_i in range(segs):
                ns = (s_i + 1) % segs
                bm.faces.new((top_cap, rings[-1][s_i], rings[-1][ns]))
        else:
            bm.faces.new(rings[-1])

    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    return _link_object(
        name=name,
        bm=bm,
        loc=loc,
        rot=rot,
        mat=mat,
        parent=parent,
        bevel_width=bevel_width,
        uv_scale=uv_scale,
    )


def add_gost_hex_bolt(
    name: str,
    size: str = "M10",
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
    with_washer: bool = True,
) -> bpy.types.Object:
    """Create a chamfered GOST hex bolt (with optional spring/flat washer) seated at z=0."""
    dims = GOST_HEX_DIMS.get(size.upper())
    if dims is None:
        raise ValueError(f"Unsupported GOST bolt size {size!r}; choose from {list(GOST_HEX_DIMS)}")

    bm = bmesh.new()
    hex_r = (dims["across_flats"] * 0.5) / math.cos(math.radians(30.0))
    head_h = dims["head_h"]
    z0 = 0.0

    if with_washer:
        w_r = dims["washer_od"] * 0.5
        w_h = dims["washer_h"]
        bmesh.ops.create_cone(
            bm,
            cap_ends=True,
            cap_tris=False,
            segments=24,
            radius1=w_r,
            radius2=w_r * 0.96,
            depth=w_h,
            matrix=Matrix.Translation((0.0, 0.0, w_h * 0.5)),
        )
        z0 = w_h

    # Chamfered hex head (lower hex prism + slight top crown)
    chamfer_h = head_h * 0.22
    body_h = head_h - chamfer_h
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=6,
        radius1=hex_r,
        radius2=hex_r,
        depth=body_h,
        matrix=Matrix.Translation((0.0, 0.0, z0 + body_h * 0.5)),
    )
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=6,
        radius1=hex_r,
        radius2=hex_r * 0.80,
        depth=chamfer_h,
        matrix=Matrix.Translation((0.0, 0.0, z0 + body_h + chamfer_h * 0.5)),
    )

    return _link_object(
        name=name,
        bm=bm,
        loc=loc,
        rot=rot,
        mat=mat,
        parent=parent,
        bevel_width=max(0.0004, head_h * 0.08),
        bevel_segs=1,
        uv_scale=12.0,
    )


def add_bolt_ring(
    prefix: str,
    center: Sequence[float],
    normal: Sequence[float],
    radius: float,
    count: int,
    size: str = "M10",
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
    with_washer: bool = True,
) -> list:
    """Place `count` GOST hex bolts around `center` aligned with `normal`."""
    n = Vector(normal).normalized()
    quat = n.to_track_quat("Z", "Y")
    rot_euler = quat.to_euler("XYZ")
    ref = Vector((1.0, 0.0, 0.0)) if abs(n.dot(Vector((0.0, 0.0, 1.0)))) > 0.9 else Vector((0.0, 0.0, 1.0))
    tangent = ref.cross(n).normalized()
    bitangent = n.cross(tangent).normalized()
    c_vec = Vector(center)

    bolts = []
    for i in range(count):
        ang = 2.0 * math.pi * i / float(count)
        pos = c_vec + (tangent * math.cos(ang) + bitangent * math.sin(ang)) * radius
        b_obj = add_gost_hex_bolt(
            name=f"{prefix}_Bolt_{i:02d}",
            size=size,
            loc=tuple(pos),
            rot=tuple(rot_euler),
            mat=mat,
            parent=parent,
            with_washer=with_washer,
        )
        bolts.append(b_obj)
    return bolts


def add_captive_slotted_screw(
    name: str,
    diameter: float = 0.008,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a domed slotted instrument screw with shoulder collar (lathe + boolean-free slot)."""
    r = diameter * 0.5
    h = diameter * 0.42
    # Two-half slotted dome built via revolved profile with small recessed central boss
    profile = [
        (0.0, 0.0),
        (r * 1.18, 0.0),
        (r * 1.18, h * 0.20),
        (r, h * 0.22),
        (r, h * 0.65),
        (r * 0.82, h * 0.92),
        (r * 0.35, h),
        (r * 0.28, h * 0.52),
        (0.0, h * 0.52),
    ]
    return add_lathe_profile(
        name=name,
        profile_rz=profile,
        segs=24,
        loc=loc,
        rot=rot,
        mat=mat,
        parent=parent,
        bevel_width=max(0.0002, diameter * 0.03),
        uv_scale=20.0,
    )


def add_recessed_gauge_bezel(
    name: str,
    outer_radius: float = 0.055,
    depth: float = 0.018,
    lip_inset: float = 0.003,
    segs: int = 48,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a 2-step stamped circular bezel collar (`2–4 mm` inset) seated at z=0."""
    r_out = outer_radius
    r_mid = max(r_out * 0.72, r_out - 0.008)
    r_in = max(r_mid * 0.78, r_mid - 0.007)
    lip = min(lip_inset, depth * 0.35)
    profile = [
        (r_out, 0.0),
        (r_out, depth * 0.65),
        (r_out - 0.002, depth),
        (r_mid, depth),
        (r_mid, depth - lip),
        (r_in, depth - lip),
        (r_in, 0.0),
    ]
    return add_lathe_profile(
        name=name,
        profile_rz=profile,
        segs=segs,
        loc=loc,
        rot=rot,
        mat=mat,
        parent=parent,
        close_profile=True,
        bevel_width=0.0008,
        uv_scale=6.0,
    )


def add_flange_collar(
    name: str,
    pipe_radius: float = 0.030,
    flange_radius: Optional[float] = None,
    thickness: float = 0.016,
    bolt_count: int = 8,
    bolt_size: str = "M10",
    segs: int = 36,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    bolt_mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a bolted pipe/shaft transition flange collar with filleted neck + GOST bolt ring."""
    f_rad = flange_radius if flange_radius is not None else pipe_radius * 2.05
    neck_r = pipe_radius * 1.18
    fillet_r = pipe_radius * 1.48
    neck_h = thickness * 1.95
    profile = [
        (pipe_radius * 0.96, 0.0),
        (f_rad, 0.0),
        (f_rad, thickness * 0.85),
        (f_rad - 0.002, thickness),
        (fillet_r, thickness),
        (neck_r, thickness * 1.45),
        (neck_r, neck_h),
        (pipe_radius * 0.96, neck_h),
    ]
    flange_obj = add_lathe_profile(
        name=name,
        profile_rz=profile,
        segs=segs,
        loc=loc,
        rot=rot,
        mat=mat,
        parent=parent,
        close_profile=True,
        bevel_width=0.0010,
        uv_scale=4.0,
    )
    bolt_ring_r = (f_rad + fillet_r) * 0.52
    add_bolt_ring(
        prefix=name,
        center=(0.0, 0.0, thickness),
        normal=(0.0, 0.0, 1.0),
        radius=bolt_ring_r,
        count=bolt_count,
        size=bolt_size,
        mat=bolt_mat if bolt_mat is not None else mat,
        parent=flange_obj,
        with_washer=True,
    )
    return flange_obj


def add_accordion_dust_boot(
    name: str,
    base_radius: float = 0.024,
    top_radius: float = 0.010,
    height: float = 0.046,
    ribs: int = 5,
    segs: int = 36,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a continuous ribbed rubber accordion dust boot for spaker/lever slots."""
    boot_mat = mat if mat is not None else _default_material("mat_rubber_boot", (0.05, 0.05, 0.05, 1.0), 0.02, 0.78)
    profile = [(base_radius * 0.72, 0.0), (base_radius * 1.15, 0.0), (base_radius * 1.15, height * 0.12)]
    rib_z0 = height * 0.14
    rib_span = height * 0.74
    for i in range(ribs):
        t0 = i / float(ribs)
        t_mid = (i + 0.5) / float(ribs)
        r_valley = base_radius * (1.0 - t0) + top_radius * t0
        r_peak = (base_radius * (1.0 - t_mid) + top_radius * t_mid) * 1.24
        profile.append((r_valley * 0.86, rib_z0 + t0 * rib_span))
        profile.append((r_peak, rib_z0 + t_mid * rib_span))
    profile.extend([
        (top_radius * 0.92, height * 0.90),
        (top_radius * 0.92, height),
        (top_radius * 0.62, height),
    ])
    return add_lathe_profile(
        name=name,
        profile_rz=profile,
        segs=segs,
        loc=loc,
        rot=rot,
        mat=boot_mat,
        parent=parent,
        close_profile=False,
        bevel_width=0.0,
        uv_scale=8.0,
    )


def add_cable_gland(
    name: str,
    cable_radius: float = 0.008,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a bulkhead cable gland: seated flange, hex compression nut, and tapered grommet."""
    gland_mat = mat if mat is not None else _default_material("mat_brass_gland", (0.58, 0.44, 0.18, 1.0), 0.88, 0.34)
    nut_r = cable_radius * 1.85
    collar_r = cable_radius * 2.20
    # Base washer + tapered gland sleeve
    base = add_lathe_profile(
        name=name,
        profile_rz=[
            (0.0, 0.0),
            (collar_r, 0.0),
            (collar_r, cable_radius * 0.45),
            (nut_r * 0.85, cable_radius * 0.55),
            (nut_r * 0.85, cable_radius * 2.10),
            (cable_radius * 1.18, cable_radius * 2.60),
            (cable_radius * 1.18, cable_radius * 3.10),
            (0.0, cable_radius * 3.10),
        ],
        segs=24,
        loc=loc,
        rot=rot,
        mat=gland_mat,
        parent=parent,
        bevel_width=0.0005,
        uv_scale=10.0,
    )
    # Hex compression nut around the middle collar
    bm = bmesh.new()
    nut_h = cable_radius * 1.10
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=6,
        radius1=nut_r,
        radius2=nut_r,
        depth=nut_h,
        matrix=Matrix.Translation((0.0, 0.0, cable_radius * 1.15)),
    )
    _link_object(
        name=f"{name}_HexNut",
        bm=bm,
        loc=(0.0, 0.0, 0.0),
        rot=(0.0, 0.0, 0.0),
        mat=gland_mat,
        parent=base,
        bevel_width=0.0005,
        uv_scale=10.0,
    )
    return base


def add_bakelite_toggle_switch(
    name: str,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    body_mat: Optional[bpy.types.Material] = None,
    chrome_mat: Optional[bpy.types.Material] = None,
    toggle_tilt_deg: float = 22.0,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a Soviet panel toggle switch with hex jam nut, collar, and turned bat handle."""
    c_mat = chrome_mat if chrome_mat is not None else _default_material("mat_chrome_steel", (0.68, 0.70, 0.72, 1.0), 0.92, 0.24)
    b_mat = body_mat if body_mat is not None else _default_material("mat_bakelite_black", (0.06, 0.06, 0.06, 1.0), 0.05, 0.28)

    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=24,
        radius1=0.011,
        radius2=0.011,
        depth=0.0018,
        matrix=Matrix.Translation((0.0, 0.0, 0.0009)),
    )
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=6,
        radius1=0.0095,
        radius2=0.0095,
        depth=0.0040,
        matrix=Matrix.Translation((0.0, 0.0, 0.0038)),
    )
    base = _link_object(
        name=name,
        bm=bm,
        loc=loc,
        rot=rot,
        mat=c_mat,
        parent=parent,
        bevel_width=0.0004,
        uv_scale=12.0,
    )
    add_lathe_profile(
        name=f"{name}_Collar",
        profile_rz=[
            (0.0, 0.004),
            (0.0062, 0.004),
            (0.0062, 0.011),
            (0.0046, 0.013),
            (0.0, 0.013),
        ],
        segs=24,
        mat=c_mat,
        parent=base,
        bevel_width=0.0003,
        uv_scale=14.0,
    )
    add_lathe_profile(
        name=f"{name}_Bat",
        profile_rz=[
            (0.0, 0.0),
            (0.0024, 0.0),
            (0.0026, 0.012),
            (0.0045, 0.025),
            (0.0036, 0.029),
            (0.0, 0.030),
        ],
        segs=24,
        loc=(0.0, 0.0, 0.010),
        rot=(math.radians(toggle_tilt_deg), 0.0, 0.0),
        mat=b_mat,
        parent=base,
        uv_scale=14.0,
    )
    return base


def add_riveted_plaque(
    name: str,
    width: float = 0.14,
    height: float = 0.045,
    thickness: float = 0.003,
    loc: Sequence[float] = (0.0, 0.0, 0.0),
    rot: Sequence[float] = (0.0, 0.0, 0.0),
    mat: Optional[bpy.types.Material] = None,
    rivet_mat: Optional[bpy.types.Material] = None,
    parent: Optional[bpy.types.Object] = None,
) -> bpy.types.Object:
    """Create a chamfered stamped metal nameplate seated at z=0 with 4 corner domed rivets."""
    p_mat = mat if mat is not None else _default_material("mat_plaque_anodized", (0.10, 0.11, 0.10, 1.0), 0.35, 0.72)
    r_mat = rivet_mat if rivet_mat is not None else _default_material("mat_plaque_rivet", (0.62, 0.64, 0.66, 1.0), 0.85, 0.32)

    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector((width, height, thickness)), verts=bm.verts)
    bmesh.ops.translate(bm, vec=Vector((0.0, 0.0, thickness * 0.5)), verts=bm.verts)
    plaque = _link_object(
        name=name,
        bm=bm,
        loc=loc,
        rot=rot,
        mat=p_mat,
        parent=parent,
        bevel_width=min(0.0010, thickness * 0.28),
        bevel_segs=2,
        uv_scale=4.0,
    )

    rx = max(0.005, width * 0.5 - max(0.006, height * 0.14))
    ry = max(0.005, height * 0.5 - max(0.005, height * 0.18))
    rivet_r = min(0.0025, max(0.0014, min(width, height) * 0.055))
    for idx, (sx, sy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
        add_lathe_profile(
            name=f"{name}_Rivet_{idx}",
            profile_rz=[
                (0.0, 0.0),
                (rivet_r, 0.0),
                (rivet_r * 0.92, rivet_r * 0.45),
                (rivet_r * 0.55, rivet_r * 0.78),
                (0.0, rivet_r * 0.85),
            ],
            segs=16,
            loc=(sx * rx, sy * ry, thickness),
            mat=r_mat,
            parent=plaque,
            uv_scale=20.0,
        )
    return plaque


def verify_glb_contract(
    glb_path: str,
    require_color0: bool = False,
    strict: bool = True,
) -> dict:
    """Inspect a binary GLB's JSON chunk for missing UVs, missing tangents, doubleSided, and COLOR_0."""
    path = Path(glb_path)
    data = path.read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise ValueError(f"{glb_path!r} is not a valid binary GLB file")

    chunk_len, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != 0x4E4F534A:
        raise ValueError(f"{glb_path!r} first chunk is not JSON")

    gltf = json.loads(data[20 : 20 + chunk_len].decode("utf-8"))
    missing_uv = 0
    missing_tan = 0
    missing_color0 = 0
    prim_count = 0

    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            prim_count += 1
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
            if "COLOR_0" not in attrs:
                missing_color0 += 1

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    summary = {
        "file": str(path),
        "bytes": len(data),
        "meshes": len(gltf.get("meshes", [])),
        "primitives": prim_count,
        "materials": len(gltf.get("materials", [])),
        "missing_uv": missing_uv,
        "missing_tan": missing_tan,
        "doubleSided": double_sided,
        "missing_color0": missing_color0,
    }

    violations = []
    if missing_uv > 0:
        violations.append(f"missing_uv={missing_uv}")
    if missing_tan > 0:
        violations.append(f"missing_tan={missing_tan}")
    if double_sided > 0:
        violations.append(f"doubleSided={double_sided}")
    if require_color0 and missing_color0 > 0:
        violations.append(f"missing_color0={missing_color0}")

    summary["pass"] = len(violations) == 0
    if strict and violations:
        raise AssertionError(f"GLB contract failed for {glb_path}: {', '.join(violations)} | {summary}")
    return summary
