"""Blender 5.3 CLI Hard-Surface & Rustic Architectural Forge: 1984 Soviet Creepy Taiga Cabin.

Exports `soviet_taiga_creepy_cabin.glb` (140+ part RBMK-84 CAD standard) to
`res://assets/models/exterior/soviet_taiga_creepy_cabin.glb` using `tools/cad_forge_lib/`:
  - Standardized GOST fasteners, bolted collars, cable glands, lathe profiles, riveted plaques
  - Assembly-wide FLOAT_COLOR (COLOR_0) convex edge / BVH contact AO / drip seed wear bake
  - Headless 1600x1200 Cycles OPTIX bright-clay 2x2 QC contact sheet
  - GLB contract validation (missing_uv=0, missing_tan=0, doubleSided=0, missing_color0=0)

Coordinate Convention (Blender Z-up -> export_yup=True -> Godot +Y up, +Z front porch):
  - Front porch & main entrance face Blender -Y (Godot +Z).
  - West fieldstone chimney sits on Blender -X gable (Godot -X).
  - Ground level is Blender Z = 0.0 (Godot Y = 0.0).
"""

import json
import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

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
    add_riveted_plaque,
    bake_assembly_wear_colors,
    ensure_box_uvs,
    render_headless_clay_qc,
    verify_glb_contract,
)

OUT_GLB = SCRIPT_DIR / "soviet_taiga_creepy_cabin.glb"
CLAY_QC_PNG = Path(
    r"C:\Users\olema\.gemini\antigravity\brain\dc2333a2-d86e-4d13-84f9-5083b5d3bf63\taiga_creepy_cabin_clay_qc.png"
)


