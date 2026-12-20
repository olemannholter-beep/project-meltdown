"""Blender 5.3 CLI Hard-Surface CAD Forge: 1984 Soviet GOST 10807-78 Road Signs.

Exports two BasisU-ready `.glb` assemblies to `res://assets/models/exterior/`:
  1. `soviet_speed_limit_sign_cad.glb`       — GOST 3.24 circular speed limit sign
  2. `soviet_highway_direction_sign_cad.glb` — GOST 5.20.1/5.21 twin-post illuminated highway sign

Coordinate Convention (Blender Z-up -> export_yup=True -> Godot +Y up, +Z front face):
  - Front sign faces point toward Blender -Y (Godot +Z).
  - Origin is grounded cleanly at Blender Z = 0.0 (Godot Y = 0.0).
"""

import json
import math
import sys
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import bmesh
import bpy
from mathutils import Euler, Vector

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parents[2]
TOOLS_DIR = REPO_ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from cad_forge_lib import (
    add_cable_gland,
    add_captive_slotted_screw,
    add_flange_collar,
    add_gost_hex_bolt,
    add_lathe_profile,
    bake_assembly_wear_colors,
    ensure_box_uvs,
    render_headless_clay_qc,
    verify_glb_contract,
)

OUT_SPEED_GLB = SCRIPT_DIR / "soviet_speed_limit_sign_cad.glb"
OUT_HIGHWAY_GLB = SCRIPT_DIR / "soviet_highway_direction_sign_cad.glb"
CLAY_QC_PNG = Path(
    r"C:\Users\olema\.gemini\antigravity\brain\ed5caeb1-19f2-4e2f-b0b2-b8efe61208ac\soviet_road_signs_v2_clay_qc.png"
)


