"""Forge 1984 Soviet Roadside CAD Props for Sector 84 Taiga Phase 4 (Godot 4.7 Forward+).

Exports 4 clean BasisU-ready GLBs to assets/models/exterior/:
  1. soviet_snow_guide_stake.glb   — Reflective Soviet Snow-Guide Stake ('вешка')
  2. soviet_snow_fence_panel.glb   — 2.4m Slatted Wooden Soviet Snow Fence ('снегозадерживающий щит')
  3. soviet_telegraph_pole_cad.glb — 6.75m Weathered Soviet Telegraph Pole w/ Concrete Stub ('пасынок'),
                                     Bolted Steel Brackets, Dual Crossarms & Dimmed Ceramic Insulators
  4. soviet_sodium_lamp_arm_cad.glb— Arched Gooseneck Steel Bracket + Ribbed Soviet RKU-01 Sodium Luminaire

Run via Blender 5.3 CLI:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/forge_soviet_roadside_props.py

Coordinate convention (export_yup=True):
  - Blender +X -> Godot +X
  - Blender +Z -> Godot +Y (Up)
  - Blender -Y -> Godot +Z (Forward / Toward road)
Validates every GLB: missing_uv == 0, missing_tan == 0, doubleSided == 0.
"""

from __future__ import annotations

import json
import math
import os
import struct

import bpy
from mathutils import Euler, Vector

OUT_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "assets", "models", "exterior")
)

MAT_DEFS: dict[str, tuple[tuple[float, float, float, float], float, float]] = {
    "pole_wood": ((0.18, 0.14, 0.11, 1.0), 0.0, 0.90),
    "fence_wood": ((0.30, 0.23, 0.17, 1.0), 0.0, 0.88),
    "crossarm_wood": ((0.22, 0.17, 0.13, 1.0), 0.0, 0.88),
    "concrete_dark": ((0.24, 0.25, 0.25, 1.0), 0.0, 0.90),
    "forged_steel": ((0.17, 0.19, 0.20, 1.0), 0.65, 0.50),
    "rusted_iron": ((0.25, 0.14, 0.09, 1.0), 0.52, 0.72),
    "porcelain_aged": ((0.36, 0.34, 0.31, 1.0), 0.04, 0.36),
    "stake_white": ((0.76, 0.75, 0.71, 1.0), 0.02, 0.62),
    "stake_red": ((0.64, 0.11, 0.09, 1.0), 0.05, 0.52),
    "stake_reflector_red": ((0.88, 0.14, 0.10, 1.0), 0.25, 0.14),
    "stake_reflector_white": ((0.92, 0.91, 0.86, 1.0), 0.25, 0.14),
    "lamp_lens": ((1.0, 0.74, 0.36, 1.0), 0.0, 0.22),
    "snow_cap": ((0.72, 0.80, 0.88, 1.0), 0.0, 0.78),
}


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def build_materials() -> dict[str, bpy.types.Material]:
    mats: dict[str, bpy.types.Material] = {}
    for name, (rgba, met, rgh) in MAT_DEFS.items():
        mat = bpy.data.materials.new(name=name)
        mat.use_nodes = True
        mat.use_backface_culling = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        if bsdf is not None:
            bsdf.inputs["Base Color"].default_value = rgba
            bsdf.inputs["Metallic"].default_value = met
            bsdf.inputs["Roughness"].default_value = rgh
            if name == "lamp_lens" and "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = (1.0, 0.64, 0.24, 1.0)
                bsdf.inputs["Emission Strength"].default_value = 2.0
        mats[name] = mat
    return mats


def create_collection(name: str) -> bpy.types.Collection:
    col = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(col)
    return col


def apply_bevel_and_normals(obj: bpy.types.Object, bevel_w: float = 0.004, segs: int = 2) -> None:
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if bevel_w > 0.0:
        bev = obj.modifiers.new(name="BevelCAD", type="BEVEL")
        bev.width = bevel_w
        bev.segments = segs
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(30.0)
    tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
    tri.min_vertices = 5
    tri.keep_custom_normals = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    bpy.ops.object.convert(target="MESH")
    obj.select_set(False)