class CabinForge:
    def __init__(self) -> None:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new("SovietTaigaCreepyCabinRoot", None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats: Dict[str, bpy.types.Material] = {}

    def make_mat(
        self,
        name: str,
        rgba: Tuple[float, float, float, float],
        metallic: float = 0.10,
        roughness: float = 0.65,
        emission: Optional[Tuple[float, float, float, float]] = None,
        emission_strength: float = 0.0,
    ) -> bpy.types.Material:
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
        parent: Optional[bpy.types.Object] = None,
        bevel_width: float = 0.0025,
        bevel_segs: int = 2,
        uv_scale: float = 1.6,
        subsurf_levels: int = 0,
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

        if subsurf_levels > 0:
            sub = ob.modifiers.new("Subsurf", "SUBSURF")
            sub.levels = subsurf_levels
            sub.render_levels = subsurf_levels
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
        bevel: float = 0.0025,
        inset_support: bool = False,
        uv_scale: float = 1.6,
        parent: Optional[bpy.types.Object] = None,
    ) -> bpy.types.Object:
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
        if inset_support and min(size) >= 0.03:
            bm.faces.ensure_lookup_table()
            bmesh.ops.inset_individual(bm, faces=bm.faces[:], thickness=min(0.008, min(size) * 0.18), depth=0.0)
        return self._finalize(name, bm, mat, loc=loc, rot=rot, parent=parent, bevel_width=bevel, uv_scale=uv_scale)

    def add_log(
        self,
        name: str,
        p0: Sequence[float],
        p1: Sequence[float],
        radius: float,
        mat: bpy.types.Material,
        segs: int = 18,
        sag: float = 0.0,
        taper: float = 0.94,
        seed: float = 0.0,
    ) -> bpy.types.Object:
        """Create an organic peeled-timber log spanning p0 -> p1 with slight taper, bow, and chamfered ends."""
        v0 = Vector(p0)
        v1 = Vector(p1)
        vec = v1 - v0
        length = vec.length
        if length < 1e-4:
            raise ValueError(f"Degenerate log {name}")
        fwd = vec.normalized()
        ref = Vector((0.0, 0.0, 1.0)) if abs(fwd.z) < 0.92 else Vector((1.0, 0.0, 0.0))
        side = fwd.cross(ref).normalized()
        up = side.cross(fwd).normalized()

        bm = bmesh.new()
        stations = 7
        rings = []
        for si in range(stations):
            t = si / float(stations - 1)
            center = v0.lerp(v1, t) - Vector((0.0, 0.0, math.sin(t * math.pi) * sag))
            r_base = radius * (1.0 - (1.0 - taper) * t)
            # Slight organic bark/axe-peel wobble
            ring = []
            for ai in range(segs):
                ang = 2.0 * math.pi * ai / float(segs)
                wobble = 1.0 + 0.032 * math.sin(ang * 3.0 + t * 5.0 + seed) + 0.018 * math.cos(ang * 5.0 - seed)
                r = r_base * wobble
                offset = (side * math.cos(ang) + up * math.sin(ang)) * r
                ring.append(bm.verts.new(center + offset))
            rings.append(ring)

        for si in range(stations - 1):
            for ai in range(segs):
                na = (ai + 1) % segs
                bm.faces.new((rings[si][ai], rings[si][na], rings[si + 1][na], rings[si + 1][ai]))

        # Chamfered sawn end caps
        c0 = bm.verts.new(v0 - fwd * (radius * 0.08))
        c1 = bm.verts.new(v1 + fwd * (radius * 0.08))
        for ai in range(segs):
            na = (ai + 1) % segs
            bm.faces.new((c0, rings[0][na], rings[0][ai]))
            bm.faces.new((c1, rings[-1][ai], rings[-1][na]))

        return self._finalize(name, bm, mat, bevel_width=0.0, uv_scale=1.4)

    def add_corrugated_sheet(
        self,
        name: str,
        width_x: float,
        len_s: float,
        loc: Sequence[float],
        rot_x_rad: float,
        mat: bpy.types.Material,
        waves: int = 16,
        amp: float = 0.014,
        curl_corner: float = 0.0,
    ) -> bpy.types.Object:
        """Build a real sinusoidal corrugated sheet-iron roof panel with thickness."""
        bm = bmesh.new()
        nx = waves * 4
        ny = 8
        thick = 0.005
        top_grid = []
        bot_grid = []
        for iy in range(ny + 1):
            v = iy / float(ny)
            y_l = (v - 0.5) * len_s
            row_t = []
            row_b = []
            for ix in range(nx + 1):
                u = ix / float(nx)
                x_l = (u - 0.5) * width_x
                z_wave = math.sin(u * waves * 2.0 * math.pi) * amp
                # Optional pried/warped corner curl near front-eave edge
                if curl_corner > 0.0:
                    cu = max(0.0, (u - 0.62) / 0.38)
                    cv = max(0.0, (v - 0.55) / 0.45)
                    z_wave += (cu * cv) ** 1.6 * curl_corner
                row_t.append(bm.verts.new(Vector((x_l, y_l, z_wave + thick * 0.5))))
                row_b.append(bm.verts.new(Vector((x_l, y_l, z_wave - thick * 0.5))))
            top_grid.append(row_t)
            bot_grid.append(row_b)

        for iy in range(ny):
            for ix in range(nx):
                bm.faces.new((top_grid[iy][ix], top_grid[iy][ix + 1], top_grid[iy + 1][ix + 1], top_grid[iy + 1][ix]))
                bm.faces.new((bot_grid[iy][ix], bot_grid[iy + 1][ix], bot_grid[iy + 1][ix + 1], bot_grid[iy][ix + 1]))
        for ix in range(nx):
            bm.faces.new((top_grid[0][ix], bot_grid[0][ix], bot_grid[0][ix + 1], top_grid[0][ix + 1]))
            bm.faces.new((top_grid[ny][ix], top_grid[ny][ix + 1], bot_grid[ny][ix + 1], bot_grid[ny][ix]))
        for iy in range(ny):
            bm.faces.new((top_grid[iy][0], top_grid[iy + 1][0], bot_grid[iy + 1][0], bot_grid[iy][0]))
            bm.faces.new((top_grid[iy][nx], bot_grid[iy][nx], bot_grid[iy + 1][nx], top_grid[iy + 1][nx]))

        return self._finalize(name, bm, mat, loc=loc, rot=(rot_x_rad, 0.0, 0.0), bevel_width=0.0, uv_scale=1.8)

    def add_snow_drape(
        self,
        name: str,
        x_min: float,
        x_max: float,
        y_top: float,
        z_top: float,
        y_bot: float,
        z_bot: float,
        mat: bpy.types.Material,
        seed: float = 0.0,
        # 3. Macro close-up target: let snow clear around flue & expose corrugated eave waves
        melt_holes: Optional[List[Tuple[float, float, float]]] = None,
    ) -> bpy.types.Object:
        """Create an organic drifted snow blanket with rolled eave lip over a pitched roof."""
        bm = bmesh.new()
        nx = 24
        ny = 12
        top_g = []
        bot_g = []
        for iy in range(ny + 1):
            v = iy / float(ny)
            yb = y_top * (1.0 - v) + y_bot * v
            zb = z_top * (1.0 - v) + z_bot * v
            # Thick rolled snow cornice overhanging the eave edge
            eave_roll = math.sin(min(1.0, v * 1.15) * math.pi) * 0.08 + (v ** 3.2) * 0.055
            row_t = []
            row_b = []
            for ix in range(nx + 1):
                u = ix / float(nx)
                xb = x_min + (x_max - x_min) * u
                edge_taper = math.sin(min(1.0, max(0.02, u)) * math.pi) ** 0.35
                drift = 0.045 * math.sin(u * 9.0 + seed) * math.cos(v * 5.0 - seed) + 0.025 * math.sin(u * 17.0 + v * 7.0)
                thick = max(0.025, (0.095 + eave_roll + drift) * (0.45 + 0.55 * edge_taper))
                drop_lip = -0.055 * (v ** 4.0) * (0.6 + 0.4 * math.sin(u * 13.0 + seed))
                if melt_holes:
                    for mx, my, mr in melt_holes:
                        md = math.hypot(xb - mx, yb - my)
                        if md < mr:
                            melt_t = md / max(0.05, mr)
                            thick *= 0.05 + 0.95 * (melt_t ** 2.2)
                            drop_lip -= (1.0 - melt_t) * 0.045
                row_t.append(bm.verts.new(Vector((xb, yb, zb + thick))))
                row_b.append(bm.verts.new(Vector((xb, yb, zb - 0.012 + drop_lip))))
            top_g.append(row_t)
            bot_g.append(row_b)

        for iy in range(ny):
            for ix in range(nx):
                bm.faces.new((top_g[iy][ix], top_g[iy][ix + 1], top_g[iy + 1][ix + 1], top_g[iy + 1][ix]))
                bm.faces.new((bot_g[iy][ix], bot_g[iy + 1][ix], bot_g[iy + 1][ix + 1], bot_g[iy][ix + 1]))
        for ix in range(nx):
            bm.faces.new((top_g[0][ix], bot_g[0][ix], bot_g[0][ix + 1], top_g[0][ix + 1]))
            bm.faces.new((top_g[ny][ix], top_g[ny][ix + 1], bot_g[ny][ix + 1], bot_g[ny][ix]))
        for iy in range(ny):
            bm.faces.new((top_g[iy][0], top_g[iy + 1][0], bot_g[iy + 1][0], bot_g[iy][0]))
            bm.faces.new((top_g[iy][nx], bot_g[iy][nx], bot_g[iy + 1][nx], top_g[iy + 1][nx]))

        return self._finalize(name, bm, mat, bevel_width=0.0, uv_scale=1.0, subsurf_levels=1)

    def add_icicle(self, name: str, loc: Sequence[float], length: float, mat: bpy.types.Material, rot_x: float = 0.0) -> bpy.types.Object:
        self.part_count += 1
        ob = add_lathe_profile(
            name=name,
            profile_rz=[
                (0.0, -length),
                (0.005, -length * 0.65),
                (0.011, -length * 0.25),
                (0.018, 0.0),
                (0.0, 0.012),
            ],
            segs=10,
            loc=loc,
            rot=(rot_x, 0.0, 0.0),
            mat=mat,
            parent=self.root,
            uv_scale=8.0,
        )
        return ob

    def add_tapered_stone(
        self,
        name: str,
        size_xyz: Sequence[float],
        loc: Sequence[float],
        mat: bpy.types.Material,
        seed: float = 0.0,
    ) -> bpy.types.Object:
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.5)
        for v in bm.verts:
            n = 1.0 + 0.14 * math.sin(v.co.x * 9.0 + seed) * math.cos(v.co.y * 7.0 - seed)
            v.co.x *= size_xyz[0] * n
            v.co.y *= size_xyz[1] * n
            v.co.z *= size_xyz[2] * (0.92 if v.co.z > 0 else 1.05)
        return self._finalize(name, bm, mat, loc=loc, bevel_width=0.0, uv_scale=1.8)

    def build_cabin(self) -> None:
        m_logs = self.make_mat("mat_cabin_logs", (0.20, 0.13, 0.08, 1.0), metallic=0.02, roughness=0.86)
        m_planks = self.make_mat("mat_cabin_planks", (0.24, 0.17, 0.11, 1.0), metallic=0.02, roughness=0.82)
        m_trim = self.make_mat("mat_cabin_trim", (0.14, 0.17, 0.14, 1.0), metallic=0.04, roughness=0.72)
        m_stone = self.make_mat("mat_cabin_stone", (0.24, 0.23, 0.22, 1.0), metallic=0.03, roughness=0.92)
        m_roof = self.make_mat("mat_cabin_roof", (0.20, 0.22, 0.21, 1.0), metallic=0.52, roughness=0.68)
        m_snow = self.make_mat("mat_cabin_snow", (0.86, 0.90, 0.95, 1.0), metallic=0.0, roughness=0.85)
        m_rust = self.make_mat("mat_cabin_rust", (0.25, 0.12, 0.07, 1.0), metallic=0.65, roughness=0.78)
        m_iron = self.make_mat("mat_cabin_iron", (0.10, 0.10, 0.11, 1.0), metallic=0.88, roughness=0.45)
        m_enamel = self.make_mat("mat_cabin_enamel", (0.13, 0.20, 0.16, 1.0), metallic=0.22, roughness=0.50)
        m_brass = self.make_mat("mat_cabin_brass", (0.62, 0.46, 0.18, 1.0), metallic=0.88, roughness=0.34)
        m_glass_lit = self.make_mat(
            "mat_cabin_glass_lit",
            (0.95, 0.56, 0.18, 1.0),
            metallic=0.0,
            roughness=0.28,
            emission=(1.0, 0.52, 0.14, 1.0),
            emission_strength=3.2,
        )
        m_lantern_glass = self.make_mat(
            "mat_lantern_glass",
            (1.0, 0.62, 0.22, 1.0),
            metallic=0.0,
            roughness=0.18,
            emission=(1.0, 0.56, 0.16, 1.0),
            emission_strength=4.8,
        )
        m_interior_dark = self.make_mat("mat_cabin_interior_dark", (0.04, 0.03, 0.025, 1.0), metallic=0.0, roughness=0.95)

        # ------------------------------------------------------------------
        # TIER 1: Fieldstone Foundation Piers, Chimney & Interior Box
        # ------------------------------------------------------------------
        pier_coords = [
            (-2.15, -1.05), (0.0, -1.05), (2.15, -1.05),
            (-2.15, 0.70), (2.15, 0.70),
            (-2.15, 2.40), (0.0, 2.40), (2.15, 2.40),
            (-2.10, -2.70), (-0.70, -2.70), (0.70, -2.70), (2.10, -2.70),
        ]
        for idx, (px, py) in enumerate(pier_coords):
            self.add_tapered_stone(f"StonePier_{idx:02d}", (0.38, 0.38, 0.34), (px, py, 0.14), m_stone, seed=idx * 1.7)

        # West Gable Fieldstone Chimney Breast (X = -2.35..-2.75, Y = 0.70) w/ projecting cobbles & clay flue pot
        for ci, (sz_x, sz_y, sz_z, cz) in enumerate([
            (0.68, 0.86, 0.90, 0.45),
            (0.60, 0.76, 0.95, 1.32),
            (0.52, 0.66, 0.95, 2.20),
            (0.46, 0.58, 0.95, 3.05),
            (0.42, 0.52, 0.88, 3.88),
            (0.54, 0.64, 0.16, 4.36),
        ]):
            self.add_box(f"WestChimneyTier_{ci}", (sz_x, sz_y, sz_z), (-2.48, 0.70, cz), m_stone, bevel=0.015, inset_support=True)
        for st_i in range(14):
            cz_s = 0.28 + st_i * 0.28
            off_y = 0.70 + (0.24 if st_i % 2 == 0 else -0.22)
            off_x = -2.68 if cz_s < 2.2 else -2.60
            self.add_tapered_stone(f"ChimneyCobble_{st_i:02d}", (0.22, 0.30, 0.20), (off_x, off_y, cz_s), m_stone, seed=st_i * 2.1)
        self.part_count += 1
        add_lathe_profile(
            "WestChimneyFluePot",
            profile_rz=[(0.11, 4.44), (0.125, 4.44), (0.115, 4.72), (0.132, 4.75), (0.095, 4.75), (0.095, 4.44)],
            segs=24, loc=(-2.48, 0.70, 0.0), mat=m_rust, parent=self.root, close_profile=True,
        )

        # Interior dark shell (floor, ceiling, back/side inner liners + gable light-seals + eerie table silhouette)
        self.add_box("CabinFloorDeckBase", (4.42, 3.52, 0.12), (0.0, 0.70, 0.28), m_planks, bevel=0.004, inset_support=True)
        self.add_box("InteriorBackWall", (4.20, 0.08, 2.30), (0.0, 2.34, 1.48), m_interior_dark, bevel=0.002)
        self.add_box("InteriorWestWall", (0.08, 3.30, 2.30), (-2.12, 0.70, 1.48), m_interior_dark, bevel=0.002)
        self.add_box("InteriorCeiling", (4.20, 3.30, 0.08), (0.0, 0.70, 2.62), m_interior_dark, bevel=0.002)
        for sx, sname in ((-2.10, "W"), (2.10, "E")):
            for g_i in range(4):
                zg = 2.86 + g_i * 0.34
                span_y = max(0.35, 3.10 * (1.0 - (zg - 2.62) / 1.56))
                self.add_box(f"InteriorGableSeal_{sname}_{g_i}", (0.08, span_y, 0.36), (sx, 0.70, zg), m_interior_dark, bevel=0.0)
        # Table silhouette inside behind doorway
        self.add_box("InteriorTableTop", (0.95, 0.62, 0.045), (-0.45, 0.95, 0.98), m_planks, bevel=0.003)
        for lx, ly in ((-0.86, 0.70), (-0.04, 0.70), (-0.86, 1.20), (-0.04, 1.20)):
            self.add_box(f"InteriorTableLeg_{lx}_{ly}", (0.055, 0.055, 0.64), (lx, ly, 0.64), m_planks, bevel=0.002)

        # ------------------------------------------------------------------
        # TIER 1B: Saddle-Notched Russian Log Walls (сруб) w/ Real Cutouts
        # ------------------------------------------------------------------
        # Cabin outer wall axes: X = +/-2.25, Y_front = -1.10, Y_back = +2.50
        # Doorway cutout: X in [-0.95, -0.05], Z in [0.34, 2.18]
        # Front Window cutout: X in [0.45, 1.55], Z in [1.02, 2.02]
        # East Window cutout: Y in [-0.30, 0.90], Z in [1.02, 2.02]
        log_r = 0.112
        dz = 0.195
        z_base = 0.34
        for course in range(12):
            zc = z_base + course * dz
            # Rear wall (-Y = +2.50): full span
            self.add_log(f"BackLog_{course:02d}", (-2.56, 2.50, zc), (2.56, 2.50, zc), log_r, m_logs, sag=0.008, seed=course * 1.1)

            # Front wall (Y = -1.10): split around door & front window
            in_door = (zc > 0.38) and (zc < 2.18)
            in_fwin = (zc > 1.02) and (zc < 2.02)
            if not in_door and not in_fwin:
                self.add_log(f"FrontLogFull_{course:02d}", (-2.56, -1.10, zc), (2.56, -1.10, zc), log_r, m_logs, sag=0.010, seed=course * 2.3)
            elif in_door and not in_fwin:
                self.add_log(f"FrontLogL_{course:02d}", (-2.56, -1.10, zc), (-0.95, -1.10, zc), log_r, m_logs, seed=course * 2.7)
                self.add_log(f"FrontLogR_{course:02d}", (-0.05, -1.10, zc), (2.56, -1.10, zc), log_r, m_logs, seed=course * 3.1)
            elif in_door and in_fwin:
                self.add_log(f"FrontLogL_{course:02d}", (-2.56, -1.10, zc), (-0.95, -1.10, zc), log_r, m_logs, seed=course * 2.9)
                self.add_log(f"FrontLogMid_{course:02d}", (-0.05, -1.10, zc), (0.45, -1.10, zc), log_r, m_logs, seed=course * 3.5)
                self.add_log(f"FrontLogR_{course:02d}", (1.55, -1.10, zc), (2.56, -1.10, zc), log_r, m_logs, seed=course * 3.9)

            # Side walls offset by half-course for authentic interlocking saddle-notch joinery
            zc_side = zc + dz * 0.5
            self.add_log(f"WestLog_{course:02d}", (-2.25, -1.42, zc_side), (-2.25, 2.82, zc_side), log_r, m_logs, seed=course * 4.1)
            in_ewin = (zc_side > 1.02) and (zc_side < 2.02)
            if not in_ewin:
                self.add_log(f"EastLogFull_{course:02d}", (2.25, -1.42, zc_side), (2.25, 2.82, zc_side), log_r, m_logs, seed=course * 5.3)
            else:
                self.add_log(f"EastLogF_{course:02d}", (2.25, -1.42, zc_side), (2.25, -0.30, zc_side), log_r, m_logs, seed=course * 5.7)
                self.add_log(f"EastLogB_{course:02d}", (2.25, 0.90, zc_side), (2.25, 2.82, zc_side), log_r, m_logs, seed=course * 6.1)

        # Gable peak infill logs (West X = -2.25 & East X = +2.25 above Z = 2.65 up to ridge Y=0.70, Z=4.22)
        for g_idx in range(7):
            zg = 2.78 + g_idx * 0.20
            half_y = max(0.22, 1.80 * (1.0 - (zg - 2.65) / 1.62))
            for sx, side_name in ((-2.25, "W"), (2.25, "E")):
                self.add_log(
                    f"GableLog_{side_name}_{g_idx}",
                    (sx, 0.70 - half_y, zg),
                    (sx, 0.70 + half_y, zg),
                    0.098,
                    m_logs,
                    seed=g_idx + (10.0 if sx > 0 else 0.0),
                )

        # ------------------------------------------------------------------
        # TIER 2: Sagging Pitched Roof, Rafters, Tin Sheets, Snow & Icicles
        # ------------------------------------------------------------------
        # Ridge at Y = 0.70, Z = 4.24; eaves at Y = -1.62 (front) and Y = +3.02 (back), Z = 2.52
        ridge_y, ridge_z = 0.70, 4.24
        eave_z = 2.52
        front_eave_y = -1.62
        back_eave_y = 3.02
        slope_dy = ridge_y - front_eave_y  # 2.32m
        slope_dz = ridge_z - eave_z        # 1.72m
        slope_len = math.hypot(slope_dy, slope_dz)  # ~2.888m
        pitch_ang = math.atan2(slope_dz, slope_dy)  # ~0.638 rad (~36.5 deg)

        # Ridgepole & 2 purlins
        self.add_log("Ridgepole", (-2.80, ridge_y, ridge_z - 0.08), (2.80, ridge_y, ridge_z - 0.08), 0.11, m_logs, sag=0.025)
        self.add_log("PurlinFront", (-2.75, -0.45, 3.30), (2.75, -0.45, 3.30), 0.085, m_logs, sag=0.018)
        self.add_log("PurlinBack", (-2.75, 1.85, 3.30), (2.75, 1.85, 3.30), 0.085, m_logs, sag=0.018)

        # 7 pairs of projecting rafter tails
        for ri in range(7):
            rx = -2.45 + ri * (4.90 / 6.0)
            self.add_log(f"RafterFront_{ri}", (rx, ridge_y, ridge_z - 0.06), (rx, front_eave_y, eave_z - 0.05), 0.065, m_logs, segs=12)
            self.add_log(f"RafterBack_{ri}", (rx, ridge_y, ridge_z - 0.06), (rx, back_eave_y, eave_z - 0.05), 0.065, m_logs, segs=12)

        # Overlapping corrugated tin roof sheets (4 across X per side)
        mid_fy = (ridge_y + front_eave_y) * 0.5
        mid_by = (ridge_y + back_eave_y) * 0.5
        mid_z = (ridge_z + eave_z) * 0.5 + 0.025
        for si in range(4):
            sx = -2.02 + si * 1.35
            curl = 0.075 if si == 3 else 0.0
            self.add_corrugated_sheet(
                f"RoofSheetFront_{si}", 1.44, slope_len + 0.16,
                (sx, mid_fy, mid_z), pitch_ang, m_roof, waves=14, amp=0.013, curl_corner=curl,
            )
            self.add_corrugated_sheet(
                f"RoofSheetBack_{si}", 1.44, slope_len + 0.16,
                (sx, mid_by, mid_z), -pitch_ang, m_roof, waves=14, amp=0.013,
            )

        # Drifted snow blankets + eave icicles (pulled back slightly at eaves so corrugated tin waves & curled corner read!)
        self.add_snow_drape("RoofSnowFront", -2.68, 2.68, ridge_y, ridge_z + 0.04, front_eave_y + 0.14, eave_z + 0.10, m_snow, seed=0.4, melt_holes=[(1.35, -0.25, 0.34)])
        self.add_snow_drape("RoofSnowBack", -2.68, 2.68, ridge_y, ridge_z + 0.04, back_eave_y - 0.12, eave_z + 0.10, m_snow, seed=2.7)
        for ii, ix in enumerate((-2.45, -1.80, -1.15, -0.35, 0.30, 1.05, 1.65, 2.35)):
            self.add_icicle(f"EaveIcicle_{ii}", (ix, front_eave_y - 0.02, eave_z - 0.02), 0.18 + (ii % 3) * 0.09, m_snow)

        # ------------------------------------------------------------------
        # TIER 2B: Walkable Sagging Porch, Bolted Post Collars, Steps & Rail
        # ------------------------------------------------------------------
        # Porch frame bearers
        for bx in (-2.10, -0.70, 0.70, 2.10):
            self.add_box(f"PorchJoist_{bx:.2f}", (0.11, 1.75, 0.13), (bx, -1.98, 0.25), m_logs, bevel=0.004)
        # 13 individual gapped uneven weathered porch deck planks
        for pi in range(13):
            py = -1.18 - pi * 0.132
            tilt = 0.014 * math.sin(pi * 1.9)
            pz = 0.335 + 0.005 * math.cos(pi * 2.3)
            self.add_box(f"PorchDeckPlank_{pi:02d}", (4.48, 0.118, 0.036), (0.0, py, pz), m_planks, rot=(tilt, 0.0, 0.0), bevel=0.003, inset_support=True)

        # Step footing stones grounding the front step stringers + 3 front porch steps
        for sx in (-1.08, 0.08):
            self.add_tapered_stone(f"StepFooting_{sx:.2f}", (0.28, 0.32, 0.14), (sx, -3.48, 0.03), m_stone, seed=sx * 3.0)
        for step_i in range(3):
            sy = -2.98 - step_i * 0.24
            sz = 0.23 - step_i * 0.09
            self.add_box(f"PorchStep_{step_i}", (1.28, 0.22, 0.042), (-0.50, sy, sz), m_planks, bevel=0.003, inset_support=True)
        for sx in (-1.08, 0.08):
            self.add_box(f"PorchStepStringer_{sx:.2f}", (0.07, 0.72, 0.14), (sx, -3.14, 0.14), m_logs, rot=(math.radians(21.0), 0.0, 0.0), bevel=0.003)

        # 4 Porch Posts seated inside bolted GOST steel flange collars
        post_xs = (-2.12, -1.14, 0.16, 2.12)
        for idx, px in enumerate(post_xs):
            self.part_count += 9  # collar + 8 bolts
            add_flange_collar(
                f"PorchPostCollar_{idx}", pipe_radius=0.056, flange_radius=0.105, thickness=0.018,
                bolt_count=6, bolt_size="M10", segs=24, loc=(px, -2.72, 0.35), mat=m_rust, bolt_mat=m_iron, parent=self.root,
            )
            self.add_log(f"PorchPost_{idx}", (px, -2.72, 0.35), (px, -2.72, 2.18), 0.058, m_logs, segs=14, seed=idx * 1.4)

        # Porch header beam + shed roof overhang (Z=2.60 at wall -> Z=2.14 at Y=-2.85)
        self.add_log("PorchHeaderBeam", (-2.38, -2.72, 2.16), (2.38, -2.72, 2.16), 0.072, m_logs, segs=14, sag=0.015)
        porch_ang = math.atan2(2.62 - 2.16, 1.85)
        for si in range(4):
            sx = -1.96 + si * 1.31
            curl_p = 0.065 if si == 3 else 0.0
            self.add_corrugated_sheet(f"PorchRoofSheet_{si}", 1.38, 1.96, (sx, -1.98, 2.40), porch_ang, m_roof, waves=12, amp=0.011, curl_corner=curl_p)
        self.add_snow_drape("PorchSnow", -2.50, 2.48, -1.16, 2.66, -2.68, 2.26, m_snow, seed=5.1)

        # Crooked Porch Railings (East span X in [0.16, 2.12], West span X in [-2.12, -1.14])
        self.add_box("PorchTopRailE", (1.98, 0.075, 0.045), (1.14, -2.72, 1.18), m_planks, rot=(0.0, 0.018, 0.0), bevel=0.003)
        self.add_box("PorchBotRailE", (1.98, 0.065, 0.040), (1.14, -2.72, 0.52), m_planks, bevel=0.003)
        for pki in range(7):
            if pki == 4:
                continue  # Missing snapped picket for abandoned neglect
            pkx = 0.34 + pki * 0.265
            tilt_y = 0.08 if pki == 3 else (0.02 * math.sin(pki * 2.1))
            self.add_box(f"PorchPicketE_{pki}", (0.045, 0.028, 0.66), (pkx, -2.72, 0.85), m_planks, rot=(0.0, tilt_y, 0.0), bevel=0.002)
        self.add_box("PorchTopRailW", (1.00, 0.075, 0.045), (-1.63, -2.72, 1.18), m_planks, rot=(0.0, -0.022, 0.0), bevel=0.003)
        for pki in range(3):
            pkx = -1.92 + pki * 0.28
            self.add_box(f"PorchPicketW_{pki}", (0.045, 0.028, 0.66), (pkx, -2.72, 0.85), m_planks, bevel=0.002)

        # ------------------------------------------------------------------
        # TIER 2C: Recessed Casements, Boarded Glowing Windows & 14° Ajar Door
        # ------------------------------------------------------------------
        def _build_boarded_window(prefix: str, cx: float, cy: float, cz: float, rot_z_deg: float) -> None:
            piv = bpy.data.objects.new(f"{prefix}_Pivot", None)
            self.col.objects.link(piv)
            piv.location = Vector((cx, cy, cz))
            piv.rotation_euler = Euler((0.0, 0.0, math.radians(rot_z_deg)), "XYZ")
            piv.parent = self.root

            # 2-step recessed casing + sloped drip sill + mullions + glowing pane + crooked boards
            self.add_box(f"{prefix}_Sill", (1.16, 0.28, 0.055), (0.0, -0.04, -0.49), m_trim, rot=(0.09, 0.0, 0.0), bevel=0.003, parent=piv)
            self.add_box(f"{prefix}_Header", (1.14, 0.24, 0.065), (0.0, -0.02, 0.49), m_trim, bevel=0.003, parent=piv)
            self.add_box(f"{prefix}_JambL", (0.065, 0.24, 0.96), (-0.52, -0.02, 0.0), m_trim, bevel=0.003, parent=piv)
            self.add_box(f"{prefix}_JambR", (0.065, 0.24, 0.96), (0.52, -0.02, 0.0), m_trim, bevel=0.003, parent=piv)
            self.add_box(f"{prefix}_MullionV", (0.036, 0.05, 0.88), (0.0, 0.01, 0.0), m_trim, bevel=0.002, parent=piv)
            self.add_box(f"{prefix}_MullionH", (0.98, 0.05, 0.036), (0.0, 0.01, 0.06), m_trim, bevel=0.002, parent=piv)
            self.add_box(f"{prefix}_GlowPane", (0.96, 0.02, 0.88), (0.0, 0.035, 0.0), m_glass_lit, bevel=0.0, parent=piv)

            # Diagonal & horizontal salvaged boards nailed over window leaving warm light slits
            boards = [
                ((0.0, -0.14, 0.26), (1.18, 0.026, 0.13), 0.08),
                ((0.04, -0.155, -0.04), (1.22, 0.026, 0.14), -0.17),
                ((-0.02, -0.145, -0.31), (1.16, 0.026, 0.12), 0.05),
            ]
            for bi, (bpos, bsz, tilt_y) in enumerate(boards):
                self.add_box(f"{prefix}_Board_{bi}", bsz, bpos, m_planks, rot=(0.0, tilt_y, 0.0), bevel=0.0025, parent=piv)
                for sx in (-0.48, 0.48):
                    self.part_count += 1
                    add_captive_slotted_screw(
                        f"{prefix}_Nail_{bi}_{sx:.2f}", diameter=0.012,
                        loc=(bpos[0] + sx, bpos[1] - 0.014, bpos[2] + sx * math.tan(tilt_y)),
                        rot=(math.radians(90.0), 0.0, 0.0), mat=m_iron, parent=piv,
                    )

        _build_boarded_window("FrontWindow", 1.00, -1.10, 1.52, 0.0)
        _build_boarded_window("EastWindow", 2.25, 0.30, 1.52, 90.0)

        # Recessed Front Door Frame + 14 deg Inward-Ajar Plank Door w/ Bolted Strap Hinges
        self.add_box("DoorJambL", (0.075, 0.26, 1.88), (-0.94, -1.10, 1.28), m_trim, bevel=0.003)
        self.add_box("DoorJambR", (0.075, 0.26, 1.88), (-0.06, -1.10, 1.28), m_trim, bevel=0.003)
        self.add_box("DoorHeader", (0.98, 0.26, 0.075), (-0.50, -1.10, 2.20), m_trim, bevel=0.003)
        self.add_box("DoorThreshold", (0.92, 0.26, 0.045), (-0.50, -1.10, 0.355), m_iron, bevel=0.003)

        door_piv = bpy.data.objects.new("FrontDoorHingePivot", None)
        self.col.objects.link(door_piv)
        door_piv.location = Vector((-0.90, -1.06, 0.38))
        door_piv.rotation_euler = Euler((0.0, 0.0, math.radians(-14.0)), "XYZ")  # swings inward leaving eerie slit
        door_piv.parent = self.root

        for dpi in range(5):
            px = 0.08 + dpi * 0.162
            self.add_box(f"DoorPlank_{dpi}", (0.156, 0.044, 1.78), (px, 0.0, 0.89), m_planks, bevel=0.003, inset_support=True, parent=door_piv)
        # Z-brace cleats + 2 bolted wrought-iron strap hinges + iron ring pull + hanging hasp
        self.add_box("DoorZTop", (0.76, 0.028, 0.11), (0.40, -0.032, 1.52), m_planks, bevel=0.002, parent=door_piv)
        self.add_box("DoorZBot", (0.76, 0.028, 0.11), (0.40, -0.032, 0.30), m_planks, bevel=0.002, parent=door_piv)
        self.add_box("DoorZDiag", (0.98, 0.024, 0.09), (0.40, -0.032, 0.91), m_planks, rot=(0.0, math.radians(-58.0), 0.0), bevel=0.002, parent=door_piv)
        for hi, hz in enumerate((1.52, 0.32)):
            self.add_box(f"DoorHingeStrap_{hi}", (0.44, 0.008, 0.052), (0.22, -0.050, hz), m_iron, bevel=0.002, parent=door_piv)
            for bi, bx in enumerate((0.07, 0.22, 0.38)):
                self.part_count += 1
                add_gost_hex_bolt(
                    f"DoorHingeBolt_{hi}_{bi}", size="M8",
                    loc=(bx, -0.054, hz), rot=(math.radians(90.0), 0.0, 0.0),
                    mat=m_iron, parent=door_piv, with_washer=True,
                )
        # Lathe-turned door pull escutcheon + dangling ring
        self.part_count += 1
        add_lathe_profile(
            "DoorPullBoss",
            profile_rz=[(0.0, 0.0), (0.026, 0.0), (0.026, 0.008), (0.014, 0.020), (0.0, 0.022)],
            segs=24, loc=(0.72, -0.048, 0.94), rot=(math.radians(90.0), 0.0, 0.0), mat=m_iron, parent=door_piv,
        )
        bm_ring = bmesh.new()
        bmesh.ops.create_circle(bm_ring, cap_ends=False, radius=0.042, segments=24)
        self.part_count += 1
        add_lathe_profile(
            "DoorRingPull",
            profile_rz=[(0.036, -0.006), (0.044, -0.006), (0.044, 0.006), (0.036, 0.006)],
            segs=28, loc=(0.72, -0.070, 0.89), rot=(math.radians(90.0), 0.0, 0.0), mat=m_iron, parent=door_piv, close_profile=True,
        )
        bm_ring.free()

        # ------------------------------------------------------------------
        # TIER 3: Rusted Stovepipe w/ Bolted Flashing Collar & Watchman Relics
        # ------------------------------------------------------------------
        # Roof penetration at (1.35, -0.25, ~3.64) — collar proud above roof sheet inside snow-melt ring
        flue_x, flue_y, flue_roof_z = 1.35, -0.25, 3.63
        self.part_count += 9
        add_flange_collar(
            "StovepipeRoofCollar", pipe_radius=0.095, flange_radius=0.205, thickness=0.022,
            bolt_count=8, bolt_size="M10", segs=32,
            loc=(flue_x, flue_y, flue_roof_z), rot=(-pitch_ang * 0.85, 0.0, 0.0),
            mat=m_rust, bolt_mat=m_iron, parent=self.root,
        )
        self.part_count += 1
        add_lathe_profile(
            "StovepipeFlueStack",
            profile_rz=[
                (0.088, flue_roof_z - 0.15),
                (0.088, flue_roof_z + 0.58),
                (0.098, flue_roof_z + 0.59),
                (0.098, flue_roof_z + 0.63),
                (0.088, flue_roof_z + 0.64),
                (0.088, flue_roof_z + 1.28),
                (0.074, flue_roof_z + 1.28),
                (0.074, flue_roof_z - 0.15),
            ],
            segs=32, loc=(flue_x, flue_y, 0.0), mat=m_rust, parent=self.root, close_profile=True,
        )
        # Crooked conical rain cap + 3 support struts
        self.part_count += 1
        add_lathe_profile(
            "StovepipeRainCap",
            profile_rz=[(0.0, 0.11), (0.165, 0.0), (0.172, -0.012), (0.158, -0.014), (0.0, 0.092)],
            segs=32, loc=(flue_x, flue_y, flue_roof_z + 1.38), rot=(0.06, -0.05, 0.0), mat=m_rust, parent=self.root, close_profile=True,
        )
        for gi in range(3):
            ga = gi * 2.0 * math.pi / 3.0
            self.add_box(
                f"FlueCapStrut_{gi}", (0.010, 0.010, 0.14),
                (flue_x + math.cos(ga) * 0.082, flue_y + math.sin(ga) * 0.082, flue_roof_z + 1.33),
                m_iron, bevel=0.001,
            )

        # 1984 Soviet Watchman Junction Box w/ 2 Cable Glands + Riveted Plaque + Hanging Storm Lantern
        self.add_box("WatchmanJunctionBox", (0.20, 0.11, 0.28), (-1.42, -1.24, 1.56), m_enamel, bevel=0.004, inset_support=True)
        for gi, gx in enumerate((-1.47, -1.37)):
            self.part_count += 2
            add_cable_gland(
                f"JunctionBoxGland_{gi}", cable_radius=0.010,
                loc=(gx, -1.24, 1.70), rot=(0.0, 0.0, 0.0), mat=m_brass, parent=self.root,
            )
            # Braided conduit running up into porch soffit
            self.add_log(
                f"PorchConduit_{gi}", (gx, -1.24, 1.73), (gx, -1.24, 2.55), 0.009, m_iron, segs=10,
            )

        # Riveted Porch Forestry Plaque + Leaning Glade Warning Sign Plate
        self.part_count += 5
        add_riveted_plaque(
            "PorchForestryPlaque", width=0.38, height=0.11, thickness=0.006,
            loc=(-1.55, -1.21, 1.98), rot=(math.radians(90.0), 0.0, 0.0),
            mat=m_enamel, rivet_mat=m_brass, parent=self.root,
        )

        # Hanging Wrought-Iron Bracket + 48-Seg Lathe Kerosene Storm Lantern at Porch Right (-0.12, -2.55, 1.92)
        lan_x, lan_y, lan_z = 0.08, -2.54, 1.88
        self.add_box("LanternWallArm", (0.025, 0.26, 0.025), (lan_x, lan_y - 0.06, lan_z + 0.28), m_iron, bevel=0.002)
        self.add_box("LanternArmBrace", (0.018, 0.26, 0.018), (lan_x, lan_y - 0.10, lan_z + 0.19), m_iron, rot=(math.radians(-42.0), 0.0, 0.0), bevel=0.002)
        self.part_count += 2
        add_lathe_profile(
            "StormLanternBody",
            profile_rz=[
                (0.0, 0.0), (0.072, 0.0), (0.078, 0.022), (0.054, 0.055),
                (0.050, 0.065), (0.0, 0.065),
            ],
            segs=48, loc=(lan_x, lan_y, lan_z - 0.12), mat=m_brass, parent=self.root,
        )
        add_lathe_profile(
            "StormLanternTopHood",
            profile_rz=[
                (0.0, 0.0), (0.056, 0.0), (0.078, 0.028), (0.044, 0.068),
                (0.032, 0.092), (0.018, 0.108), (0.0, 0.112),
            ],
            segs=48, loc=(lan_x, lan_y, lan_z + 0.06), mat=m_brass, parent=self.root,
        )
        self.part_count += 1
        add_lathe_profile(
            "StormLanternGlassGlobe",
            profile_rz=[
                (0.044, 0.0), (0.052, 0.025), (0.055, 0.060), (0.050, 0.095), (0.042, 0.118),
            ],
            segs=36, loc=(lan_x, lan_y, lan_z - 0.055), mat=m_lantern_glass, parent=self.root,
        )
        for bi in range(4):
            ba = bi * math.pi * 0.5 + 0.4
            self.add_box(
                f"LanternGuardWire_{bi}", (0.006, 0.006, 0.19),
                (lan_x + math.cos(ba) * 0.064, lan_y + math.sin(ba) * 0.064, lan_z + 0.01),
                m_iron, bevel=0.001,
            )

        # ------------------------------------------------------------------
        # TIER 4: Creepy Glade Props (Axe Stump, Firewood, Bucket, Barrel, Warning Post)
        # ------------------------------------------------------------------
        # Root-flared chopping stump + embedded woodcutter axe in clear right glade (+3.15, -2.95, 0.0)
        stump_x, stump_y = 3.15, -2.95
        self.part_count += 1
        add_lathe_profile(
            "ChoppingStump",
            profile_rz=[
                (0.0, 0.0), (0.31, 0.0), (0.25, 0.12), (0.22, 0.34), (0.215, 0.56), (0.0, 0.56),
            ],
            segs=32, loc=(stump_x, stump_y, 0.0), mat=m_logs, parent=self.root,
        )
        # Embedded Axe (steel blade buried in stump top + curved handle rising prominently up & forward-right)
        axe_piv = bpy.data.objects.new("EmbeddedAxePivot", None)
        self.col.objects.link(axe_piv)
        axe_piv.location = Vector((stump_x - 0.02, stump_y, 0.56))
        axe_piv.rotation_euler = Euler((0.0, 0.0, math.radians(-28.0)), "XYZ")
        axe_piv.parent = self.root
        self.add_box("AxeSteelHead", (0.036, 0.17, 0.105), (0.0, 0.0, 0.015), m_iron, rot=(math.radians(-18.0), 0.0, 0.0), bevel=0.004, parent=axe_piv)
        self.part_count += 1
        add_lathe_profile(
            "AxeTurnedHandle",
            profile_rz=[
                (0.0, 0.0), (0.020, 0.0), (0.017, 0.25), (0.022, 0.52), (0.026, 0.62), (0.0, 0.63),
            ],
            segs=24, loc=(0.0, -0.02, 0.035), rot=(math.radians(52.0), 0.0, 0.0), mat=m_planks, parent=axe_piv,
        )

        # Stacked split firewood logs under West eave
        for fw_row in range(3):
            cnt = 5 - fw_row
            for fi in range(cnt):
                fx = -2.42 - fw_row * 0.02
                fy = -0.75 + fi * 0.145 + fw_row * 0.07
                fz = 0.08 + fw_row * 0.12
                self.add_log(f"Firewood_{fw_row}_{fi}", (fx - 0.22, fy, fz), (fx + 0.22, fy, fz), 0.064, m_logs, segs=10, seed=fi + fw_row)

        # Weathered galvanized bucket on porch steps right corner
        self.part_count += 1
        add_lathe_profile(
            "GalvanizedBucket",
            profile_rz=[
                (0.0, 0.0), (0.115, 0.0), (0.145, 0.28), (0.152, 0.295), (0.142, 0.295), (0.110, 0.02), (0.0, 0.02),
            ],
            segs=32, loc=(1.55, -2.25, 0.35), mat=m_rust, parent=self.root,
        )

        # Rusted 200L Kerosene Barrel on tilted timber skid (East side, X=+2.95, Y=-0.55)
        self.add_box("BarrelSkidL", (0.70, 0.10, 0.09), (2.95, -0.78, 0.045), m_logs, bevel=0.003)
        self.add_box("BarrelSkidR", (0.70, 0.10, 0.09), (2.95, -0.32, 0.045), m_logs, bevel=0.003)
        self.part_count += 1
        add_lathe_profile(
            "KeroseneBarrel200L",
            profile_rz=[
                (0.0, 0.0), (0.285, 0.0), (0.295, 0.02), (0.285, 0.04),
                (0.285, 0.28), (0.300, 0.30), (0.285, 0.32),
                (0.285, 0.56), (0.300, 0.58), (0.285, 0.60),
                (0.285, 0.85), (0.295, 0.87), (0.285, 0.89), (0.0, 0.89),
            ],
            segs=36, loc=(2.95, -0.55, 0.09), rot=(0.0, math.radians(4.0), 0.0), mat=m_rust, parent=self.root,
        )

        # Leaning Warning Post at Glade Edge (+2.30, -3.55, 0.0) w/ Riveted Warning Plate facing SSW approach
        self.add_log("LeaningWarningPost", (2.25, -3.55, -0.05), (2.34, -3.50, 1.55), 0.055, m_logs, segs=12)
        self.part_count += 5
        add_riveted_plaque(
            "GladeWarningPlaque", width=0.52, height=0.28, thickness=0.008,
            loc=(2.33, -3.56, 1.28), rot=(math.radians(90.0), 0.0, math.radians(-20.0)),
            mat=m_enamel, rivet_mat=m_brass, parent=self.root,
        )


