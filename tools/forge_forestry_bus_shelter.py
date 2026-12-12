"""Forge 115+ part 1984 Soviet Forestry Bus Shelter ('ПОСТ ЛЕСХОЗА') GLB for Sector 84.

Run via Blender 5.3 CLI:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/forge_forestry_bus_shelter.py

Coordinate convention:
  - Built in metric meters, Z-up, ground slab resting cleanly at Z=0.0 (apron top +0.14m).
  - Front opening faces Blender -Y (which exports with export_yup=True to Godot +Z toward road).
  - Exports to assets/models/exterior/soviet_forestry_bus_shelter.glb and validates:
      part_count >= 105, missing_uv == 0, missing_tan == 0, doubleSided == 0.
"""

from __future__ import annotations

import json
import math
import os
import struct
import sys

import bpy
from mathutils import Euler, Matrix, Vector


OUT_GLB = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "assets", "models", "exterior", "soviet_forestry_bus_shelter.glb")
)

MAT_DEFS: dict[str, tuple[tuple[float, float, float, float], float, float]] = {
    "concrete_dark": ((0.22, 0.24, 0.24, 1.0), 0.0, 0.88),
    "precast_concrete": ((0.38, 0.40, 0.39, 1.0), 0.0, 0.84),
    "forged_steel": ((0.16, 0.18, 0.19, 1.0), 0.65, 0.48),
    "cast_iron": ((0.09, 0.10, 0.11, 1.0), 0.72, 0.56),
    "corrugated_cladding": ((0.19, 0.25, 0.22, 1.0), 0.42, 0.52),
    "enamel_olive": ((0.16, 0.23, 0.19, 1.0), 0.18, 0.50),
    "rusted_iron": ((0.23, 0.13, 0.09, 1.0), 0.52, 0.68),
    "bench_wood": ((0.34, 0.24, 0.17, 1.0), 0.0, 0.84),
    "brass": ((0.60, 0.46, 0.18, 1.0), 0.82, 0.34),
    "plaque_pad": ((0.08, 0.09, 0.08, 1.0), 0.05, 0.78),
    "hazard_yellow": ((0.85, 0.56, 0.08, 1.0), 0.10, 0.48),
    "alarm_red": ((0.66, 0.11, 0.09, 1.0), 0.12, 0.44),
    "glass_window": ((0.54, 0.68, 0.78, 0.36), 0.10, 0.14),
    "lamp_lens": ((1.0, 0.76, 0.40, 1.0), 0.0, 0.20),
    "porcelain_white": ((0.78, 0.76, 0.70, 1.0), 0.05, 0.24),
    "snow_cap": ((0.68, 0.76, 0.84, 1.0), 0.0, 0.76),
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
            if name == "glass_window":
                bsdf.inputs["Alpha"].default_value = 0.38
            elif name == "lamp_lens" and "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = (1.0, 0.68, 0.28, 1.0)
                bsdf.inputs["Emission Strength"].default_value = 2.2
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


class ShelterForge:
    def __init__(self, col: bpy.types.Collection, mats: dict[str, bpy.types.Material]) -> None:
        self.col = col
        self.mats = mats
        self.parts_by_mat: dict[str, list[bpy.types.Object]] = {k: [] for k in mats}
        self.part_count = 0

    def _register(self, obj: bpy.types.Object, mat_key: str, bevel_w: float = 0.004, segs: int = 2) -> bpy.types.Object:
        for c in list(obj.users_collection):
            c.objects.unlink(obj)
        self.col.objects.link(obj)
        obj.data.materials.clear()
        obj.data.materials.append(self.mats[mat_key])
        apply_bevel_and_normals(obj, bevel_w=bevel_w, segs=segs)
        write_box_uvs_preserve_normals(obj, uv_scale=1.0)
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
    ) -> bpy.types.Object:
        bpy.ops.mesh.primitive_cube_add(size=1.0, location=center)
        obj = bpy.context.active_object
        obj.name = name
        obj.scale = size
        obj.rotation_euler = Euler([math.radians(a) for a in rot_deg], "XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        return self._register(obj, mat_key, bevel_w=bevel_w)

    def add_cyl(
        self,
        name: str,
        r_bot: float,
        r_top: float,
        depth: float,
        center: tuple[float, float, float],
        mat_key: str,
        segs: int = 24,
        rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
        bevel_w: float = 0.002,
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
        return self._register(obj, mat_key, bevel_w=bevel_w, segs=1)

    def add_bolt(
        self,
        name: str,
        center: tuple[float, float, float],
        radius: float = 0.016,
        height: float = 0.020,
        mat_key: str = "cast_iron",
        rot_deg: tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> bpy.types.Object:
        return self.add_cyl(name, radius, radius, height, center, mat_key, segs=6, rot_deg=rot_deg, bevel_w=0.0015)

    def add_tube_between(
        self,
        name: str,
        p0: tuple[float, float, float],
        p1: tuple[float, float, float],
        radius: float,
        mat_key: str,
        segs: int = 16,
    ) -> bpy.types.Object:
        v0 = Vector(p0)
        v1 = Vector(p1)
        vec = v1 - v0
        length = vec.length
        mid = (v0 + v1) * 0.5
        quat = Vector((0.0, 0.0, 1.0)).rotation_difference(vec.normalized())
        bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=radius, depth=length, end_fill_type="NGON", location=mid)
        obj = bpy.context.active_object
        obj.name = name
        obj.rotation_euler = quat.to_euler("XYZ")
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        return self._register(obj, mat_key, bevel_w=0.0, segs=1)


def roof_z_at_y(y_bl: float) -> float:
    """Roof deck bottom Z in Blender Z-up for a 6 deg backward slope (high at -Y front)."""
    # Pivot at (y=0.0, z=2.66), slope -6 deg down toward +Y rear
    return 2.66 - math.tan(math.radians(6.0)) * y_bl


def build_shelter(forge: ShelterForge) -> None:
    # =========================================================================
    # TIER 1 — CONCRETE FOUNDATION, WAINSCOT COFFERS, H-COLUMNS & RAFTERS (~30 parts)
    # =========================================================================
    forge.add_box("SlabApron", (4.90, 2.80, 0.24), (0.0, 0.02, 0.02), "concrete_dark", bevel_w=0.012)
    forge.add_box("SlabFrontCurbStep", (4.94, 0.22, 0.10), (0.0, -1.32, -0.02), "precast_concrete", bevel_w=0.008)
    forge.add_box("WheelStopW", (0.58, 0.24, 0.16), (-1.98, -1.24, 0.20), "precast_concrete", bevel_w=0.010)
    forge.add_box("WheelStopE", (0.58, 0.24, 0.16), (1.98, -1.24, 0.20), "precast_concrete", bevel_w=0.010)

    # Lower concrete wainscot walls + chamfered coping caps
    forge.add_box("WainscotRear", (4.52, 0.18, 0.78), (0.0, 1.08, 0.53), "precast_concrete", bevel_w=0.006)
    forge.add_box("WainscotRearCap", (4.58, 0.24, 0.06), (0.0, 1.08, 0.94), "concrete_dark", bevel_w=0.005)
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"WainscotSide_{tag}", (0.18, 2.12, 0.84), (sx * 2.18, 0.08, 0.56), "precast_concrete", bevel_w=0.006)
        forge.add_box(f"WainscotSideCap_{tag}", (0.24, 2.18, 0.06), (sx * 2.18, 0.08, 1.00), "concrete_dark", bevel_w=0.005)
        # Exterior PO-2 style concrete relief coffers on outer side wainscot
        for ci, cy in enumerate([-0.48, 0.54]):
            forge.add_box(
                f"SideCoffer_{tag}_{ci}",
                (0.04, 0.62, 0.52),
                (sx * 2.275, cy, 0.54),
                "concrete_dark",
                rot_deg=(45.0 if sx > 0 else -45.0, 0.0, 0.0) if False else (0.0, 0.0, 0.0),
                bevel_w=0.006,
            )

    # Rear exterior concrete coffers
    for ri, rx in enumerate([-1.44, 0.0, 1.44]):
        forge.add_box(f"RearCoffer_{ri}", (1.02, 0.04, 0.48), (rx, 1.18, 0.53), "concrete_dark", bevel_w=0.006)

    # 4 Main Steel H-Columns + 2 Rear Mullion Posts + Anchor Baseplates + Corner Knee Braces
    col_coords = [
        ("FL", -2.18, -0.88),
        ("FR", 2.18, -0.88),
        ("RL", -2.18, 1.08),
        ("RR", 2.18, 1.08),
    ]
    for cname, cx, cy in col_coords:
        cz_top = roof_z_at_y(cy) - 0.02
        ch = cz_top - 0.14
        forge.add_box(f"Col_{cname}", (0.14, 0.14, ch), (cx, cy, 0.14 + ch * 0.5), "forged_steel", bevel_w=0.004)
        forge.add_box(f"ColBasePlate_{cname}", (0.28, 0.28, 0.03), (cx, cy, 0.155), "cast_iron", bevel_w=0.003)
        for bx in (-0.10, 0.10):
            for by in (-0.10, 0.10):
                forge.add_bolt(f"ColBolt_{cname}_{int(bx*10)}_{int(by*10)}", (cx + bx, cy + by, 0.175), 0.015, 0.022, "cast_iron")

    for mi, mx in enumerate([-0.72, 0.72]):
        mz_top = roof_z_at_y(1.08) - 0.02
        mh = mz_top - 0.94
        forge.add_box(f"RearMullion_{mi}", (0.10, 0.12, mh), (mx, 1.08, 0.94 + mh * 0.5), "forged_steel", bevel_w=0.003)

    # Perimeter Top Ring Beams + 5 Roof Rafters (6 deg slope)
    forge.add_box("TopBeamFront", (4.54, 0.14, 0.14), (0.0, -0.88, roof_z_at_y(-0.88) - 0.07), "forged_steel", bevel_w=0.004)
    forge.add_box("TopBeamRear", (4.54, 0.14, 0.14), (0.0, 1.08, roof_z_at_y(1.08) - 0.07), "forged_steel", bevel_w=0.004)
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"TopBeamSide_{tag}", (0.14, 2.12, 0.14), (sx * 2.18, 0.10, roof_z_at_y(0.10) - 0.07), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.004)

    for ri, rx in enumerate([-2.16, -1.08, 0.0, 1.08, 2.16]):
        forge.add_box(f"RoofRafter_{ri}", (0.09, 2.94, 0.12), (rx, 0.02, roof_z_at_y(0.02) - 0.01), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.003)

    # 6 Diagonal Corner Knee-Brace Gussets
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"KneeFront_{tag}", (0.08, 0.08, 0.58), (sx * 1.94, -0.88, 2.48), "forged_steel", rot_deg=(0.0, sx * 45.0, 0.0), bevel_w=0.003)
        forge.add_box(f"KneeSideF_{tag}", (0.08, 0.08, 0.54), (sx * 2.18, -0.66, 2.46), "forged_steel", rot_deg=(45.0, 0.0, 0.0), bevel_w=0.003)
        forge.add_box(f"KneeSideR_{tag}", (0.08, 0.08, 0.54), (sx * 2.18, 0.86, 2.30), "forged_steel", rot_deg=(-45.0, 0.0, 0.0), bevel_w=0.003)

    # =========================================================================
    # TIER 2 — CORRUGATED CLADDING, SIDE WINDOWS, RIBBED ROOF, SNOW & GUTTER (~48 parts)
    # =========================================================================
    # Rear upper wall backing + 15 vertical trapezoidal corrugated ribs
    forge.add_box("RearWallSheet", (4.24, 0.05, 1.54), (0.0, 1.08, 1.72), "enamel_olive", bevel_w=0.002)
    forge.add_box("RearWallKickRust", (4.24, 0.07, 0.16), (0.0, 1.08, 1.02), "rusted_iron", bevel_w=0.003)
    for ri in range(15):
        rx = -2.02 + ri * (4.04 / 14.0)
        if abs(rx - (-0.72)) < 0.08 or abs(rx - 0.72) < 0.08:
            continue
        forge.add_box(f"RearCorrugRib_{ri:02d}", (0.10, 0.085, 1.48), (rx, 1.08, 1.72), "corrugated_cladding", bevel_w=0.003)

    # Side upper walls (rear half closed corrugated, front half 2-pane windbreak windows)
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"SideWallBack_{tag}", (0.05, 0.92, 1.56), (sx * 2.18, 0.54, 1.78), "enamel_olive", bevel_w=0.002)
        forge.add_box(f"SideWallKickRust_{tag}", (0.07, 1.84, 0.12), (sx * 2.18, 0.08, 1.06), "rusted_iron", bevel_w=0.003)
        for sri in range(4):
            ry = 0.22 + sri * 0.21
            forge.add_box(f"SideCorrugRib_{tag}_{sri}", (0.085, 0.09, 1.50), (sx * 2.18, ry, 1.78), "corrugated_cladding", bevel_w=0.003)

        # Windbreak window frame + center transom + frosted panes
        forge.add_box(f"WinFrameTop_{tag}", (0.09, 0.96, 0.07), (sx * 2.18, -0.38, 2.38), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.003)
        forge.add_box(f"WinFrameBot_{tag}", (0.09, 0.96, 0.07), (sx * 2.18, -0.38, 1.12), "forged_steel", bevel_w=0.003)
        forge.add_box(f"WinFrameBack_{tag}", (0.09, 0.07, 1.32), (sx * 2.18, 0.06, 1.75), "forged_steel", bevel_w=0.003)
        forge.add_box(f"WinTransomMid_{tag}", (0.08, 0.90, 0.05), (sx * 2.18, -0.38, 1.75), "forged_steel", bevel_w=0.002)
        forge.add_box(f"WinGlassPaneTop_{tag}", (0.022, 0.86, 0.56), (sx * 2.18, -0.38, 2.06), "glass_window", bevel_w=0.001)
        forge.add_box(f"WinGlassPaneBot_{tag}", (0.022, 0.86, 0.56), (sx * 2.18, -0.38, 1.43), "glass_window", bevel_w=0.001)

    # Cantilevered Pitched Ribbed Canopy Roof + Fascia Drip Trim + Crimson Frieze + Snow Cap
    rz_mid = roof_z_at_y(0.02) + 0.08
    forge.add_box("RoofDeckCore", (5.16, 3.12, 0.08), (0.0, 0.02, rz_mid), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.004)
    for rri in range(15):
        rx = -2.42 + rri * (4.84 / 14.0)
        forge.add_box(f"RoofDeckRib_{rri:02d}", (0.11, 3.14, 0.055), (rx, 0.02, rz_mid + 0.045), "corrugated_cladding", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.003)

    # Roof Drip Fascia Framing (4 edges) + Crimson Soviet Frieze Bar
    forge.add_box("RoofFasciaFront", (5.26, 0.08, 0.20), (0.0, -1.52, roof_z_at_y(-1.52) + 0.04), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.004)
    forge.add_box("RoofFasciaRear", (5.26, 0.08, 0.16), (0.0, 1.56, roof_z_at_y(1.56) + 0.05), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.004)
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"RoofFasciaSide_{tag}", (0.08, 3.16, 0.18), (sx * 2.59, 0.02, rz_mid + 0.01), "forged_steel", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.004)
    forge.add_box("RoofCrimsonFrieze", (5.28, 0.05, 0.075), (0.0, -1.55, roof_z_at_y(-1.55) + 0.12), "alarm_red", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.003)

    # Sculpted Winter Snow Drift Blanket on Upper Roof
    forge.add_box("RoofSnowDriftMain", (4.92, 2.86, 0.085), (0.0, 0.10, rz_mid + 0.085), "snow_cap", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.025)
    forge.add_box("RoofSnowLipFront", (4.84, 0.34, 0.065), (0.0, -1.24, roof_z_at_y(-1.24) + 0.115), "snow_cap", rot_deg=(-6.0, 0.0, 0.0), bevel_w=0.020)

    # Rear Rain Gutter + Vertical Downspout + 3 Pipe Collars + Splash Elbow
    forge.add_box("RearGutterTrough", (5.16, 0.14, 0.10), (0.0, 1.62, roof_z_at_y(1.62) + 0.01), "rusted_iron", bevel_w=0.004)
    forge.add_cyl("DownspoutPipe", 0.046, 0.046, 2.38, (2.34, 1.48, 1.38), "rusted_iron", segs=24, bevel_w=0.002)
    forge.add_cyl("DownspoutElbow", 0.050, 0.046, 0.24, (2.34, 1.56, 0.22), "rusted_iron", segs=24, rot_deg=(55.0, 0.0, 0.0), bevel_w=0.002)
    for dci, dz in enumerate([0.65, 1.45, 2.15]):
        forge.add_cyl(f"DownspoutCollar_{dci}", 0.058, 0.058, 0.045, (2.34, 1.48, dz), "forged_steel", segs=24, bevel_w=0.002)

    # Front Fascia Sign Lightbox + Rain Hood + 2 Curved Gooseneck Sign Lamps
    # Positioned cleanly below RoofFasciaFront (bottom 2.76m) so zero overhang clips signage
    forge.add_box("FasciaSignHousing", (3.08, 0.10, 0.46), (0.0, -1.32, 2.46), "forged_steel", bevel_w=0.004)
    forge.add_box("FasciaSignFacePad", (2.94, 0.05, 0.40), (0.0, -1.36, 2.46), "plaque_pad", bevel_w=0.003)
    forge.add_box("FasciaSignTopTrim", (3.12, 0.12, 0.05), (0.0, -1.33, 2.71), "alarm_red", bevel_w=0.003)
    forge.add_box("FasciaSignRainHood", (3.18, 0.28, 0.035), (0.0, -1.44, 2.76), "forged_steel", rot_deg=(12.0, 0.0, 0.0), bevel_w=0.003)
    for gx, gtag in [(-0.96, "L"), (0.96, "R")]:
        forge.add_tube_between(f"GooseneckStemA_{gtag}", (gx, -1.32, 2.73), (gx, -1.68, 2.86), 0.016, "cast_iron", segs=16)
        forge.add_tube_between(f"GooseneckStemB_{gtag}", (gx, -1.68, 2.86), (gx, -1.78, 2.73), 0.016, "cast_iron", segs=16)
        forge.add_cyl(f"GooseneckShade_{gtag}", 0.095, 0.038, 0.12, (gx, -1.76, 2.67), "enamel_olive", segs=24, rot_deg=(-28.0, 0.0, 0.0), bevel_w=0.002)
        forge.add_cyl(f"GooseneckBulb_{gtag}", 0.052, 0.052, 0.05, (gx, -1.74, 2.64), "lamp_lens", segs=20, rot_deg=(-28.0, 0.0, 0.0), bevel_w=0.002)

    # =========================================================================
    # TIER 3 — BENCH, TRASH URN, NOTICE BOARD, CEILING CAGE LAMP, CONDUIT & BUS TOTEM (~42 parts)
    # =========================================================================
    # Slatted Waiting Bench (3.15m wide at Y_bl = +0.62 -> Godot Z = -0.62)
    for li, lx in enumerate([-1.42, -0.48, 0.48, 1.42]):
        forge.add_box(f"BenchLegFront_{li}", (0.06, 0.06, 0.36), (lx, 0.44, 0.32), "cast_iron", bevel_w=0.003)
        forge.add_box(f"BenchLegRear_{li}", (0.06, 0.06, 0.78), (lx, 0.80, 0.53), "cast_iron", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.003)
        forge.add_box(f"BenchCrossBrace_{li}", (0.05, 0.42, 0.05), (lx, 0.62, 0.46), "cast_iron", bevel_w=0.002)
        forge.add_box(f"BenchFootPlate_{li}", (0.14, 0.46, 0.025), (lx, 0.62, 0.152), "cast_iron", bevel_w=0.002)
        forge.add_bolt(f"BenchFootBoltF_{li}", (lx, 0.44, 0.172), 0.012, 0.016, "cast_iron")
        forge.add_bolt(f"BenchFootBoltR_{li}", (lx, 0.80, 0.172), 0.012, 0.016, "cast_iron")

    for si in range(4):
        sy = 0.44 + si * 0.105
        forge.add_box(f"BenchSeatPlank_{si}", (3.16, 0.088, 0.042), (0.0, sy, 0.505), "bench_wood", bevel_w=0.004)
    for bi in range(3):
        bz = 0.63 + bi * 0.115
        by = 0.78 + bi * 0.016
        forge.add_box(f"BenchBackPlank_{bi}", (3.16, 0.038, 0.090), (0.0, by, bz), "bench_wood", rot_deg=(8.0, 0.0, 0.0), bevel_w=0.004)

    # Classic Cylindrical Soviet Metal Trash Urn ("УРНА") at East Apron
    forge.add_cyl("UrnPedestal", 0.055, 0.055, 0.24, (1.76, -0.74, 0.26), "cast_iron", segs=20, bevel_w=0.002)
    forge.add_cyl("UrnBaseFlange", 0.14, 0.14, 0.03, (1.76, -0.74, 0.155), "cast_iron", segs=24, bevel_w=0.002)
    forge.add_cyl("UrnBody", 0.17, 0.19, 0.54, (1.76, -0.74, 0.62), "enamel_olive", segs=32, bevel_w=0.003)
    forge.add_cyl("UrnTopRim", 0.20, 0.20, 0.04, (1.76, -0.74, 0.89), "rusted_iron", segs=32, bevel_w=0.003)

    # Rear-Wall Framed Timetable & Propaganda Notice Board (facing Blender -Y -> Godot +Z)
    forge.add_box("NoticeFrameBody", (0.98, 0.06, 0.68), (-1.15, 0.96, 1.56), "forged_steel", bevel_w=0.004)
    forge.add_box("NoticeCrimsonHeader", (0.94, 0.04, 0.08), (-1.15, 0.94, 1.85), "alarm_red", bevel_w=0.002)
    forge.add_box("NoticeBackPlate", (0.88, 0.03, 0.56), (-1.15, 0.94, 1.53), "plaque_pad", bevel_w=0.002)
    forge.add_box("NoticeGlassPane", (0.86, 0.014, 0.54), (-1.15, 0.922, 1.53), "glass_window", bevel_w=0.001)
    for bx in (-0.43, 0.43):
        for bz in (-0.28, 0.28):
            forge.add_bolt(f"NoticeBolt_{int(bx*10)}_{int(bz*10)}", (-1.15 + bx, 0.925, 1.56 + bz), 0.012, 0.018, "brass", rot_deg=(90.0, 0.0, 0.0))

    # Overhead Caged Bulkhead Ceiling Lamp (at Y_bl = -0.18 -> Godot Z = +0.18)
    lamp_z = roof_z_at_y(-0.18) - 0.06
    forge.add_cyl("CeilingLampFlange", 0.15, 0.15, 0.05, (0.0, -0.18, lamp_z), "cast_iron", segs=24, bevel_w=0.003)
    forge.add_cyl("CeilingLampGlobe", 0.10, 0.085, 0.16, (0.0, -0.18, lamp_z - 0.10), "lamp_lens", segs=32, bevel_w=0.004)
    forge.add_cyl("CeilingLampGuardRing", 0.125, 0.125, 0.022, (0.0, -0.18, lamp_z - 0.12), "cast_iron", segs=24, bevel_w=0.002)
    for gi in range(6):
        ang = gi * 60.0
        rad = math.radians(ang)
        forge.add_box(
            f"CeilingLampCageRib_{gi}",
            (0.014, 0.014, 0.20),
            (math.cos(rad) * 0.12, -0.18 + math.sin(rad) * 0.12, lamp_z - 0.10),
            "cast_iron",
            bevel_w=0.001,
        )

    # Full Electrical Conduit Run + Weatherhead + Porcelain Insulators + Bolted Junction Box
    forge.add_box("WeatherheadArm", (0.26, 0.06, 0.06), (-1.96, 1.18, 2.74), "forged_steel", bevel_w=0.003)
    for pi, px in enumerate([-2.04, -1.88]):
        forge.add_cyl(f"WeatherheadInsul_{pi}", 0.032, 0.026, 0.09, (px, 1.24, 2.80), "porcelain_white", segs=16, bevel_w=0.002)
    forge.add_box("JunctBoxBody", (0.28, 0.12, 0.34), (-1.96, 0.96, 2.12), "cast_iron", bevel_w=0.004)
    forge.add_box("JunctBoxLid", (0.24, 0.03, 0.30), (-1.96, 0.895, 2.12), "enamel_olive", bevel_w=0.003)
    forge.add_cyl("JunctBoxGlandTop", 0.024, 0.024, 0.04, (-1.96, 0.96, 2.31), "brass", segs=12, bevel_w=0.002)
    forge.add_cyl("JunctBoxGlandBot", 0.024, 0.024, 0.04, (-1.96, 0.96, 1.93), "brass", segs=12, bevel_w=0.002)
    forge.add_tube_between("ConduitDropMain", (-1.96, 1.00, 2.74), (-1.96, 0.96, 2.31), 0.018, "forged_steel", segs=14)
    forge.add_tube_between("ConduitCeilingRunA", (-1.96, 0.96, 2.48), (-1.96, -0.18, roof_z_at_y(-0.18) - 0.04), 0.016, "forged_steel", segs=14)
    forge.add_tube_between("ConduitCeilingRunB", (-1.96, -0.18, roof_z_at_y(-0.18) - 0.04), (0.0, -0.18, lamp_z), 0.016, "forged_steel", segs=14)
    forge.add_tube_between("ConduitFasciaFeed", (0.0, -0.18, lamp_z), (0.0, -1.28, 2.68), 0.015, "forged_steel", segs=14)
    forge.add_tube_between("ConduitFasciaCross", (-0.96, -1.28, 2.68), (0.96, -1.28, 2.68), 0.014, "forged_steel", segs=14)
    for ci, cp in enumerate([(-1.96, 0.96, 2.58), (-1.96, 0.35, 2.54), (-1.00, -0.18, 2.60), (-0.48, -1.28, 2.68), (0.48, -1.28, 2.68)]):
        forge.add_box(f"ConduitClamp_{ci}", (0.055, 0.055, 0.035), cp, "cast_iron", bevel_w=0.002)

    # Standalone Bus-Stop Totem Pole on West Apron Edge (X = -2.98, Y_bl = -1.16 -> clear of roof overhang!)
    tx, ty = -2.98, -1.16
    forge.add_cyl("TotemFootingCollar", 0.22, 0.19, 0.20, (tx, ty, 0.08), "concrete_dark", segs=24, bevel_w=0.005)
    forge.add_cyl("TotemBaseFlange", 0.13, 0.13, 0.03, (tx, ty, 0.19), "cast_iron", segs=24, bevel_w=0.002)
    for ai in range(4):
        ang = math.radians(45.0 + ai * 90.0)
        forge.add_bolt(f"TotemBaseBolt_{ai}", (tx + math.cos(ang) * 0.095, ty + math.sin(ang) * 0.095, 0.215), 0.012, 0.018, "cast_iron")
    forge.add_cyl("TotemMastPost", 0.052, 0.048, 2.94, (tx, ty, 1.66), "forged_steel", segs=24, bevel_w=0.002)
    forge.add_box("TotemSignChassis", (0.58, 0.58, 0.58), (tx, ty, 2.76), "hazard_yellow", bevel_w=0.005)
    # 4 recessed dark plaque faces around the totem cube (West/-X, East/+X, Road/-Y, Forest/+Y)
    forge.add_box("TotemFaceW", (0.04, 0.48, 0.48), (tx - 0.29, ty, 2.76), "plaque_pad", bevel_w=0.002)
    forge.add_box("TotemFaceE", (0.04, 0.48, 0.48), (tx + 0.29, ty, 2.76), "plaque_pad", bevel_w=0.002)
    forge.add_box("TotemFaceFront", (0.48, 0.04, 0.48), (tx, ty - 0.29, 2.76), "plaque_pad", bevel_w=0.002)
    forge.add_box("TotemFaceBack", (0.48, 0.04, 0.48), (tx, ty + 0.29, 2.76), "plaque_pad", bevel_w=0.002)
    forge.add_cyl("TotemFinialCap", 0.10, 0.02, 0.12, (tx, ty, 3.16), "alarm_red", segs=20, bevel_w=0.002)

    # =========================================================================
    # TIER 4 — FRONT COLUMN HAZARD BUMPER GUARDS & EXTRA FASTENERS
    # =========================================================================
    for sx, tag in [(-1.0, "W"), (1.0, "E")]:
        forge.add_box(f"ColHazardGuard_{tag}", (0.168, 0.168, 0.62), (sx * 2.18, -0.88, 0.46), "hazard_yellow", bevel_w=0.004)
        forge.add_bolt(f"JunctBolt_{tag}", (-1.96 + sx * 0.095, 0.875, 2.12), 0.010, 0.016, "brass", rot_deg=(90.0, 0.0, 0.0))