def write_box_uvs_preserve_normals(obj: bpy.types.Object, uv_scale: float = 1.0) -> None:
    me: bpy.types.Mesh = obj.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv_data = me.uv_layers.active.data
    verts = me.vertices
    mw = obj.matrix_world
    rot_m = mw.to_3x3()
    for poly in me.polygons:
        wn = (rot_m @ poly.normal).normalized()
        ax, ay, az = abs(wn.x), abs(wn.y), abs(wn.z)
        for li in poly.loop_indices:
            v_world = mw @ verts[me.loops[li].vertex_index].co
            if az >= ax and az >= ay:
                u, v = v_world.x * uv_scale, v_world.y * uv_scale
            elif ax >= ay and ax >= az:
                u, v = v_world.y * uv_scale, v_world.z * uv_scale
            else:
                u, v = v_world.x * uv_scale, v_world.z * uv_scale
            uv_data[li].uv = (u, v)


class PropForge:
    def __init__(self, col: bpy.types.Collection, mats: dict[str, bpy.types.Material], prefix: str) -> None:
        self.col = col
        self.mats = mats
        self.prefix = prefix
        self.parts_by_mat: dict[str, list[bpy.types.Object]] = {k: [] for k in mats}
        self.part_count = 0

    def _register(
        self,
        obj: bpy.types.Object,
        mat_key: str,
        bevel_w: float = 0.004,
        segs: int = 2,
        uv_scale: float = 1.0,
    ) -> bpy.types.Object:
        for c in list(obj.users_collection):
            c.objects.unlink(obj)
        self.col.objects.link(obj)
        obj.data.materials.clear()
        obj.data.materials.append(self.mats[mat_key])
        apply_bevel_and_normals(obj, bevel_w=bevel_w, segs=segs)
        write_box_uvs_preserve_normals(obj, uv_scale=uv_scale)
        self.parts_by_mat[mat_key].append(obj)
        self.part_count += 1
        return obj

    def add_box(
        self,
        name: str,
        size: tuple[float, float, float],
        center: tuple[float, float, float],
        mat_key: str,
        rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
        bevel_w: float = 0.004,
        uv_scale: float = 1.0,
    ) -> bpy.types.Object:
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=center)
        obj = bpy.context.active_object
        obj.name = name
        obj.scale = size
        obj.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        return self._register(obj, mat_key, bevel_w=bevel_w, uv_scale=uv_scale)

    def add_cyl(
        self,
        name: str,
        r_bot: float,
        r_top: float,
        depth: float,
        center: tuple[float, float, float],
        mat_key: str,
        segs: int = 16,
        rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
        bevel_w: float = 0.002,
        uv_scale: float = 1.0,
    ) -> bpy.types.Object:
        bpy.ops.mesh.primitive_cone_add(
            vertices=segs,
            radius1=r_bot,
            radius2=r_top,
            depth=depth,
            end_fill_type="NGON",
            location=center,
        )
        obj = bpy.context.active_object
        obj.name = name
        obj.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        return self._register(obj, mat_key, bevel_w=bevel_w, segs=1, uv_scale=uv_scale)

    def add_bolt(
        self,
        name: str,
        center: tuple[float, float, float],
        radius: float = 0.014,
        height: float = 0.018,
        mat_key: str = "forged_steel",
        rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> bpy.types.Object:
        return self.add_cyl(name, radius, radius, height, center, mat_key, segs=6, rot_deg=rot_deg, bevel_w=0.001)

    def add_tube_between(
        self,
        name: str,
        p0: tuple[float, float, float],
        p1: tuple[float, float, float],
        r0: float,
        r1: float,
        mat_key: str,
        segs: int = 12,
        bevel_w: float = 0.001,
    ) -> bpy.types.Object:
        v0 = Vector(p0)
        v1 = Vector(p1)
        dv = v1 - v0
        length = dv.length
        mid = (v0 + v1) * 0.5
        q = Vector((0.0, 0.0, 1.0)).rotation_difference(dv.normalized())
        bpy.ops.mesh.primitive_cone_add(
            vertices=segs,
            radius1=r0,
            radius2=r1,
            depth=length,
            end_fill_type="NGON",
            location=mid,
        )
        obj = bpy.context.active_object
        obj.name = name
        obj.rotation_euler = q.to_euler("XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        return self._register(obj, mat_key, bevel_w=bevel_w, segs=1)

    def join_and_export(self, glb_path: str) -> None:
        bpy.ops.object.select_all(action="DESELECT")
        for mat_key, objs in self.parts_by_mat.items():
            if not objs:
                continue
            bpy.ops.object.select_all(action="DESELECT")
            for o in objs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = objs[0]
            if len(objs) > 1:
                bpy.ops.object.join()
            joined = bpy.context.active_object
            joined.name = f"{self.prefix}_{mat_key}"

        os.makedirs(os.path.dirname(glb_path), exist_ok=True)
        bpy.ops.export_scene.gltf(
            filepath=glb_path,
            export_format="GLB",
            export_yup=True,
            export_texcoords=True,
            export_normals=True,
            export_tangents=True,
            export_materials="EXPORT",
        )
        verify_glb(glb_path, self.prefix, self.part_count)


def verify_glb(glb_path: str, tag: str, part_count: int) -> None:
    with open(glb_path, "rb") as f:
        magic, version, _total_len = struct.unpack("<III", f.read(12))
        if magic != 0x46546C67 or version != 2:
            raise RuntimeError(f"Invalid GLB header in {glb_path}")
        chunk_len, chunk_type = struct.unpack("<II", f.read(8))
        if chunk_type != 0x4E4F534A:
            raise RuntimeError("First GLB chunk is not JSON")
        gltf = json.loads(f.read(chunk_len).decode("utf-8"))

    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            prim_count += 1
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1

    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    print(
        f"[FORGE-ROADSIDE:{tag}] parts={part_count} meshes={len(gltf.get('meshes', []))} "
        f"prims={prim_count} missing_uv={missing_uv} missing_tan={missing_tan} doubleSided={double_sided}"
    )
    if missing_uv != 0 or missing_tan != 0 or double_sided != 0:
        raise RuntimeError(f"GLB validation failed for {tag}: uv={missing_uv} tan={missing_tan} ds={double_sided}")


# =============================================================================
# 1. REFLECTIVE SOVIET SNOW-GUIDE STAKE ('вешка')
# =============================================================================
def forge_snow_guide_stake() -> None:
    clear_scene()
    mats = build_materials()
    col = create_collection("SovietSnowGuideStake")
    f = PropForge(col, mats, "VeshkaStake")

    # Buried lower creosote base (-0.25 .. +0.34)
    f.add_cyl("StakeBaseTimber", 0.044, 0.040, 0.59, (0.0, 0.0, 0.045), "pole_wood", segs=8, bevel_w=0.002)
    # Steel reinforcing snow-collar & 4 hex bolts at Z=0.22
    f.add_cyl("BaseSteelCollar", 0.049, 0.049, 0.085, (0.0, 0.0, 0.22), "rusted_iron", segs=12, bevel_w=0.002)
    for bi in range(4):
        ang = bi * math.pi * 0.5
        f.add_bolt(
            f"CollarBolt_{bi}",
            (math.cos(ang) * 0.052, math.sin(ang) * 0.052, 0.22),
            0.008,
            0.012,
            "forged_steel",
            rot_deg=(0.0, 90.0, math.degrees(ang)),
        )

    # Alternating Soviet winter red/white painted timber bands (Z = 0.34 .. 1.54)
    band_specs = [
        (0.34, 0.62, "stake_white"),
        (0.62, 0.88, "stake_red"),
        (0.88, 1.16, "stake_white"),
        (1.16, 1.44, "stake_red"),
        (1.44, 1.56, "stake_white"),
    ]
    for idx, (z0, z1, mkey) in enumerate(band_specs):
        zc = (z0 + z1) * 0.5
        r_b = 0.040 - (z0 - 0.34) * 0.004
        r_t = 0.040 - (z1 - 0.34) * 0.004
        f.add_cyl(f"StakeBand_{idx}", r_b, r_t, z1 - z0 + 0.003, (0.0, 0.0, zc), mkey, segs=8, bevel_w=0.0015)

    # Chamfered top cap & steel finial washer
    f.add_cyl("StakeTopCap", 0.036, 0.010, 0.075, (0.0, 0.0, 1.595), "stake_red", segs=8, bevel_w=0.002)
    f.add_cyl("StakeTopSnowLip", 0.030, 0.016, 0.022, (0.0, 0.0, 1.622), "snow_cap", segs=10, bevel_w=0.002)

    # Twin stamped steel retroreflector housing brackets facing traffic (+X and -X along road!)
    # Mount collar band around Z=1.28..1.38
    f.add_cyl("ReflectorStrapTop", 0.043, 0.043, 0.026, (0.0, 0.0, 1.375), "forged_steel", segs=12, bevel_w=0.001)
    f.add_cyl("ReflectorStrapBot", 0.043, 0.043, 0.026, (0.0, 0.0, 1.225), "forged_steel", segs=12, bevel_w=0.001)
    for sx, rmat, tag in [(-1.0, "stake_reflector_red", "West"), (1.0, "stake_reflector_white", "East")]:
        # Steel backing plate + beveled frame + bright retroreflective prism insert
        f.add_box(f"ReflBack_{tag}", (0.014, 0.092, 0.205), (sx * 0.046, 0.0, 1.30), "forged_steel", bevel_w=0.002)
        f.add_box(f"ReflTopLip_{tag}", (0.022, 0.096, 0.016), (sx * 0.050, 0.0, 1.402), "rusted_iron", bevel_w=0.0015)
        f.add_box(f"ReflBotLip_{tag}", (0.022, 0.096, 0.016), (sx * 0.050, 0.0, 1.198), "rusted_iron", bevel_w=0.0015)
        f.add_box(f"ReflPrism_{tag}", (0.010, 0.074, 0.168), (sx * 0.054, 0.0, 1.30), rmat, bevel_w=0.0015)
        f.add_bolt(f"ReflBoltT_{tag}", (sx * 0.055, 0.032, 1.375), 0.006, 0.010, "forged_steel", rot_deg=(0.0, 90.0, 0.0))
        f.add_bolt(f"ReflBoltB_{tag}", (sx * 0.055, -0.032, 1.225), 0.006, 0.010, "forged_steel", rot_deg=(0.0, 90.0, 0.0))

    f.join_and_export(os.path.join(OUT_DIR, "soviet_snow_guide_stake.glb"))


# =============================================================================
# 2. SLATTED WOODEN SOVIET SNOW FENCE ('снегозадерживающий щит')
# =============================================================================
def forge_snow_fence_panel() -> None:
    clear_scene()
    mats = build_materials()
    col = create_collection("SovietSnowFencePanel")
    f = PropForge(col, mats, "SnowFence")

    # 2.40m wide (X = -1.20 .. +1.20), 1.56m tall above snow, posts extending to Z = -0.24
    # Vertical main support posts (left, center-ish, right)
    for pi, px in enumerate([-1.14, 1.14]):
        f.add_box(f"FencePost_{pi}", (0.105, 0.105, 1.84), (px, 0.04, 0.68), "pole_wood", bevel_w=0.005, uv_scale=0.8)
        f.add_cyl(f"PostCap_{pi}", 0.068, 0.055, 0.028, (px, 0.04, 1.61), "rusted_iron", segs=8, bevel_w=0.002)
        # Rear angled A-frame strut into snowbank (+Y = away from road)
        f.add_tube_between(
            f"AFrameLeg_{pi}",
            (px, 0.86, -0.22),
            (px, 0.08, 1.32),
            0.044,
            0.038,
            "pole_wood",
            segs=8,
            bevel_w=0.002,
        )
        # Ground anchor wooden stake for A-frame foot
        f.add_box(f"GroundStake_{pi}", (0.075, 0.075, 0.56), (px, 0.90, 0.02), "pole_wood", rot_deg=(-12.0, 0.0, 0.0), bevel_w=0.003)
        # Rusted iron tie-strap brackets & hex bolts
        for hz in [0.36, 0.86, 1.34]:
            f.add_box(f"PostBracket_{pi}_{hz:.2f}", (0.125, 0.132, 0.055), (px, 0.02, hz), "rusted_iron", bevel_w=0.002)
            f.add_bolt(f"PostBoltF_{pi}_{hz:.2f}", (px, -0.052, hz), 0.011, 0.016, "forged_steel", rot_deg=(90.0, 0.0, 0.0))
            f.add_bolt(f"PostBoltB_{pi}_{hz:.2f}", (px, 0.095, hz), 0.011, 0.016, "forged_steel", rot_deg=(90.0, 0.0, 0.0))

    # 3 Horizontal weathered cross-rails spanning X = -1.22 .. +1.22
    for ri, rz in enumerate([0.36, 0.86, 1.34]):
        f.add_box(f"CrossRail_{ri}", (2.44, 0.048, 0.092), (0.0, -0.022, rz), "fence_wood", bevel_w=0.004, uv_scale=0.85)

    # 12 Slightly organic vertical weathered slats across front face (-Y)
    slat_count = 12
    for si in range(slat_count):
        frac = float(si) / float(slat_count - 1)
        sx = -1.10 + frac * 2.20
        # Deterministic slight hand-nailed Soviet variation
        h_var = 1.46 + 0.05 * math.sin(si * 2.17)
        tilt_y = 1.15 * math.cos(si * 1.73)
        f.add_box(
            f"VertSlat_{si}",
            (0.115, 0.024, h_var),
            (sx, -0.058, 0.14 + h_var * 0.5),
            "fence_wood",
            rot_deg=(0.0, tilt_y, 0.0),
            bevel_w=0.003,
            uv_scale=0.95,
        )
        # Rusted iron nail-plate/rivet heads at top and bottom rail intersections
        for nz in [0.36, 1.34]:
            f.add_bolt(f"SlatNail_{si}_{nz:.2f}", (sx, -0.072, nz), 0.007, 0.008, "rusted_iron", rot_deg=(90.0, 0.0, 0.0))

    # Iconic crisscrossed diagonal X-brace slats on back/front framing for classic Soviet snow-shield look
    f.add_box("DiagBrace_A", (2.48, 0.026, 0.095), (0.0, 0.012, 0.85), "fence_wood", rot_deg=(0.0, 27.0, 0.0), bevel_w=0.003, uv_scale=0.85)
    f.add_box("DiagBrace_B", (2.48, 0.026, 0.095), (0.0, 0.036, 0.85), "fence_wood", rot_deg=(0.0, -27.0, 0.0), bevel_w=0.003, uv_scale=0.85)
    # Center iron X-intersection gusset plate + 4 bolts
    f.add_box("CenterGusset", (0.16, 0.018, 0.16), (0.0, 0.055, 0.85), "forged_steel", bevel_w=0.002)
    for gx, gz in [(-0.045, 0.045), (0.045, 0.045), (-0.045, -0.045), (0.045, -0.045)]:
        f.add_bolt(f"GussetBolt_{gx:.2f}_{gz:.2f}", (gx, 0.068, 0.85 + gz), 0.009, 0.012, "rusted_iron", rot_deg=(90.0, 0.0, 0.0))

    # Subtle drifted snow cushions piled on top rail and along ground base
    f.add_box("TopSnowDriftL", (0.92, 0.075, 0.048), (-0.54, -0.025, 1.402), "snow_cap", rot_deg=(0.0, 1.8, 0.0), bevel_w=0.014)
    f.add_box("TopSnowDriftR", (0.86, 0.072, 0.042), (0.58, -0.025, 1.398), "snow_cap", rot_deg=(0.0, -2.2, 0.0), bevel_w=0.014)
    f.add_box("BaseSnowBankF", (2.36, 0.34, 0.22), (0.0, -0.10, 0.05), "snow_cap", rot_deg=(12.0, 0.0, 0.0), bevel_w=0.045)
    f.add_box("BaseSnowBankB", (2.28, 0.42, 0.20), (0.0, 0.26, 0.03), "snow_cap", rot_deg=(-10.0, 0.0, 0.0), bevel_w=0.045)

    f.join_and_export(os.path.join(OUT_DIR, "soviet_snow_fence_panel.glb"))


# =============================================================================
# 3. WEATHERED 1984 SOVIET TELEGRAPH POLE CAD ('столб с пасынком')
# =============================================================================
def forge_telegraph_pole_cad() -> None:
    clear_scene()
    mats = build_materials()
    col = create_collection("SovietTelegraphPoleCAD")
    f = PropForge(col, mats, "TelegraphPole")

    # Tapered 16-sided creosote timber pole (Z = -0.35 .. +6.65)
    f.add_cyl("MainTimberPole", 0.168, 0.112, 7.00, (0.0, 0.0, 3.15), "pole_wood", segs=16, bevel_w=0.003, uv_scale=0.6)
    # Conical sheet-metal rain cap on pole crown
    f.add_cyl("PoleRainCap", 0.128, 0.018, 0.10, (0.0, 0.0, 6.69), "forged_steel", segs=16, bevel_w=0.002)

    # Iconic 1984 Soviet Concrete Ground Stub ('пасынок') strapped to side (+X) with 3 bolted steel bands
    f.add_box("ConcreteStubPost", (0.16, 0.18, 1.95), (0.23, 0.0, 0.62), "concrete_dark", bevel_w=0.008, uv_scale=0.7)
    f.add_box("ConcreteStubBevelCap", (0.15, 0.17, 0.09), (0.23, 0.0, 1.62), "concrete_dark", rot_deg=(0.0, 18.0, 0.0), bevel_w=0.006)
    for bi, bz in enumerate([0.32, 0.88, 1.44]):
        f.add_box(f"StubClampStrap_{bi}", (0.50, 0.24, 0.055), (0.10, 0.0, bz), "rusted_iron", bevel_w=0.003)
        for sy in [-0.128, 0.128]:
            f.add_bolt(f"StubClampBolt_{bi}_{sy:.2f}", (0.10, sy, bz), 0.015, 0.022, "forged_steel", rot_deg=(90.0, 0.0, 0.0))

    # Forest-side (+Y in Blender = -Z in Godot) diagonal kick-brace timber + steel brackets
    f.add_tube_between(
        "ForestKickBrace",
        (0.0, 1.05, -0.25),
        (0.0, 0.11, 2.75),
        0.105,
        0.088,
        "pole_wood",
        segs=12,
        bevel_w=0.002,
    )
    f.add_cyl("KickBraceTopCollar", 0.158, 0.154, 0.11, (0.0, 0.0, 2.72), "rusted_iron", segs=16, bevel_w=0.002)
    f.add_box("KickBraceGusset", (0.12, 0.22, 0.14), (0.0, 0.14, 2.72), "forged_steel", bevel_w=0.003)
    for sx in [-0.068, 0.068]:
        f.add_bolt(f"KickBolt_{sx:.2f}", (sx, 0.16, 2.72), 0.014, 0.020, "forged_steel", rot_deg=(0.0, 90.0, 0.0))

    # Vertical galvanized conduit pipe + steel junction box on pole flank (-X)
    f.add_cyl("ConduitPipe", 0.022, 0.022, 4.95, (-0.155, 0.0, 2.95), "forged_steel", segs=10, bevel_w=0.001)
    for cz in [1.10, 2.30, 3.50, 4.70]:
        f.add_cyl(f"ConduitClamp_{cz:.1f}", 0.032, 0.032, 0.045, (-0.155, 0.0, cz), "rusted_iron", segs=10, bevel_w=0.001)
    f.add_box("PoleJunctionBox", (0.14, 0.24, 0.34), (-0.19, 0.0, 2.15), "forged_steel", bevel_w=0.005)
    f.add_box("PoleJunctionLid", (0.024, 0.22, 0.31), (-0.265, 0.0, 2.15), "rusted_iron", bevel_w=0.003)
    for jz in [2.04, 2.26]:
        f.add_bolt(f"JunctBolt_{jz:.2f}", (-0.28, 0.08, jz), 0.009, 0.012, "forged_steel", rot_deg=(0.0, 90.0, 0.0))

    # Main Upper Crossarm at Z = 6.15 (spanning Blender Y = -0.86 .. +0.86 => Godot Z = -0.86 .. +0.86!)
    # Matches wire insulator tips at Godot (0, 6.35, +/-0.70) == Blender (0, +/-0.70, 6.35)!
    f.add_box("MainCrossarm", (0.125, 1.72, 0.125), (0.0, 0.0, 6.15), "crossarm_wood", bevel_w=0.005, uv_scale=0.8)
    f.add_box("CrossarmSaddlePlate", (0.165, 0.26, 0.165), (0.0, 0.0, 6.15), "forged_steel", bevel_w=0.003)
    f.add_cyl("CrossarmPoleBand", 0.126, 0.126, 0.095, (0.0, 0.0, 6.15), "rusted_iron", segs=16, bevel_w=0.002)
    for sx in [-0.092, 0.092]:
        for sy in [-0.085, 0.085]:
            f.add_bolt(f"ArmPlateBolt_{sx:.2f}_{sy:.2f}", (sx, sy, 6.15), 0.013, 0.018, "forged_steel", rot_deg=(0.0, 90.0, 0.0))

    # Twin Diagonal Iron V-Braces under Main Crossarm
    for sy in [-1.0, 1.0]:
        f.add_tube_between(
            f"CrossarmVBrace_{sy:.0f}",
            (0.0, sy * 0.08, 5.52),
            (0.0, sy * 0.56, 6.10),
            0.018,
            0.018,
            "rusted_iron",
            segs=8,
            bevel_w=0.001,
        )
        f.add_bolt(f"VBraceTopBolt_{sy:.0f}", (0.0, sy * 0.56, 6.08), 0.014, 0.022, "forged_steel", rot_deg=(0.0, 90.0, 0.0))
    f.add_cyl("VBraceLowerCollar", 0.132, 0.132, 0.075, (0.0, 0.0, 5.52), "rusted_iron", segs=16, bevel_w=0.002)

    # Secondary Lower Telecom Crossarm at Z = 5.38 (compact 1.12m wide)
    f.add_box("SubCrossarm", (0.095, 1.12, 0.095), (0.0, 0.0, 5.38), "crossarm_wood", bevel_w=0.004, uv_scale=0.8)
    f.add_box("SubCrossarmClamp", (0.145, 0.20, 0.125), (0.0, 0.0, 5.38), "forged_steel", bevel_w=0.002)

    # Multi-Skirted Dimmed Glazed Ceramic Petticoat Insulators (muted weathered porcelain, NOT bright white dots!)
    # Primary tips at Blender (0, +/-0.70, 6.35) => exact match for Godot catenary wires!
    def add_insulator(tag: str, iy: float, z_base: float, scale: float = 1.0) -> None:
        # Steel spindle pin
        f.add_cyl(f"InsPin_{tag}", 0.014 * scale, 0.012 * scale, 0.14 * scale, (0.0, iy, z_base + 0.06 * scale), "forged_steel", segs=10, bevel_w=0.001)
        f.add_cyl(f"InsWasher_{tag}", 0.030 * scale, 0.030 * scale, 0.016 * scale, (0.0, iy, z_base + 0.008 * scale), "rusted_iron", segs=10, bevel_w=0.001)
        # Lower porcelain skirt
        f.add_cyl(f"InsSkirtBot_{tag}", 0.056 * scale, 0.042 * scale, 0.052 * scale, (0.0, iy, z_base + 0.112 * scale), "porcelain_aged", segs=14, bevel_w=0.002)
        # Upper porcelain skirt
        f.add_cyl(f"InsSkirtTop_{tag}", 0.048 * scale, 0.034 * scale, 0.048 * scale, (0.0, iy, z_base + 0.155 * scale), "porcelain_aged", segs=14, bevel_w=0.002)
        # Crown neck groove & dome
        f.add_cyl(f"InsCrown_{tag}", 0.032 * scale, 0.022 * scale, 0.036 * scale, (0.0, iy, z_base + 0.190 * scale), "porcelain_aged", segs=14, bevel_w=0.002)

    add_insulator("MainA", -0.70, 6.21, 1.0)
    add_insulator("MainB", 0.70, 6.21, 1.0)
    add_insulator("MainMidL", -0.34, 6.21, 0.85)
    add_insulator("MainMidR", 0.34, 6.21, 0.85)
    add_insulator("SubA", -0.44, 5.425, 0.78)
    add_insulator("SubB", 0.44, 5.425, 0.78)

    # Subtle snow drift strips atop the horizontal crossarms
    f.add_box("CrossarmSnowL", (0.095, 0.36, 0.032), (0.0, -0.52, 6.224), "snow_cap", bevel_w=0.008)
    f.add_box("CrossarmSnowR", (0.095, 0.36, 0.032), (0.0, 0.52, 6.224), "snow_cap", bevel_w=0.008)

    f.join_and_export(os.path.join(OUT_DIR, "soviet_telegraph_pole_cad.glb"))


# =============================================================================
# 4. SOVIET GOOSENECK SODIUM STREETLAMP ARM & RIBBED RKU-01 LUMINAIRE HOOD
# =============================================================================
def forge_sodium_lamp_arm_cad() -> None:
    clear_scene()
    mats = build_materials()
    col = create_collection("SovietSodiumLampArmCAD")
    f = PropForge(col, mats, "SodiumLampArm")

    # Mounted at pole local (0, 5.65, 0); extends along Blender -Y (Godot +Z toward road) to -2.15m!
    # Pole clamping double-collar saddle + 4 bolts
    for cz in [-0.14, 0.14]:
        f.add_cyl(f"PoleClampRing_{cz:.2f}", 0.132, 0.132, 0.062, (0.0, 0.0, cz), "rusted_iron", segs=16, bevel_w=0.002)
        for sx in [-0.135, 0.135]:
            f.add_bolt(f"ClampBolt_{cz:.2f}_{sx:.2f}", (sx, -0.055, cz), 0.012, 0.018, "forged_steel", rot_deg=(90.0, 0.0, 0.0))
    f.add_box("ClampSpinePlate", (0.11, 0.055, 0.42), (0.0, -0.14, 0.0), "forged_steel", bevel_w=0.003)

    # Curved 5-segment tubular steel gooseneck arm reaching (-Y = -2.12, Z = +0.24)
    arm_pts = [
        (0.0, -0.14, 0.04),
        (0.0, -0.62, 0.22),
        (0.0, -1.16, 0.34),
        (0.0, -1.66, 0.34),
        (0.0, -2.02, 0.26),
    ]
    for si in range(len(arm_pts) - 1):
        f.add_tube_between(
            f"GooseneckSeg_{si}",
            arm_pts[si],
            arm_pts[si + 1],
            0.036,
            0.034,
            "rusted_iron",
            segs=12,
            bevel_w=0.001,
        )
        # Joint collar bead
        p_j = arm_pts[si + 1]
        f.add_cyl(f"GooseneckJoint_{si}", 0.042, 0.042, 0.042, p_j, "forged_steel", segs=12, rot_deg=(90.0, 0.0, 0.0), bevel_w=0.001)

    # Angled steel diagonal tension strut beneath gooseneck
    f.add_tube_between(
        "GooseneckUnderStrut",
        (0.0, -0.15, -0.16),
        (0.0, -1.06, 0.30),
        0.018,
        0.018,
        "forged_steel",
        segs=8,
        bevel_w=0.001,
    )

    # Ribbed Cast-Aluminum Soviet RKU-01 Cobra-Head Luminaire Housing centered at (0, -2.16, 0.24)
    hy = -2.16
    hz = 0.24
    # Main tapered upper housing shell
    f.add_box("LuminaireRearBody", (0.28, 0.34, 0.14), (0.0, hy + 0.14, hz + 0.04), "forged_steel", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.014)
    f.add_box("LuminaireFrontHood", (0.36, 0.44, 0.13), (0.0, hy - 0.12, hz + 0.01), "forged_steel", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.016)
    # 7 Raised cast cooling fins across luminaire spine
    for fi in range(7):
        fy = hy + 0.24 - fi * 0.082
        fw = 0.22 if fi < 2 else 0.30
        f.add_box(f"CoolingFin_{fi}", (fw, 0.018, 0.036), (0.0, fy, hz + 0.095 - fi * 0.005), "rusted_iron", bevel_w=0.002)

    # Side sheet-metal glare skirt lip & hinge latches
    for sx in [-0.185, 0.185]:
        f.add_box(f"HoodSideSkirt_{sx:.2f}", (0.018, 0.48, 0.072), (sx, hy - 0.10, hz - 0.038), "forged_steel", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.002)
        f.add_bolt(f"HoodLatch_{sx:.2f}", (sx * 1.06, hy - 0.16, hz - 0.032), 0.010, 0.014, "rusted_iron", rot_deg=(0.0, 90.0, 0.0))

    # Front visor lip & recessed ribbed glass sodium diffuser lens (material slot: 'lamp_lens')
    f.add_box("HoodFrontLip", (0.37, 0.028, 0.068), (0.0, hy - 0.34, hz - 0.052), "forged_steel", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.003)
    f.add_box("SodiumDiffuserLens", (0.28, 0.38, 0.058), (0.0, hy - 0.11, hz - 0.052), "lamp_lens", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.010)

    # Small snow cap perched on luminaire hood top
    f.add_box("HoodSnowCap", (0.26, 0.30, 0.028), (0.0, hy - 0.06, hz + 0.108), "snow_cap", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.008)

    f.join_and_export(os.path.join(OUT_DIR, "soviet_sodium_lamp_arm_cad.glb"))


def main() -> None:
    forge_snow_guide_stake()
    forge_snow_fence_panel()
    forge_telegraph_pole_cad()
    forge_sodium_lamp_arm_cad()
    print("[FORGE-ROADSIDE] All 4 Soviet roadside CAD GLBs exported & verified cleanly!")


if __name__ == "__main__":
    main()