class SignForge:
    def __init__(self, root_name: str) -> None:
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats: Dict[str, bpy.types.Material] = {}

    def make_mat(
        self,
        name: str,
        rgba: Tuple[float, float, float, float],
        metallic: float = 0.25,
        roughness: float = 0.48,
        emission: Optional[Tuple[float, float, float, float]] = None,
        emission_strength: float = 0.0,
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
                if emission is not None and "Emission Color" in bsdf.inputs:
                    bsdf.inputs["Emission Color"].default_value = emission
                    bsdf.inputs["Emission Strength"].default_value = emission_strength
        self.mats[name] = mat
        return mat

    def _finalize(
        self,
        name: str,
        bm: bmesh.types.BMesh,
        mat: bpy.types.Material,
        loc: Sequence[float] = (0.0, 0.0, 0.0),
        rot: Sequence[float] = (0.0, 0.0, 0.0),
        bevel_width: float = 0.002,
        bevel_segs: int = 2,
        uv_scale: float = 2.5,
        parent: Optional[bpy.types.Object] = None,
    ) -> bpy.types.Object:
        self.part_count += 1
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        ensure_box_uvs(bm, scale=uv_scale)
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        for p in me.polygons:
            p.use_smooth = True
        me.materials.append(mat)

        ob = bpy.data.objects.new(name, me)
        self.col.objects.link(ob)
        ob.location = Vector(loc)
        ob.rotation_euler = Euler(rot, "XYZ")
        ob.parent = parent if parent is not None else self.root

        if bevel_width > 0.0:
            bev = ob.modifiers.new("Bevel", "BEVEL")
            bev.width = bevel_width
            bev.segments = bevel_segs
            bev.limit_method = "ANGLE"
            bev.angle_limit = math.radians(32.0)
            bev.use_clamp_overlap = True
        wn = ob.modifiers.new("WeightedNormal", "WEIGHTED_NORMAL")
        wn.keep_sharp = True
        return ob

    def add_box(
        self,
        name: str,
        size: Sequence[float],
        loc: Sequence[float],
        mat: bpy.types.Material,
        rot: Sequence[float] = (0.0, 0.0, 0.0),
        bevel: float = 0.002,
        inset_support: bool = False,
        parent: Optional[bpy.types.Object] = None,
    ) -> bpy.types.Object:
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
        if inset_support and min(size) >= 0.018:
            bm.faces.ensure_lookup_table()
            bmesh.ops.inset_individual(bm, faces=bm.faces[:], thickness=min(0.008, min(size) * 0.2), depth=0.0)
        return self._finalize(name, bm, mat, loc=loc, rot=rot, bevel_width=bevel, parent=parent)

    def add_tube(
        self,
        name: str,
        p0: Sequence[float],
        p1: Sequence[float],
        radius: float,
        mat: bpy.types.Material,
        segs: int = 24,
        bevel: float = 0.001,
    ) -> bpy.types.Object:
        v0, v1 = Vector(p0), Vector(p1)
        vec = v1 - v0
        bm = bmesh.new()
        bmesh.ops.create_cone(
            bm, cap_ends=True, cap_tris=False, segments=segs, radius1=radius, radius2=radius, depth=vec.length
        )
        mid = (v0 + v1) * 0.5
        rot = vec.normalized().to_track_quat("Z", "Y").to_euler("XYZ")
        return self._finalize(name, bm, mat, loc=tuple(mid), rot=tuple(rot), bevel_width=bevel)

    def add_ubolt_clamp(self, prefix: str, post_x: float, post_y: float, z: float, post_r: float, mat_iron: bpy.types.Material) -> None:
        # Stamped steel saddle strap + U-bolt arch + twin GOST M8 hex bolts on rear
        self.add_box(f"{prefix}_Strap", (post_r * 2.5, 0.024, 0.032), (post_x, post_y - 0.024, z), mat_iron, bevel=0.0015)
        self.part_count += 1
        add_lathe_profile(
            f"{prefix}_CollarRing",
            profile_rz=[(post_r, -0.014), (post_r + 0.009, -0.014), (post_r + 0.009, 0.014), (post_r, 0.014)],
            segs=24, loc=(post_x, post_y, z), mat=mat_iron, parent=self.root, close_profile=True,
        )
        for sx in (-1.0, 1.0):
            self.part_count += 1
            add_gost_hex_bolt(
                f"{prefix}_Bolt_{'L' if sx < 0 else 'R'}", size="M8",
                loc=(post_x + sx * (post_r + 0.016), post_y - 0.038, z),
                rot=(math.radians(90.0), 0.0, 0.0),
                mat=mat_iron, parent=self.root, with_washer=True,
            )

    def add_grounded_post(self, prefix: str, px: float, py: float, height: float, mat_conc: bpy.types.Material, mat_steel: bpy.types.Material, mat_iron: bpy.types.Material) -> None:
        # Concrete collar footing (-0.15..+0.14) -> Bolted steel base flange collar -> 32-seg tubular steel post -> Weather cap
        self.part_count += 1
        add_lathe_profile(
            f"{prefix}_ConcreteFooting",
            profile_rz=[(0.0, -0.15), (0.165, -0.15), (0.160, 0.08), (0.135, 0.14), (0.0, 0.14)],
            segs=32, loc=(px, py, 0.0), mat=mat_conc, parent=self.root,
        )
        self.part_count += 9  # flange + 8 bolts
        add_flange_collar(
            f"{prefix}_BaseFlange", pipe_radius=0.042, flange_radius=0.105, thickness=0.018,
            bolt_count=8, bolt_size="M10", segs=32, loc=(px, py, 0.14),
            mat=mat_steel, bolt_mat=mat_iron, parent=self.root,
        )
        self.add_tube(f"{prefix}_Post", (px, py, 0.14), (px, py, height), 0.040, mat_steel, segs=32, bevel=0.001)
        self.part_count += 1
        add_lathe_profile(
            f"{prefix}_RainCap",
            profile_rz=[(0.0, 0.0), (0.048, 0.0), (0.050, 0.014), (0.036, 0.032), (0.0, 0.038)],
            segs=32, loc=(px, py, height), mat=mat_steel, parent=self.root,
        )

    def add_snow_arc(self, name: str, radius: float, width_y: float, loc: Sequence[float], mat_snow: bpy.types.Material) -> None:
        bm = bmesh.new()
        segs = 22
        ny = 5
        top_g = []
        bot_g = []
        for iy in range(ny + 1):
            v = iy / float(ny)
            yl = (v - 0.5) * width_y
            edge_k = math.sin(v * math.pi)
            row_t = []
            row_b = []
            for ix in range(segs + 1):
                u = ix / float(segs)
                ang = math.radians(32.0 + u * 116.0)
                taper = math.sin(u * math.pi) ** 0.55
                thick = (0.038 + 0.016 * math.sin(u * 9.0)) * taper * (0.45 + 0.55 * edge_k)
                r_b = radius - 0.006
                r_t = radius + thick
                row_b.append(bm.verts.new(Vector((math.cos(ang) * r_b, yl, math.sin(ang) * r_b))))
                row_t.append(bm.verts.new(Vector((math.cos(ang) * r_t, yl, math.sin(ang) * r_t))))
            bot_g.append(row_b)
            top_g.append(row_t)
        for iy in range(ny):
            for ix in range(segs):
                bm.faces.new((top_g[iy][ix], top_g[iy + 1][ix], top_g[iy + 1][ix + 1], top_g[iy][ix + 1]))
                bm.faces.new((bot_g[iy][ix], bot_g[iy][ix + 1], bot_g[iy + 1][ix + 1], bot_g[iy + 1][ix]))
        for ix in range(segs):
            bm.faces.new((top_g[0][ix], top_g[0][ix + 1], bot_g[0][ix + 1], bot_g[0][ix]))
            bm.faces.new((top_g[ny][ix], bot_g[ny][ix], bot_g[ny][ix + 1], top_g[ny][ix + 1]))
        for iy in range(ny):
            bm.faces.new((top_g[iy][0], bot_g[iy][0], bot_g[iy + 1][0], top_g[iy + 1][0]))
            bm.faces.new((top_g[iy][segs], top_g[iy + 1][segs], bot_g[iy + 1][segs], bot_g[iy][segs]))
        self._finalize(name, bm, mat_snow, loc=loc, bevel_width=0.0, uv_scale=3.0)

    def build_speed_sign(self) -> int:
        m_conc = self.make_mat("mat_sign_concrete", (0.28, 0.29, 0.28, 1.0), 0.02, 0.90)
        m_steel = self.make_mat("mat_sign_post_steel", (0.24, 0.26, 0.25, 1.0), 0.65, 0.56)
        m_iron = self.make_mat("mat_sign_iron", (0.12, 0.13, 0.13, 1.0), 0.85, 0.45)
        m_red = self.make_mat("mat_sign_red_border", (0.68, 0.10, 0.08, 1.0), 0.18, 0.42)
        m_face = self.make_mat("mat_sign_face", (0.86, 0.82, 0.72, 1.0), 0.08, 0.36)
        m_snow = self.make_mat("mat_sign_snow", (0.88, 0.91, 0.96, 1.0), 0.0, 0.86)

        self.add_grounded_post("SpeedPost", 0.0, 0.0, 2.74, m_conc, m_steel, m_iron)

        cz = 2.28
        # Rear vertical stiffening channel + 2 U-bolt saddle clamps
        self.add_box("RearStiffenerChannel", (0.12, 0.026, 0.68), (0.0, -0.044, cz), m_steel, bevel=0.002, inset_support=True)
        for idx, uz in enumerate((cz - 0.24, cz + 0.24)):
            self.add_ubolt_clamp(f"SpeedClamp_{idx}", 0.0, 0.0, uz, 0.040, m_iron)

        # 48-seg stamped circular backing pan (R=0.45m) + rolled red GOST 3.24 outer ring + cream face
        disk_rot = (math.radians(90.0), 0.0, 0.0)
        self.part_count += 1
        add_lathe_profile(
            "SignBackingPan",
            profile_rz=[(0.0, 0.0), (0.450, 0.0), (0.458, 0.014), (0.440, 0.020), (0.0, 0.020)],
            segs=48, loc=(0.0, -0.056, cz), rot=disk_rot, mat=m_steel, parent=self.root, bevel_width=0.001,
        )
        self.part_count += 1
        add_lathe_profile(
            "SignRedBorderRing",
            profile_rz=[
                (0.348, 0.010), (0.450, 0.010), (0.455, 0.022),
                (0.442, 0.030), (0.354, 0.030), (0.348, 0.022),
            ],
            segs=48, loc=(0.0, -0.056, cz), rot=disk_rot, mat=m_red, parent=self.root, close_profile=True, bevel_width=0.001,
        )
        self.part_count += 1
        add_lathe_profile(
            "SignCreamFace",
            profile_rz=[(0.0, 0.016), (0.352, 0.016), (0.352, 0.024), (0.0, 0.024)],
            segs=48, loc=(0.0, -0.056, cz), rot=disk_rot, mat=m_face, parent=self.root,
        )
        # 4 rear mounting rivets anchoring stiffening channel to pan
        for idx, (rx, rz) in enumerate(((-0.04, -0.25), (0.04, -0.25), (-0.04, 0.25), (0.04, 0.25))):
            self.part_count += 1
            add_captive_slotted_screw(
                f"PanRivet_{idx}", diameter=0.012,
                loc=(rx, -0.030, cz + rz), rot=(math.radians(-90.0), 0.0, 0.0), mat=m_iron, parent=self.root,
            )

        # Snow cap along upper rim of circular sign
        self.add_snow_arc("SpeedSignSnowCap", 0.450, 0.052, (0.0, -0.068, cz), m_snow)
        return self.part_count

    def build_highway_direction_sign(self) -> int:
        m_conc = self.make_mat("mat_sign_concrete", (0.28, 0.29, 0.28, 1.0), 0.02, 0.90)
        m_steel = self.make_mat("mat_sign_post_steel", (0.24, 0.26, 0.25, 1.0), 0.65, 0.56)
        m_iron = self.make_mat("mat_sign_iron", (0.12, 0.13, 0.13, 1.0), 0.85, 0.45)
        m_blue = self.make_mat("mat_sign_blue_enamel", (0.04, 0.14, 0.34, 1.0), 0.06, 0.64)
        m_trim = self.make_mat("mat_sign_trim", (0.88, 0.86, 0.80, 1.0), 0.08, 0.40)
        m_snow = self.make_mat("mat_sign_snow", (0.88, 0.91, 0.96, 1.0), 0.0, 0.86)
        m_bulb = self.make_mat(
            "mat_sign_lamp_bulb", (1.0, 0.86, 0.58, 1.0), 0.0, 0.18,
            emission=(1.0, 0.78, 0.40, 1.0), emission_strength=2.4,
        )

        post_xs = (-1.12, 1.12)
        for idx, px in enumerate(post_xs):
            self.add_grounded_post(f"HwyPost_{idx}", px, 0.0, 3.32, m_conc, m_steel, m_iron)
            # Rear diagonal brace strut anchored into concrete kicker block behind each post
            self.part_count += 1
            add_lathe_profile(
                f"RearKicker_{idx}",
                profile_rz=[(0.0, -0.10), (0.13, -0.10), (0.11, 0.10), (0.0, 0.10)],
                segs=20, loc=(px, 0.72, 0.0), mat=m_conc, parent=self.root,
            )
            self.add_tube(f"RearBrace_{idx}", (px, 0.72, 0.08), (px, 0.02, 2.02), 0.026, m_steel, segs=16)

        # Dual horizontal rear angle-iron crossbars + 4 U-bolt clamps
        cz = 2.48
        for ci, c_z in enumerate((cz - 0.46, cz + 0.46)):
            self.add_box(f"RearCrossbar_{ci}", (3.04, 0.044, 0.052), (0.0, -0.056, c_z), m_steel, bevel=0.002, inset_support=True)
            for px in post_xs:
                self.add_ubolt_clamp(f"HwyClamp_{ci}_{px:.2f}", px, 0.0, c_z, 0.040, m_iron)

        # Stamped 3.20 x 1.56 m highway signboard: backing plate + recessed deep navy enamel + crisp white trim border + divider bar
        bw, bh = 3.20, 1.56
        fy = -0.072
        self.add_box("HwySignBacking", (bw, 0.026, bh), (0.0, fy + 0.009, cz), m_steel, bevel=0.003, inset_support=True)
        self.add_box("HwySignBluePanel", (bw - 0.09, 0.014, bh - 0.09), (0.0, fy - 0.005, cz), m_blue, bevel=0.002, inset_support=True)
        # Rolled white outer trim frame (4 miter-beveled strips, 0.056m crisp width)
        self.add_box("TrimTop", (bw + 0.020, 0.022, 0.056), (0.0, fy - 0.011, cz + bh * 0.5 - 0.020), m_trim, bevel=0.003)
        self.add_box("TrimBot", (bw + 0.020, 0.022, 0.056), (0.0, fy - 0.011, cz - bh * 0.5 + 0.020), m_trim, bevel=0.003)
        self.add_box("TrimL", (0.056, 0.022, bh - 0.036), (-bw * 0.5 + 0.020, fy - 0.011, cz), m_trim, bevel=0.003)
        self.add_box("TrimR", (0.056, 0.022, bh - 0.036), (bw * 0.5 - 0.020, fy - 0.011, cz), m_trim, bevel=0.003)
        # Flush horizontal white GOST divider bar separating Primary Row 1 from Secondary Row 2 (z = cz - 0.12)
        self.add_box("TrimDivider", (2.88, 0.008, 0.032), (0.0, fy - 0.012, cz - 0.12), m_trim, bevel=0.0015)

        # 14 Perimeter domed screws fastening signboard frame to crossbars
        for ri, rx in enumerate((-1.46, -0.98, -0.49, 0.0, 0.49, 0.98, 1.46)):
            for rz in (cz - 0.64, cz + 0.64):
                self.part_count += 1
                add_captive_slotted_screw(
                    f"FrameScrew_{ri}_{rz:.2f}", diameter=0.015,
                    loc=(rx, fy - 0.016, rz), rot=(math.radians(90.0), 0.0, 0.0), mat=m_iron, parent=self.root,
                )

        # Drifted snow ridge along top edge of signboard
        bm_s = bmesh.new()
        nx = 22
        ny = 5
        top_g, bot_g = [], []
        for iy in range(ny + 1):
            v = iy / float(ny)
            yl = fy - 0.010 + (v - 0.5) * 0.072
            rt, rb = [], []
            for ix in range(nx + 1):
                u = ix / float(nx)
                xl = (u - 0.5) * (bw - 0.04)
                taper = math.sin(u * math.pi) ** 0.45
                th = (0.052 + 0.018 * math.sin(u * 11.0)) * taper * (0.4 + 0.6 * math.sin(v * math.pi))
                zb = cz + bh * 0.5 + 0.004
                rb.append(bm_s.verts.new(Vector((xl, yl, zb))))
                rt.append(bm_s.verts.new(Vector((xl, yl, zb + th))))
            top_g.append(rt)
            bot_g.append(rb)
        for iy in range(ny):
            for ix in range(nx):
                bm_s.faces.new((top_g[iy][ix], top_g[iy + 1][ix], top_g[iy + 1][ix + 1], top_g[iy][ix + 1]))
                bm_s.faces.new((bot_g[iy][ix], bot_g[iy][ix + 1], bot_g[iy + 1][ix + 1], bot_g[iy + 1][ix]))
        for ix in range(nx):
            bm_s.faces.new((top_g[0][ix], top_g[0][ix + 1], bot_g[0][ix + 1], bot_g[0][ix]))
            bm_s.faces.new((top_g[ny][ix], bot_g[ny][ix], bot_g[ny][ix + 1], top_g[ny][ix + 1]))
        for iy in range(ny):
            bm_s.faces.new((top_g[iy][0], bot_g[iy][0], bot_g[iy + 1][0], top_g[iy + 1][0]))
            bm_s.faces.new((top_g[iy][nx], top_g[iy + 1][nx], bot_g[iy + 1][nx], bot_g[iy][nx]))
        self._finalize("HwySignSnowRidge", bm_s, m_snow, bevel_width=0.0, uv_scale=2.5)

        # Dual Hooded Gooseneck Overhead Sign Lamps (even illumination, zero single-center hotspot!)
        lamp_z = cz + bh * 0.5 + 0.02
        shade_rot = (math.radians(-24.0), 0.0, 0.0)
        for li, lx in enumerate((-0.82, 0.82)):
            self.part_count += 2
            add_cable_gland(f"SignLampGland_{li}", cable_radius=0.012, loc=(lx, fy + 0.03, lamp_z - 0.14), rot=(0.0, 0.0, 0.0), mat=m_iron, parent=self.root)
            self.add_tube(f"LampArmVert_{li}", (lx, fy + 0.03, lamp_z - 0.12), (lx, fy + 0.03, lamp_z + 0.34), 0.014, m_steel, segs=16)
            self.add_tube(f"LampArmHoriz_{li}", (lx, fy + 0.03, lamp_z + 0.34), (lx, fy - 0.50, lamp_z + 0.34), 0.014, m_steel, segs=16)
            self.part_count += 1
            add_lathe_profile(
                f"SignLampShade_{li}",
                profile_rz=[
                    (0.0, 0.12), (0.035, 0.115), (0.065, 0.08), (0.125, 0.0),
                    (0.132, -0.012), (0.118, -0.012), (0.058, 0.075), (0.0, 0.108),
                ],
                segs=36, loc=(lx, fy - 0.50, lamp_z + 0.28), rot=shade_rot, mat=m_steel, parent=self.root, close_profile=True,
            )
            self.part_count += 1
            add_lathe_profile(
                f"SignLampBulb_{li}",
                profile_rz=[(0.0, -0.045), (0.032, -0.025), (0.034, 0.020), (0.018, 0.055), (0.0, 0.062)],
                segs=24, loc=(lx, fy - 0.50, lamp_z + 0.29), rot=shade_rot, mat=m_bulb, parent=self.root,
            )
        return self.part_count


def _prep_and_export(forge: SignForge, glb_path: Path, prefix: str) -> dict:
    mesh_objs = [o for o in bpy.context.scene.objects if o.type == "MESH" and len(o.data.polygons) > 0]
    bpy.ops.object.select_all(action="DESELECT")
    for ob in mesh_objs:
        tri = ob.modifiers.new("TriangulateNgons", "TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.context.view_layer.objects.active = ob
        for mod in list(ob.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

    wear = bake_assembly_wear_colors(mesh_objs, attr_name="Col", edge_angle_deg=26.0, ao_samples=24, ao_distance=0.10)

    # Unparent ALL mesh objects to root space BEFORE joining so parent deletions never shift child bolts!
    bpy.context.view_layer.update()
    inv_root = forge.root.matrix_world.inverted()
    world_mats = {o: inv_root @ o.matrix_world.copy() for o in mesh_objs}
    for o, rel in world_mats.items():
        o.parent = None
        o.matrix_world = rel
    bpy.context.view_layer.update()

    by_mat: Dict[str, List[bpy.types.Object]] = {}
    for ob in mesh_objs:
        mat_name = ob.data.materials[0].name if ob.data.materials and ob.data.materials[0] else "default"
        by_mat.setdefault(mat_name, []).append(ob)

    for mat_name, objs in by_mat.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = f"{prefix}_{mat_name}"
        joined.parent = forge.root
        if joined.data.color_attributes.get("Col"):
            attr = joined.data.color_attributes["Col"]
            joined.data.color_attributes.active_color = attr
            joined.data.color_attributes.render_color_index = list(joined.data.color_attributes).index(attr)

    bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_tangents=True,
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
    )
    contract = verify_glb_contract(str(glb_path), require_color0=True, strict=True)
    return {"raw_parts": forge.part_count, "wear": wear, "contract": contract}


def main() -> None:
    # 1. Speed limit sign
    bpy.ops.wm.read_factory_settings(use_empty=True)
    f_speed = SignForge("SovietSpeedLimitSignRoot")
    f_speed.build_speed_sign()
    res_speed = _prep_and_export(f_speed, OUT_SPEED_GLB, "SpeedSign")
    print("SPEED_SIGN_OK:", json.dumps(res_speed))

    # 2. Highway direction sign
    bpy.ops.wm.read_factory_settings(use_empty=True)
    f_hwy = SignForge("SovietHighwayDirectionSignRoot")
    f_hwy.build_highway_direction_sign()
    res_hwy = _prep_and_export(f_hwy, OUT_HIGHWAY_GLB, "HighwaySign")
    print("HIGHWAY_SIGN_OK:", json.dumps(res_hwy))

    # 3. Render combined 1600x1200 bright-clay QC contact sheet showing both signs side-by-side
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(OUT_SPEED_GLB))
    for ob in bpy.context.scene.objects:
        if ob.parent is None:
            ob.location.x -= 1.45
    bpy.ops.import_scene.gltf(filepath=str(OUT_HIGHWAY_GLB))
    for ob in bpy.context.scene.objects:
        if ob.parent is None and abs(ob.location.x) < 0.01:
            ob.location.x += 0.75
    bpy.context.view_layer.update()
    all_meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and len(o.data.polygons) > 0]
    clay = render_headless_clay_qc(all_meshes, str(CLAY_QC_PNG), res=(1600, 1200), samples=32, bevel_radius=0.0025)
    print("ROAD_SIGNS_CLAY_QC:", json.dumps(clay))


if __name__ == "__main__":
    main()