def join_by_material(forge: ShelterForge) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for mat_key, objs in forge.parts_by_mat.items():
        if not objs:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.active_object
        joined.name = f"Shelter_{mat_key}"


def verify_glb(glb_path: str, expected_parts: int) -> None:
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
        f"[FORGE-SHELTER] parts={expected_parts} glb_meshes={len(gltf.get('meshes', []))} "
        f"prims={prim_count} missing_uv={missing_uv} missing_tan={missing_tan} doubleSided={double_sided}"
    )
    if expected_parts < 105:
        raise RuntimeError(f"Expected >= 105 CAD parts, got {expected_parts}")
    if missing_uv != 0 or missing_tan != 0 or double_sided != 0:
        raise RuntimeError(f"GLB validation failed: uv={missing_uv} tan={missing_tan} ds={double_sided}")


def main() -> None:
    clear_scene()
    mats = build_materials()
    col = create_collection("SovietForestryBusShelter")
    forge = ShelterForge(col, mats)
    build_shelter(forge)
    join_by_material(forge)

    os.makedirs(os.path.dirname(OUT_GLB), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB,
        export_format="GLB",
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    verify_glb(OUT_GLB, forge.part_count)
    print(f"[FORGE-SHELTER] Exported cleanly -> {OUT_GLB}")


if __name__ == "__main__":
    main()