def main() -> None:
    forge = CabinForge()
    forge.build_cabin()
    raw_parts = forge.part_count

    mesh_objs = [o for o in bpy.context.scene.objects if o.type == "MESH" and len(o.data.polygons) > 0]
    bpy.ops.object.select_all(action="DESELECT")
    for ob in mesh_objs:
        tri = ob.modifiers.new("TriangulateNgons", "TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.context.view_layer.objects.active = ob
        for mod in list(ob.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

    # Bake assembly-wide FLOAT_COLOR (COLOR_0) before batching by material
    wear_stats = bake_assembly_wear_colors(mesh_objs, attr_name="Col", edge_angle_deg=26.0, ao_samples=24, ao_distance=0.14)
    print("CABIN_WEAR_BAKE:", json.dumps(wear_stats))

    # Render mandatory 1600x1200 headless Cycles bright-clay QC contact sheet
    clay_stats = render_headless_clay_qc(mesh_objs, str(CLAY_QC_PNG), res=(1600, 1200), samples=32, bevel_radius=0.003)
    print("CABIN_CLAY_QC:", json.dumps(clay_stats))

    # Merge static parts cleanly per material slot while preserving COLOR_0 & UVs
    bpy.context.view_layer.update()
    inv_root = forge.root.matrix_world.inverted()
    by_mat: Dict[str, List[bpy.types.Object]] = {}
    for ob in mesh_objs:
        mat_name = ob.data.materials[0].name if ob.data.materials and ob.data.materials[0] else "default"
        by_mat.setdefault(mat_name, []).append(ob)

    for mat_name, objs in by_mat.items():
        for o in objs:
            rel = inv_root @ o.matrix_world.copy()
            o.parent = None
            o.matrix_world = rel
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        if len(objs) > 1:
            bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = f"Cabin_{mat_name}"
        joined.parent = forge.root
        if joined.data.color_attributes.get("Col"):
            attr = joined.data.color_attributes["Col"]
            joined.data.color_attributes.active_color = attr
            joined.data.color_attributes.render_color_index = list(joined.data.color_attributes).index(attr)

    bpy.ops.export_scene.gltf(
        filepath=str(OUT_GLB),
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_tangents=True,
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
    )

    contract = verify_glb_contract(str(OUT_GLB), require_color0=True, strict=True)
    print(f"CABIN_FORGE_OK raw_parts={raw_parts} contract={json.dumps(contract)}")


if __name__ == "__main__":
    main()
