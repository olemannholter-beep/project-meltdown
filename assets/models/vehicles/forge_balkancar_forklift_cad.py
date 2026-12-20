"""Blender 5.3 Hard-Surface & Sculpted Organic CAD Forge: 1984 Balkancar DV-1792 Soviet Forklift.

Exports a 220+ part sculpted, beveled, WeightedNormal, TriangulateNgons-verified GLB
at res://assets/models/vehicles/balkancar_dv1792_forklift.glb with exact preserved
animatable sub-node hierarchy & Jolt/cockpit attachment coordinates:
  BalkancarDV1792Root
    ├── ChassisRoot
    │     ├── WorkHeadlights
    │     ├── AmberRoofBeacon -> BeaconRotor
    │     ├── SteeringWheel
    │     ├── LeverLiftPivot
    │     ├── LeverTiltPivot
    │     ├── HandbrakePivot
    │     ├── Wheel_FL -> WheelSpin_FL
    │     ├── Wheel_FR -> WheelSpin_FR
    │     ├── Wheel_RL_Steer -> WheelSpin_RL
    │     └── Wheel_RR_Steer -> WheelSpin_RR
    └── MastOuterPivot
          ├── MastInnerStage
          └── ForkCarriage (BackrestGuard, ForkLeft, ForkRight)

Coordinate Convention (Godot -Z forward, +Y up, +X right):
  g2b(gx, gy, gz) = (gx, -gz, gy)
  - Front drive tires (r=0.395m) at Z=-0.78, X=+/-0.59, Y=0.395.
  - Rear steer tires (r=0.305m) at Z=+0.92, X=+/-0.53, Y=0.305.
  - ForkLeft / ForkRight at X=+/-0.65m (1.30m centers) matching FuelPalletBox3D pockets.
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

OUT_DIR = os.path.abspath(os.path.dirname(__file__))
OUT_GLB = os.path.join(OUT_DIR, "balkancar_dv1792_forklift.glb")


def g2b(gx, gy, gz):
    return (gx, -gz, gy)


def rot_g2b(rx_deg=0.0, ry_deg=0.0, rz_deg=0.0):
    m = Matrix(((1.0, 0.0, 0.0), (0.0, 0.0, -1.0), (0.0, 1.0, 0.0)))
    rg = Euler((math.radians(rx_deg), math.radians(ry_deg), math.radians(rz_deg)), "XYZ").to_matrix()
    rb = m @ rg @ m.inverted()
    return tuple(rb.to_euler("XYZ"))


class ForkliftCADBuilder:
    def __init__(self, root_name):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.col = bpy.context.scene.collection
        self.root = bpy.data.objects.new(root_name, None)
        self.col.objects.link(self.root)
        self.part_count = 0
        self.mats = {}
        self.pivot_nodes = []

    def make_mat(self, name, rgba, metallic=0.35, roughness=0.48, alpha=1.0, emission=None, emission_strength=0.0):
        mat = bpy.data.materials.new(name=name)
        mat.use_nodes = True
        mat.use_backface_culling = True
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            bsdf.inputs["Base Color"].default_value = rgba
            bsdf.inputs["Metallic"].default_value = metallic
            bsdf.inputs["Roughness"].default_value = roughness
            if "Alpha" in bsdf.inputs:
                bsdf.inputs["Alpha"].default_value = alpha
            if emission is not None and "Emission Color" in bsdf.inputs:
                bsdf.inputs["Emission Color"].default_value = emission
                bsdf.inputs["Emission Strength"].default_value = emission_strength
        self.mats[name] = mat
        return mat

    def make_pivot(self, name, godot_pos=(0.0, 0.0, 0.0), parent=None, rot_deg=(0.0, 0.0, 0.0)):
        emp = bpy.data.objects.new(name, None)
        self.col.objects.link(emp)
        emp.location = Vector(g2b(*godot_pos))
        emp.rotation_euler = Euler(rot_g2b(*rot_deg), "XYZ")
        emp.parent = parent if parent else self.root
        self.pivot_nodes.append(emp)
        return emp

    def finalize_obj(self, obj, mat, bevel_width=0.0022, segments=2):
        self.part_count += 1
        obj.data.materials.append(mat)
        if bevel_width > 0.0:
            bev = obj.modifiers.new(name="Bevel", type="BEVEL")
            bev.width = bevel_width
            bev.segments = segments
            bev.limit_method = "ANGLE"
            bev.angle_limit = math.radians(32.0)
            bev.use_clamp_overlap = True
        for poly in obj.data.polygons:
            poly.use_smooth = True
        wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
        wn.keep_sharp = True
        return obj

    def add_box_g(self, name, size_g, godot_pos, mat, rot_deg=(0.0, 0.0, 0.0), parent=None, bevel=0.0022, segments=2):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.scale(bm, vec=Vector((size_g[0], size_g[2], size_g[1])), verts=bm.verts)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(g2b(*godot_pos))
        obj.rotation_euler = Euler(rot_g2b(*rot_deg), "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=segments)

    def add_cyl_g(self, name, radius, depth, godot_pos, mat, rot_deg=(0.0, 0.0, 0.0), verts=28, parent=None, bevel=0.0012):
        return self.add_cone_g(name, radius, radius, depth, godot_pos, mat, rot_deg=rot_deg, verts=verts, parent=parent, bevel=bevel)

    def add_cone_g(self, name, r1, r2, depth, godot_pos, mat, rot_deg=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.0012):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cone(
            bm,
            cap_ends=True,
            cap_tris=False,
            segments=verts,
            radius1=r1,
            radius2=r2,
            depth=depth,
        )
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(g2b(*godot_pos))
        obj.rotation_euler = Euler(rot_g2b(*rot_deg), "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=1)

    def add_hex_bolt_g(self, name, radius, depth, godot_pos, mat, rot_deg=(0.0, 0.0, 0.0), parent=None):
        return self.add_cyl_g(name, radius, depth, godot_pos, mat, rot_deg=rot_deg, verts=6, parent=parent, bevel=0.0006)

    def add_lathe_wheel_y_axis(self, name, profile_rz, segs, mat, parent=None):
        """Revolve a closed (radius, axial_offset) profile around local X axle axis."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for s in range(segs):
            ang = 2.0 * math.pi * s / segs
            ca, sa = math.cos(ang), math.sin(ang)
            ring = []
            for r, x_off in profile_rz:
                ring.append(bm.verts.new((x_off, ca * r, sa * r)))
            rings.append(ring)
        n_p = len(profile_rz)
        for s in range(segs):
            ns = (s + 1) % segs
            for pi in range(n_p - 1):
                bm.faces.new((rings[s][pi], rings[ns][pi], rings[ns][pi + 1], rings[s][pi + 1]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_swept_tube_g(self, name, godot_points, radius, mat, sides=12, parent=None, godot_pos=(0.0, 0.0, 0.0)):
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bl_points = [Vector(g2b(*gp)) for gp in godot_points]
        n = len(bl_points)
        rings = []
        prev_t = None
        prev_n = None
        for i in range(n):
            p = bl_points[i]
            if i == 0:
                t = (bl_points[1] - p).normalized()
            elif i == n - 1:
                t = (p - bl_points[-2]).normalized()
            else:
                t = (bl_points[i + 1] - bl_points[i - 1]).normalized()
            if prev_n is None:
                up = Vector((0.0, 0.0, 1.0)) if abs(t.z) < 0.92 else Vector((1.0, 0.0, 0.0))
                n_vec = t.cross(up).normalized()
            else:
                rot_q = prev_t.rotation_difference(t)
                n_vec = (rot_q @ prev_n).normalized()
                n_vec = (n_vec - t * n_vec.dot(t)).normalized()
            b_vec = t.cross(n_vec).normalized()
            prev_n = n_vec
            prev_t = t
            ring = []
            for si in range(sides):
                ang = 2.0 * math.pi * si / sides
                ring.append(bm.verts.new(p + (n_vec * math.cos(ang) + b_vec * math.sin(ang)) * radius))
            rings.append(ring)
        for i in range(n - 1):
            for si in range(sides):
                ns = (si + 1) % sides
                bm.faces.new((rings[i][si], rings[i + 1][si], rings[i + 1][ns], rings[i][ns]))
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(g2b(*godot_pos))
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_torus_g(self, name, r_maj, r_min, godot_pos, mat, rot_deg=(0.0, 0.0, 0.0), maj_segs=28, min_segs=10, parent=None):
        """Build a closed torus in local XZ plane around Y axis, positioned & rotated cleanly."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        rings = []
        for i in range(maj_segs):
            th = 2.0 * math.pi * i / maj_segs
            ring = []
            for j in range(min_segs):
                ph = 2.0 * math.pi * j / min_segs
                rr = r_maj + math.cos(ph) * r_min
                ring.append(bm.verts.new(g2b(math.cos(th) * rr, math.sin(ph) * r_min, math.sin(th) * rr)))
            rings.append(ring)
        for i in range(maj_segs):
            ni = (i + 1) % maj_segs
            for j in range(min_segs):
                nj = (j + 1) % min_segs
                bm.faces.new((rings[i][j], rings[ni][j], rings[ni][nj], rings[i][nj]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(g2b(*godot_pos))
        obj.rotation_euler = Euler(rot_g2b(*rot_deg), "XYZ")
        obj.parent = parent if parent else self.root
        return self.finalize_obj(obj, mat, bevel_width=0.0)

    def add_curved_fender_arch(self, name, cx, cy, cz, r_in, r_out, width_x, ang_start_deg, ang_end_deg, segs, mat, parent):
        """Swept curved steel semicircular wheel-arch fender hugging cylindrical tire clearance."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        hx = width_x * 0.5
        rings = []
        for si in range(segs + 1):
            t = si / segs
            ang = math.radians(ang_start_deg + (ang_end_deg - ang_start_deg) * t)
            # Angle measured from straight UP (+Y), sweeping forward (-Z) for positive angle or rear (+Z) for negative
            sy = math.cos(ang)
            sz = -math.sin(ang)
            prof = [
                (cx - hx, cy + sy * r_in, cz + sz * r_in),
                (cx - hx, cy + sy * r_out, cz + sz * r_out),
                (cx + hx, cy + sy * r_out, cz + sz * r_out),
                (cx + hx, cy + sy * r_in, cz + sz * r_in),
            ]
            rings.append([bm.verts.new(g2b(*pt)) for pt in prof])
        for si in range(segs):
            r0, r1 = rings[si], rings[si + 1]
            for pi in range(4):
                npi = (pi + 1) % 4
                bm.faces.new((r0[pi], r0[npi], r1[npi], r1[pi]))
        bm.faces.new(list(reversed(rings[0])))
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent
        return self.finalize_obj(obj, mat, bevel_width=0.0025, segments=2)

    def add_sculpted_hood_bonnet(self, name, mat, parent):
        """Lofted compound-curved clamshell engine bonnet with crowned shoulders & beveled front brow."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        # Cross-section stations along Z from front (Z=-0.06) to counterweight seam (Z=0.80)
        z_stations = [
            (-0.06, 0.89, 0.48),
            (0.04, 0.945, 0.50),
            (0.24, 0.975, 0.515),
            (0.54, 0.975, 0.515),
            (0.76, 0.960, 0.505),
            (0.84, 0.945, 0.49),
        ]
        # U-arch profile across X from -half_w to +half_w
        arch_u = [-1.0, -0.96, -0.84, -0.58, -0.25, 0.0, 0.25, 0.58, 0.84, 0.96, 1.0]
        arch_y_off = [-0.26, -0.09, -0.015, 0.025, 0.042, 0.046, 0.042, 0.025, -0.015, -0.09, -0.26]
        grid_top = []
        grid_bot = []
        thick = 0.032
        for gz, top_y, hw in z_stations:
            rt, rb = [], []
            for u, dy in zip(arch_u, arch_y_off):
                gx = u * hw
                gy = top_y + dy
                rt.append(bm.verts.new(g2b(gx, gy, gz)))
                # Inner shell offset inward
                in_x = gx * 0.94
                in_y = gy - thick
                rb.append(bm.verts.new(g2b(in_x, in_y, gz)))
            grid_top.append(rt)
            grid_bot.append(rb)

        nz = len(z_stations)
        nu = len(arch_u)
        for zi in range(nz - 1):
            for ui in range(nu - 1):
                bm.faces.new((grid_top[zi][ui], grid_top[zi + 1][ui], grid_top[zi + 1][ui + 1], grid_top[zi][ui + 1]))
                bm.faces.new((grid_bot[zi][ui], grid_bot[zi][ui + 1], grid_bot[zi + 1][ui + 1], grid_bot[zi + 1][ui]))
            # Side skirt lower edge rims
            bm.faces.new((grid_top[zi][0], grid_bot[zi][0], grid_bot[zi + 1][0], grid_top[zi + 1][0]))
            bm.faces.new((grid_top[zi][-1], grid_top[zi + 1][-1], grid_bot[zi + 1][-1], grid_bot[zi][-1]))
        for ui in range(nu - 1):
            bm.faces.new((grid_top[0][ui], grid_top[0][ui + 1], grid_bot[0][ui + 1], grid_bot[0][ui]))
            bm.faces.new((grid_top[-1][ui], grid_bot[-1][ui], grid_bot[-1][ui + 1], grid_top[-1][ui + 1]))

        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent
        return self.finalize_obj(obj, mat, bevel_width=0.003, segments=2)

    def add_sculpted_counterweight(self, name, mat, parent):
        """Build 32-seg Balkancar DV-1792 cast-iron counterweight w/ compound crown & tucked under-belly."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        y_layers = [0.22, 0.30, 0.44, 0.62, 0.78, 0.90, 0.96]
        arc_segs = 32
        grid = []
        for y in y_layers:
            row = []
            top_taper = 1.0 - max(0.0, (y - 0.72) / 0.26) * 0.085
            bot_taper = 1.0 - max(0.0, (0.38 - y) / 0.18) * 0.095
            w_scale = top_taper * bot_taper
            z_rear = 1.405 - max(0.0, (y - 0.74) / 0.24) * 0.055 - max(0.0, (0.36 - y) / 0.16) * 0.075
            half_w = 0.642 * w_scale
            z_front = 0.76
            for ai in range(arc_segs + 1):
                u = float(ai) / float(arc_segs)
                ang = u * math.pi  # 0 (+X) -> pi (-X)
                gx = math.cos(ang) * half_w
                gz = z_front + math.sin(ang) ** 0.70 * (z_rear - z_front)
                # Subtle cast shoulder rib swell around mid-belt Y=0.62..0.78
                belt = math.sin(max(0.0, min(1.0, (y - 0.30) / 0.66)) * math.pi) * 0.015
                gx *= (1.0 + belt)
                gz += belt * math.sin(ang) * 0.65
                row.append(bm.verts.new(g2b(gx, y, gz)))
            grid.append(row)
        for yi in range(len(grid) - 1):
            for ai in range(arc_segs):
                bm.faces.new((grid[yi][ai], grid[yi][ai + 1], grid[yi + 1][ai + 1], grid[yi + 1][ai]))
        for yi in range(len(grid) - 1):
            bm.faces.new((grid[yi][arc_segs], grid[yi][0], grid[yi + 1][0], grid[yi + 1][arc_segs]))
        bm.faces.new(list(reversed(grid[0])))
        bm.faces.new(grid[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent
        return self.finalize_obj(obj, mat, bevel_width=0.004, segments=2)

    def add_sculpted_seat_cushion(self, name, size_g, godot_pos, rot_deg, mat, parent, is_backrest=False):
        """Contoured ergonomic ribbed vinyl bucket cushion or wrap backrest sculpted from subdivided box."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=2.0)
        bmesh.ops.subdivide_edges(bm, edges=list(bm.edges), cuts=6, use_grid_fill=True)
        hx, hy, hz = size_g[0] * 0.5, size_g[1] * 0.5, size_g[2] * 0.5
        for v in bm.verts:
            u, vv, w = v.co.x, v.co.z, -v.co.y
            # Pillow cross-section rounding
            edge_r = 1.0 - 0.14 * (u * u * vv * vv)
            if not is_backrest:
                # Side bolster rise on left/right + curved front waterfall edge + stitched cushion ribs
                bolster = 0.24 * max(0.0, (abs(u) - 0.55) / 0.45) ** 1.3 * (1.0 if vv > -0.2 else 0.2)
                rib = 0.065 * abs(math.cos(w * math.pi * 2.0)) * (1.0 - min(1.0, abs(u) * 1.15)) if vv > 0.2 else 0.0
                waterfall = -0.18 * max(0.0, (-w - 0.65) / 0.35) * (1.0 if vv > 0.0 else 0.0)
                vv = vv * (0.94 - 0.08 * (w * w)) + bolster + rib + waterfall
            else:
                # Lumbar wrap curve + upper corner shoulder taper + vertical stitch ribs
                wrap_z = -0.22 * (u * u) * (1.0 if w < 0.2 else 0.4)
                top_taper = 1.0 - 0.18 * max(0.0, (vv - 0.35) / 0.65)
                rib = 0.06 * abs(math.cos(u * math.pi * 2.0)) * (1.0 - min(1.0, abs(vv) * 1.1)) if w < -0.2 else 0.0
                u *= top_taper
                w = w * 0.92 + wrap_z - rib
            v.co = Vector(g2b(u * edge_r * hx, vv * hy, w * edge_r * hz))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.location = Vector(g2b(*godot_pos))
        obj.rotation_euler = Euler(rot_g2b(*rot_deg), "XYZ")
        obj.parent = parent
        return self.finalize_obj(obj, mat, bevel_width=0.0, segments=1)

    def _extrude_side_profile_x(self, name, gx_offset, hw, pts_side, mat, parent, bevel=0.003):
        """Extrude a closed 2D (z, y) profile symmetrically across X = gx_offset +/- hw."""
        mesh = bpy.data.meshes.new(name)
        bm = bmesh.new()
        front_verts = [bm.verts.new(g2b(gx_offset - hw, y, z)) for (z, y) in pts_side]
        back_verts = [bm.verts.new(g2b(gx_offset + hw, y, z)) for (z, y) in pts_side]
        bm.faces.new(list(reversed(front_verts)))
        bm.faces.new(back_verts)
        n = len(pts_side)
        for i in range(n):
            ni = (i + 1) % n
            bm.faces.new((front_verts[i], front_verts[ni], back_verts[ni], back_verts[i]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name, mesh)
        self.col.objects.link(obj)
        obj.parent = parent
        return self.finalize_obj(obj, mat, bevel_width=bevel, segments=2)

    def add_forged_tine(self, name, gx_offset, mat_steel, mat_tip, parent):
        """Build 1.25m forged L-profile steel fork tine with high-vis yellow safety tip & heel collar."""
        hw = 0.066  # 132mm wide tine
        pts_rear = [
            (-0.170, 0.480),
            (-0.222, 0.480),
            (-0.222, 0.056),
            (-0.260, 0.048),
            (-1.140, 0.046),
            (-1.140, 0.002),
            (-0.220, 0.002),
            (-0.175, 0.018),
            (-0.170, 0.062),
        ]
        pts_tip = [
            (-1.141, 0.046),
            (-1.320, 0.046),
            (-1.620, 0.020),
            (-1.620, 0.002),
            (-1.141, 0.002),
        ]
        self._extrude_side_profile_x(f"{name}_RearBlade", gx_offset, hw, pts_rear, mat_steel, parent, bevel=0.003)
        self._extrude_side_profile_x(f"{name}_SafetyTip", gx_offset, hw, pts_tip, mat_tip, parent, bevel=0.0025)

    def _join_direct_children_by_mat(self, pivot_node):
        direct_meshes = [ch for ch in pivot_node.children if ch.type == "MESH"]
        if not direct_meshes:
            return
        bpy.context.view_layer.update()
        inv_parent = pivot_node.matrix_world.inverted()
        by_mat = {}
        for obj in direct_meshes:
            mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
            by_mat.setdefault(mname, []).append(obj)
        for mname, mobjs in by_mat.items():
            for o in mobjs:
                rel_mat = inv_parent @ o.matrix_world.copy()
                o.parent = None
                o.matrix_world = rel_mat
            bpy.ops.object.select_all(action="DESELECT")
            for o in mobjs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = mobjs[0]
            if len(mobjs) > 1:
                bpy.ops.object.join()
            joined = bpy.context.view_layer.objects.active
            joined.name = f"{pivot_node.name}_{mname}"
            bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
            joined.parent = pivot_node
            joined.matrix_parent_inverse = Matrix.Identity(4)
            joined.location = (0.0, 0.0, 0.0)

    def finalize_and_export(self, out_path, cube_size=0.85):
        inv_scale = 1.0 / max(cube_size, 1e-4)
        bpy.context.view_layer.update()
        for obj in list(bpy.data.objects):
            if obj.type != "MESH" or not obj.data.polygons:
                continue
            tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
            tri.min_vertices = 5
            tri.keep_custom_normals = True
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            for mod in list(obj.modifiers):
                bpy.ops.object.modifier_apply(modifier=mod.name)
            bm = bmesh.new()
            bm.from_mesh(obj.data)
            uv_layer = bm.loops.layers.uv.verify()
            for face in bm.faces:
                n = face.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for loop in face.loops:
                    co = loop.vert.co
                    if ax >= ay and ax >= az:
                        u, v = co.y * inv_scale, co.z * inv_scale
                    elif ay >= ax and ay >= az:
                        u, v = co.x * inv_scale, co.z * inv_scale
                    else:
                        u, v = co.x * inv_scale, co.y * inv_scale
                    loop[uv_layer].uv = (u, v)
            bm.to_mesh(obj.data)
            bm.free()
            obj.data.update()

        bpy.context.view_layer.update()
        for piv in self.pivot_nodes:
            self._join_direct_children_by_mat(piv)

        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        bpy.ops.export_scene.gltf(
            filepath=out_path,
            export_format="GLB",
            export_yup=True,
            export_apply=True,
            export_texcoords=True,
            export_normals=True,
            export_tangents=True,
            export_materials="EXPORT",
        )
        return verify_glb_binary(out_path, self.part_count)


def verify_glb_binary(glb_path, part_count):
    with open(glb_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    nodes = g.get("nodes", [])
    missing_uv = sum(1 for m in meshes for pr in m.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for m in meshes for pr in m.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {glb_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {glb_path}"
    assert ds_count == 0, f"doubleSided={ds_count} in {glb_path}"
    assert part_count >= 180, f"CAD part count {part_count} below 180 benchmark in {glb_path}"
    node_names = [n.get("name", "") for n in nodes]
    for req in (
        "ChassisRoot", "MastOuterPivot", "MastInnerStage", "ForkCarriage",
        "Wheel_FL", "Wheel_FR", "Wheel_RL_Steer", "Wheel_RR_Steer",
        "SteeringWheel", "LeverLiftPivot", "LeverTiltPivot", "HandbrakePivot",
        "WorkHeadlights", "AmberRoofBeacon", "BeaconRotor", "BackrestGuard", "ForkLeft", "ForkRight",
    ):
        assert req in node_names, f"Missing required node '{req}' in {glb_path}"
    print(f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={part_count} meshes={len(meshes)} nodes={len(nodes)} missing_uv=0 missing_tan=0 doubleSided=0")
    return {"file": os.path.basename(glb_path), "parts": part_count, "meshes": len(meshes)}


def build_wheel_assembly(b, m, steer_pivot, spin_pivot, radius, width, is_front, side_sign):
    """Build 36-seg bulged pneumatic tire, angled V-chevron tread lugs, split-rim wheel & planetary hub."""
    hw = width * 0.5
    r_rim = radius * 0.55
    r_bezel = radius * 0.61
    r_sh = radius * 0.905
    # Closed bulged industrial pneumatic tire carcass profile
    tire_prof = [
        (r_rim - 0.012, -hw * 0.78),
        (r_bezel, -hw * 0.95),
        (radius * 0.76, -hw * 1.03),
        (r_sh, -hw * 0.97),
        (radius * 0.992, -hw * 0.78),
        (radius * 0.992, hw * 0.78),
        (r_sh, hw * 0.97),
        (radius * 0.76, hw * 1.03),
        (r_bezel, hw * 0.95),
        (r_rim - 0.012, hw * 0.78),
        (r_rim - 0.012, -hw * 0.78),
    ]
    b.add_lathe_wheel_y_axis(f"{spin_pivot.name}_Tire", tire_prof, 36, m["tire_rubber"], parent=spin_pivot)

    # Staggered dual-row angled V-chevron tread lugs around circumference
    lug_cnt = 20 if is_front else 14
    for li in range(lug_cnt):
        ang = 2.0 * math.pi * li / lug_cnt
        rot_x = math.degrees(ang)
        for lr_s in (-1.0, 1.0):
            sub_ang = ang + (0.08 if lr_s > 0.0 else 0.0)
            ly = math.cos(sub_ang) * (radius - 0.004)
            lz = math.sin(sub_ang) * (radius - 0.004)
            b.add_box_g(
                f"{spin_pivot.name}_Chevron_{li}_{int(lr_s)}",
                (width * 0.42, 0.022, 0.040),
                (lr_s * width * 0.21, ly, lz),
                m["tire_rubber"],
                rot_deg=(rot_x, lr_s * -24.0, 0.0),
                parent=spin_pivot,
                bevel=0.002,
            )

    # Split-rim bolted outer olive wheel + recessed dish + planetary hubcap + studs
    rim_prof = [
        (0.072, side_sign * hw * 0.16),
        (r_rim * 0.56, side_sign * hw * 0.24),
        (r_rim * 0.74, side_sign * hw * 0.64),
        (r_rim, side_sign * hw * 0.80),
        (r_rim, -side_sign * hw * 0.78),
        (r_rim * 0.54, -side_sign * hw * 0.22),
        (0.072, -side_sign * hw * 0.16),
    ]
    b.add_lathe_wheel_y_axis(f"{spin_pivot.name}_Rim", rim_prof, 32, m["olive_steel"], parent=spin_pivot)
    b.add_cyl_g(
        f"{spin_pivot.name}_HubCap",
        0.086 if is_front else 0.068,
        0.082,
        (side_sign * hw * 0.36, 0.0, 0.0),
        m["cast_iron"],
        rot_deg=(0.0, 0.0, 90.0),
        verts=24,
        parent=spin_pivot,
    )
    # Brass axle grease nipple on center cap
    b.add_cyl_g(
        f"{spin_pivot.name}_HubCapBolt",
        0.026 if is_front else 0.020,
        0.024,
        (side_sign * (hw * 0.36 + 0.045), 0.0, 0.0),
        m["brass"],
        rot_deg=(0.0, 0.0, 90.0),
        verts=6,
        parent=spin_pivot,
    )
    lug_bolts = 8 if is_front else 6
    bolt_r = r_rim * 0.44
    for bi in range(lug_bolts):
        ba = 2.0 * math.pi * bi / lug_bolts
        b.add_hex_bolt_g(
            f"{spin_pivot.name}_LugBolt_{bi}",
            0.015,
            0.032,
            (side_sign * hw * 0.28, math.cos(ba) * bolt_r, math.sin(ba) * bolt_r),
            m["oiled_steel"],
            rot_deg=(0.0, 0.0, 90.0),
            parent=spin_pivot,
        )
    # Outer split-rim clamp bolts (6)
    rim_bolt_r = r_rim * 0.84
    for rbi in range(6):
        ra = 2.0 * math.pi * rbi / 6.0 + 0.25
        b.add_hex_bolt_g(
            f"{spin_pivot.name}_RimBolt_{rbi}",
            0.011,
            0.024,
            (side_sign * hw * 0.68, math.cos(ra) * rim_bolt_r, math.sin(ra) * rim_bolt_r),
            m["oiled_steel"],
            rot_deg=(0.0, 0.0, 90.0),
            parent=spin_pivot,
        )
    # Cast brake backing drum on steer pivot (non-spinning)
    b.add_cyl_g(
        f"{steer_pivot.name}_HubDrum",
        r_rim * 0.52,
        0.095,
        (-side_sign * hw * 0.38, 0.0, 0.0),
        m["cast_iron"],
        rot_deg=(0.0, 0.0, 90.0),
        verts=22,
        parent=steer_pivot,
    )


def build_balkancar_dv1792():
    b = ForkliftCADBuilder("BalkancarDV1792Root")
    m = {
        "ochre_yellow": b.make_mat("ochre_yellow", (0.788, 0.561, 0.133, 1.0), metallic=0.20, roughness=0.50),
        "olive_steel": b.make_mat("olive_steel", (0.149, 0.220, 0.180, 1.0), metallic=0.25, roughness=0.52),
        "cast_iron": b.make_mat("cast_iron", (0.125, 0.133, 0.141, 1.0), metallic=0.70, roughness=0.62),
        "exhaust_grate": b.make_mat("exhaust_grate", (0.35, 0.30, 0.27, 1.0), metallic=0.72, roughness=0.76),
        "oiled_steel": b.make_mat("oiled_steel", (0.500, 0.530, 0.555, 1.0), metallic=0.88, roughness=0.28),
        "chrome_rod": b.make_mat("chrome_rod", (0.790, 0.820, 0.845, 1.0), metallic=0.95, roughness=0.14),
        "tire_rubber": b.make_mat("tire_rubber", (0.105, 0.108, 0.112, 1.0), metallic=0.04, roughness=0.86),
        "bakelite": b.make_mat("bakelite", (0.092, 0.094, 0.098, 1.0), metallic=0.06, roughness=0.36),
        "leather_seat": b.make_mat("leather_seat", (0.210, 0.168, 0.138, 1.0), metallic=0.02, roughness=0.74),
        "brass": b.make_mat("brass", (0.680, 0.520, 0.210, 1.0), metallic=0.88, roughness=0.30),
        "plaque_plate": b.make_mat("plaque_plate", (0.085, 0.095, 0.090, 1.0), metallic=0.44, roughness=0.68),
        "fork_steel": b.make_mat("fork_steel", (0.62, 0.66, 0.70, 1.0), metallic=0.78, roughness=0.42),
        "fork_tip_hazard": b.make_mat("fork_tip_hazard", (0.95, 0.65, 0.08, 1.0), metallic=0.16, roughness=0.46),
        "headlight_lens": b.make_mat("headlight_lens", (0.95, 0.90, 0.72, 1.0), metallic=0.05, roughness=0.14, emission=(1.0, 0.88, 0.62, 1.0), emission_strength=0.18),
        "amber_beacon": b.make_mat("amber_beacon", (0.95, 0.54, 0.06, 1.0), metallic=0.04, roughness=0.18, alpha=0.82, emission=(1.0, 0.56, 0.08, 1.0), emission_strength=0.28),
        "tail_red": b.make_mat("tail_red", (0.72, 0.10, 0.08, 1.0), metallic=0.08, roughness=0.22, emission=(0.95, 0.15, 0.10, 1.0), emission_strength=0.16),
    }

    chassis = b.make_pivot("ChassisRoot", (0.0, 0.0, 0.0), parent=b.root)

    # 1. Underframe Chassis Skid, Axles, Belly Guard, & Non-Slip Footwell
    b.add_box_g("UnderframeMainSkid", (0.92, 0.16, 1.88), (0.0, 0.26, 0.08), m["cast_iron"], parent=chassis, bevel=0.004)
    b.add_box_g("FrontDriveAxleTube", (1.06, 0.18, 0.22), (0.0, 0.395, -0.78), m["cast_iron"], parent=chassis, bevel=0.004)
    b.add_cyl_g("FrontDiffHousing", 0.16, 0.26, (0.0, 0.395, -0.78), m["cast_iron"], rot_deg=(90.0, 0.0, 0.0), verts=24, parent=chassis)
    b.add_box_g("RearSteerAxleBeam", (0.94, 0.14, 0.18), (0.0, 0.305, 0.92), m["cast_iron"], parent=chassis, bevel=0.004)
    b.add_cyl_g("RearSteerTieRod", 0.018, 0.84, (0.0, 0.24, 0.84), m["oiled_steel"], rot_deg=(0.0, 0.0, 90.0), verts=12, parent=chassis)
    b.add_box_g("FloorDeckFootwell", (0.96, 0.06, 0.62), (0.0, 0.44, -0.34), m["cast_iron"], parent=chassis, bevel=0.003)
    b.add_box_g("FloorRubberMat", (0.86, 0.018, 0.52), (0.0, 0.478, -0.34), m["tire_rubber"], parent=chassis, bevel=0.002)

    # 2. Curved Wheel-Arch Fenders, Flush Side Body Skirts (clear for Fuel Filler + Plaques!), Steps & Steps Tread
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        # Side skirt keeping X = +/-0.648 flush across Z = 0.0..0.85, Y = 0.42..0.90 for plaques & fuel filler!
        b.add_box_g(f"SideSkirtRear_{stag}", (0.12, 0.48, 0.86), (sx * 0.588, 0.66, 0.42), m["ochre_yellow"], parent=chassis, bevel=0.006, segments=2)
        b.add_box_g(f"SideSkirtLowerSill_{stag}", (0.14, 0.12, 0.86), (sx * 0.580, 0.34, 0.42), m["cast_iron"], parent=chassis, bevel=0.004)
        # Rear steer wheel arch curved fender lip
        b.add_curved_fender_arch(f"RearArchFlare_{stag}", sx * 0.565, 0.305, 0.92, 0.345, 0.388, 0.16, -62.0, 62.0, 12, m["olive_steel"], chassis)
        # Recessed diamond-tread boarding step + kick guard + lower rail
        b.add_box_g(f"SideStepPlate_{stag}", (0.18, 0.032, 0.38), (sx * 0.54, 0.40, -0.18), m["exhaust_grate"], parent=chassis, bevel=0.002)
        b.add_box_g(f"SideStepSillRail_{stag}", (0.11, 0.085, 0.44), (sx * 0.59, 0.24, -0.18), m["ochre_yellow"], parent=chassis, bevel=0.004)
        b.add_box_g(f"SideStepOuterLip_{stag}", (0.025, 0.048, 0.38), (sx * 0.625, 0.415, -0.18), m["cast_iron"], parent=chassis, bevel=0.002)

        # Curved semicircular 16-seg front drive wheel-arch fenders + rolled edge lip + rear rubber splash mudflaps
        b.add_curved_fender_arch(f"FrontWheelArch_{stag}", sx * 0.58, 0.395, -0.78, 0.445, 0.488, 0.29, -46.0, 44.0, 16, m["ochre_yellow"], chassis)
        b.add_curved_fender_arch(f"FrontArchEdgeLip_{stag}", sx * 0.725, 0.395, -0.78, 0.442, 0.495, 0.032, -46.0, 44.0, 16, m["tire_rubber"], chassis)
        b.add_box_g(f"FrontMudflap_{stag}", (0.28, 0.24, 0.026), (sx * 0.58, 0.52, -0.39), m["tire_rubber"], rot_deg=(-12.0, 0.0, 0.0), parent=chassis, bevel=0.002)
        b.add_box_g(f"FrontCowlCheek_{stag}", (0.10, 0.42, 0.48), (sx * 0.42, 0.72, -0.52), m["ochre_yellow"], parent=chassis, bevel=0.004)

    # Front Apron & Mast Trunnion Mounts + Twin Hydraulic Tilt Cylinders
    b.add_box_g("FrontChassisNose", (0.86, 0.36, 0.22), (0.0, 0.48, -0.90), m["cast_iron"], parent=chassis, bevel=0.005)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"MastTrunnionEar_{stag}", (0.08, 0.22, 0.22), (sx * 0.39, 0.38, -0.96), m["cast_iron"], parent=chassis, bevel=0.003)
        b.add_cyl_g(f"MastTrunnionPin_{stag}", 0.036, 0.14, (sx * 0.39, 0.36, -0.96), m["oiled_steel"], rot_deg=(0.0, 0.0, 90.0), verts=16, parent=chassis)
        b.add_cyl_g(f"TiltCylBarrel_{stag}", 0.044, 0.34, (sx * 0.43, 0.84, -0.60), m["olive_steel"], rot_deg=(78.0, 0.0, 0.0), verts=18, parent=chassis)
        b.add_cyl_g(f"TiltCylClevisRing_{stag}", 0.052, 0.045, (sx * 0.43, 0.87, -0.75), m["brass"], rot_deg=(78.0, 0.0, 0.0), verts=16, parent=chassis)
        b.add_cyl_g(f"TiltCylRod_{stag}", 0.024, 0.28, (sx * 0.43, 0.89, -0.84), m["chrome_rod"], rot_deg=(78.0, 0.0, 0.0), verts=16, parent=chassis)
        b.add_box_g(f"TiltCylRearMount_{stag}", (0.07, 0.09, 0.10), (sx * 0.43, 0.80, -0.45), m["cast_iron"], parent=chassis)

    # 3. Sculpted Clamshell Engine Hood, Louvers & 32-Seg Rounded Cast Counterweight
    b.add_sculpted_hood_bonnet("EngineHoodBonnet", m["ochre_yellow"], chassis)
    b.add_box_g("EngineHoodTopSaddle", (0.48, 0.035, 0.68), (0.0, 1.022, 0.38), m["olive_steel"], parent=chassis, bevel=0.005)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        for li in range(5):
            b.add_box_g(f"HoodLouver_{stag}_{li}", (0.024, 0.018, 0.34), (sx * 0.515, 0.78 + li * 0.038, 0.30), m["cast_iron"], rot_deg=(0.0, 0.0, sx * 18.0), parent=chassis, bevel=0.001)
        b.add_cyl_g(f"HoodHingeKnuckle_{stag}", 0.022, 0.07, (sx * 0.24, 0.96, 0.80), m["cast_iron"], rot_deg=(0.0, 0.0, 90.0), verts=12, parent=chassis)
        b.add_box_g(f"HoodRubberLatch_{stag}", (0.028, 0.095, 0.032), (sx * 0.535, 0.74, 0.02), m["tire_rubber"], parent=chassis, bevel=0.002)

    b.add_sculpted_counterweight("RearCounterweightMass", m["ochre_yellow"], chassis)
    b.add_box_g("CounterweightSkirtTrim", (0.96, 0.10, 0.24), (0.0, 0.25, 1.24), m["cast_iron"], parent=chassis, bevel=0.004)
    b.add_box_g("CounterweightTowPocket", (0.26, 0.17, 0.14), (0.0, 0.44, 1.37), m["cast_iron"], parent=chassis, bevel=0.003)
    b.add_cyl_g("CounterweightTowPin", 0.020, 0.23, (0.0, 0.46, 1.38), m["oiled_steel"], verts=14, parent=chassis)
    b.add_torus_g("CounterweightTowPinRing", 0.036, 0.007, (0.0, 0.56, 1.38), m["oiled_steel"], rot_deg=(0.0, 0.0, 90.0), maj_segs=14, min_segs=6, parent=chassis)
    b.add_box_g("CounterweightTopGrilleFrame", (0.62, 0.036, 0.22), (0.0, 0.962, 1.12), m["cast_iron"], parent=chassis, bevel=0.003)
    b.add_box_g("CounterweightRadiatorMesh", (0.56, 0.024, 0.18), (0.0, 0.972, 1.12), m["exhaust_grate"], parent=chassis, bevel=0.001)
    for gx_bar in (-0.20, -0.10, 0.0, 0.10, 0.20):
        b.add_box_g(f"CWGrilleSlat_{int(gx_bar*100)}", (0.020, 0.038, 0.18), (gx_bar, 0.978, 1.12), m["olive_steel"], parent=chassis, bevel=0.001)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"RearBumperPad_{stag}", (0.16, 0.12, 0.065), (sx * 0.40, 0.34, 1.33), m["tire_rubber"], rot_deg=(0.0, sx * 24.0, 0.0), parent=chassis, bevel=0.005)
        b.add_box_g(f"RearLampHousing_{stag}", (0.17, 0.082, 0.068), (sx * 0.44, 0.78, 1.255), m["bakelite"], rot_deg=(0.0, sx * 22.0, 0.0), parent=chassis, bevel=0.003)
        b.add_box_g(f"RearTailLens_{stag}", (0.09, 0.052, 0.02), (sx * 0.45, 0.78, 1.285), m["tail_red"], rot_deg=(0.0, sx * 22.0, 0.0), parent=chassis, bevel=0.001)
        b.add_box_g(f"RearAmberLens_{stag}", (0.045, 0.052, 0.02), (sx * 0.38, 0.78, 1.31), m["amber_beacon"], rot_deg=(0.0, sx * 22.0, 0.0), parent=chassis, bevel=0.001)
        b.add_box_g(f"RearLampGuardBar_{stag}", (0.18, 0.012, 0.012), (sx * 0.44, 0.78, 1.305), m["oiled_steel"], rot_deg=(0.0, sx * 22.0, 0.0), parent=chassis, bevel=0.001)

    # Stamped Metal Plaques ("БАЛКАНКАР ДВ-1792") on Left/Right Skirts & Cast Boss on Counterweight
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"SidePlaquePlate_{stag}", (0.018, 0.13, 0.62), (sx * 0.654, 0.62, 0.42), m["plaque_plate"], parent=chassis, bevel=0.0015)
        for rz in (-0.27, 0.27):
            for ry in (-0.045, 0.045):
                b.add_hex_bolt_g(f"SidePlaqueRivet_{stag}_{int(rz*100)}_{int(ry*100)}", 0.008, 0.014, (sx * 0.664, 0.62 + ry, 0.42 + rz), m["brass"], rot_deg=(0.0, 0.0, 90.0), parent=chassis)
    b.add_box_g("RearPlaqueCastBoss", (0.60, 0.16, 0.055), (0.0, 0.78, 1.375), m["ochre_yellow"], parent=chassis, bevel=0.004)
    b.add_box_g("RearPlaquePlate", (0.56, 0.13, 0.020), (0.0, 0.78, 1.405), m["plaque_plate"], parent=chassis, bevel=0.0015)

    # 4. Left Diesel Exhaust Stack w/ Perforated Heat Shield & Flapper + Right Cyclone Air Pre-Cleaner Snorkel
    b.add_swept_tube_g(
        "ExhaustElbowPipe",
        [(-0.22, 0.84, 0.86), (-0.42, 0.88, 0.94), (-0.49, 1.00, 0.98), (-0.49, 1.15, 0.98)],
        0.028, m["cast_iron"], sides=12, parent=chassis,
    )
    b.add_cyl_g("ExhaustMufflerCan", 0.056, 0.56, (-0.49, 1.43, 0.98), m["olive_steel"], verts=20, parent=chassis)
    # Perforated outer heat shield shroud & bolted strap clamps
    b.add_cyl_g("ExhaustHeatShield", 0.072, 0.48, (-0.49, 1.43, 0.98), m["exhaust_grate"], verts=16, parent=chassis)
    for cy_b in (1.20, 1.66):
        b.add_cyl_g(f"ExhaustClampBand_{int(cy_b*100)}", 0.076, 0.026, (-0.49, cy_b, 0.98), m["cast_iron"], verts=20, parent=chassis)
    b.add_swept_tube_g(
        "ExhaustTailPipe",
        [(-0.49, 1.71, 0.98), (-0.49, 1.94, 0.98), (-0.49, 2.00, 1.03), (-0.49, 2.03, 1.09)],
        0.026, m["cast_iron"], sides=12, parent=chassis,
    )
    b.add_cyl_g("ExhaustRainFlapper", 0.032, 0.008, (-0.49, 2.055, 1.09), m["oiled_steel"], rot_deg=(-18.0, 0.0, 0.0), verts=14, parent=chassis)

    # Right-rear Soviet Cyclone Air-Intake Pre-Cleaner Snorkel
    b.add_swept_tube_g(
        "AirIntakeSnorkelPipe",
        [(0.28, 0.88, 0.84), (0.46, 0.94, 0.88), (0.49, 1.12, 0.90), (0.49, 1.88, 0.90)],
        0.025, m["cast_iron"], sides=12, parent=chassis,
    )
    b.add_cyl_g("CyclonePreCleanerBowl", 0.068, 0.095, (0.49, 1.92, 0.90), m["ochre_yellow"], verts=20, parent=chassis)
    b.add_cone_g("CyclonePreCleanerCap", 0.088, 0.035, 0.048, (0.49, 1.99, 0.90), m["olive_steel"], verts=20, parent=chassis)

    # 5. Swept Bent-Tubular ROPS Overhead Guard Cage, Grab Handles & Convex Mirror
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        px = sx * 0.48
        # 4-bolt cast mounting pads + hex bolts
        b.add_box_g(f"ROPS_RearFoot_{stag}", (0.125, 0.032, 0.145), (px, 0.935, 0.78), m["cast_iron"], parent=chassis, bevel=0.002)
        b.add_box_g(f"ROPS_FrontFoot_{stag}", (0.125, 0.032, 0.145), (px, 0.890, -0.70), m["cast_iron"], parent=chassis, bevel=0.002)
        for bx_o in (-0.042, 0.042):
            b.add_hex_bolt_g(f"ROPS_RearBolt_{stag}_{int(bx_o*100)}", 0.009, 0.022, (px + bx_o, 0.955, 0.78), m["oiled_steel"], parent=chassis)
            b.add_hex_bolt_g(f"ROPS_FrontBolt_{stag}_{int(bx_o*100)}", 0.009, 0.022, (px + bx_o, 0.910, -0.70), m["oiled_steel"], parent=chassis)
        # Continuous curved tubular ROPS side hoop (A-pillar -> curved roof rail -> B-pillar)
        b.add_swept_tube_g(
            f"ROPS_SideArchTube_{stag}",
            [
                (px, 0.90, -0.70),
                (px, 1.50, -0.50),
                (px, 1.98, -0.33),
                (px, 2.09, -0.24),
                (px, 2.10, 0.25),
                (px, 2.09, 0.72),
                (px, 1.96, 0.78),
                (px, 0.94, 0.78),
            ],
            0.036, m["olive_steel"], sides=14, parent=chassis,
        )
        # Corner gusset webs & climb grab handles
        b.add_box_g(f"ROPS_GussetFront_{stag}", (0.024, 0.085, 0.085), (px, 2.035, -0.24), m["cast_iron"], rot_deg=(45.0, 0.0, 0.0), parent=chassis, bevel=0.002)
        b.add_box_g(f"ROPS_GussetRear_{stag}", (0.024, 0.095, 0.095), (px, 2.025, 0.73), m["cast_iron"], rot_deg=(45.0, 0.0, 0.0), parent=chassis, bevel=0.002)
        b.add_swept_tube_g(
            f"OperatorGrabHandle_{stag}",
            [(px + sx * 0.04, 1.12, -0.62), (px + sx * 0.095, 1.16, -0.60), (px + sx * 0.095, 1.44, -0.51), (px + sx * 0.04, 1.46, -0.50)],
            0.013, m["cast_iron"], sides=8, parent=chassis,
        )

    # Left-side adjustable convex rearview mirror on bent A-pillar stalk
    b.add_swept_tube_g("RearviewMirrorStalk", [(-0.50, 1.72, -0.43), (-0.64, 1.76, -0.45), (-0.66, 1.70, -0.45)], 0.009, m["cast_iron"], sides=8, parent=chassis)
    b.add_box_g("RearviewMirrorShell", (0.028, 0.145, 0.095), (-0.66, 1.66, -0.45), m["bakelite"], rot_deg=(0.0, 26.0, 0.0), parent=chassis, bevel=0.004)
    b.add_box_g("RearviewMirrorGlass", (0.008, 0.125, 0.075), (-0.652, 1.66, -0.438), m["chrome_rod"], rot_deg=(0.0, 26.0, 0.0), parent=chassis, bevel=0.001)

    # Overhead ROPS Crossbars + Front Sloped Visor + 9 Guard Bars
    b.add_box_g("ROPS_HeaderFront", (1.02, 0.068, 0.078), (0.0, 2.10, -0.26), m["olive_steel"], parent=chassis, bevel=0.004)
    b.add_box_g("ROPS_VisorLip", (0.98, 0.032, 0.115), (0.0, 2.095, -0.34), m["olive_steel"], rot_deg=(16.0, 0.0, 0.0), parent=chassis, bevel=0.003)
    b.add_box_g("ROPS_HeaderRear", (1.02, 0.068, 0.078), (0.0, 2.10, 0.76), m["olive_steel"], parent=chassis, bevel=0.004)
    b.add_box_g("ROPS_HeaderMid", (0.96, 0.042, 0.065), (0.0, 2.11, 0.25), m["olive_steel"], parent=chassis, bevel=0.002)
    for si in range(9):
        sx_bar = -0.38 + si * 0.095
        b.add_box_g(f"ROPS_RoofGuardSlat_{si}", (0.020, 0.034, 1.00), (sx_bar, 2.125, 0.25), m["cast_iron"], parent=chassis, bevel=0.0015)

    # WorkHeadlights sub-node (Twin front caged A-pillar lamps + Rear work lamp)
    headlights = b.make_pivot("WorkHeadlights", (0.0, 0.0, 0.0), parent=chassis)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        hx, hy, hz = sx * 0.585, 1.66, -0.56
        b.add_box_g(f"HeadlampBracket_{stag}", (0.11, 0.035, 0.05), (sx * 0.535, hy - 0.03, hz), m["cast_iron"], parent=headlights)
        b.add_cyl_g(f"HeadlampCan_{stag}", 0.072, 0.088, (hx, hy, hz), m["cast_iron"], rot_deg=(90.0, 0.0, 0.0), verts=22, parent=headlights)
        b.add_cyl_g(f"HeadlampLens_{stag}", 0.060, 0.016, (hx, hy, hz - 0.044), m["headlight_lens"], rot_deg=(90.0, 0.0, 0.0), verts=22, parent=headlights)
        for ci in range(3):
            b.add_box_g(f"HeadlampCageH_{stag}_{ci}", (0.142, 0.008, 0.008), (hx, hy + (ci - 1) * 0.034, hz - 0.058), m["oiled_steel"], parent=headlights, bevel=0.0)
            b.add_box_g(f"HeadlampCageV_{stag}_{ci}", (0.008, 0.142, 0.008), (hx + (ci - 1) * 0.034, hy, hz - 0.058), m["oiled_steel"], parent=headlights, bevel=0.0)
    b.add_cyl_g("RearWorkLampCan", 0.056, 0.070, (0.34, 2.02, 0.82), m["cast_iron"], rot_deg=(100.0, 0.0, 0.0), verts=18, parent=headlights)
    b.add_cyl_g("RearWorkLampLens", 0.046, 0.012, (0.34, 2.01, 0.855), m["headlight_lens"], rot_deg=(100.0, 0.0, 0.0), verts=18, parent=headlights)

    # AmberRoofBeacon sub-node
    beacon = b.make_pivot("AmberRoofBeacon", (0.0, 2.135, 0.68), parent=chassis)
    b.add_cyl_g("BeaconPedestal", 0.074, 0.048, (0.0, 0.024, 0.0), m["cast_iron"], verts=20, parent=beacon)
    b.add_cyl_g("BeaconAmberDome", 0.058, 0.125, (0.0, 0.105, 0.0), m["amber_beacon"], verts=24, parent=beacon)
    for bi in range(4):
        ang = math.radians(45.0 + bi * 90.0)
        b.add_cyl_g(f"BeaconCageStrut_{bi}", 0.006, 0.145, (math.cos(ang) * 0.072, 0.105, math.sin(ang) * 0.072), m["oiled_steel"], verts=8, parent=beacon)
    b.add_torus_g("BeaconCageRingTop", 0.072, 0.0055, (0.0, 0.175, 0.0), m["oiled_steel"], maj_segs=20, min_segs=6, parent=beacon)
    beacon_rotor = b.make_pivot("BeaconRotor", (0.0, 0.105, 0.0), parent=beacon)
    b.add_box_g("BeaconReflectorScoop", (0.052, 0.068, 0.022), (0.0, 0.0, 0.015), m["chrome_rod"], parent=beacon_rotor, bevel=0.001)

    # 6. Contoured Ribbed Spring-Suspension Bucket Seat, Steering Shroud, Column Shifter & Hydraulic Valve Bank
    seat_z = 0.24
    b.add_box_g("SeatSlideFrame", (0.38, 0.032, 0.40), (0.0, 1.005, seat_z), m["cast_iron"], parent=chassis, bevel=0.002)
    # 5-ring accordion rubber suspension boot + twin rear coil springs + tension knob
    for bi_ring in range(5):
        b.add_cyl_g(f"SeatSuspBellows_{bi_ring}", 0.135 if bi_ring % 2 == 0 else 0.115, 0.024, (0.0, 1.028 + bi_ring * 0.018, seat_z), m["tire_rubber"], verts=20, parent=chassis)
    for sx in (-1.0, 1.0):
        b.add_cyl_g(f"SeatCoilSpring_{int(sx)}", 0.026, 0.09, (sx * 0.12, 1.06, seat_z + 0.14), m["oiled_steel"], rot_deg=(12.0, 0.0, 0.0), verts=12, parent=chassis)
    b.add_cyl_g("SeatAdjustKnob", 0.030, 0.028, (0.0, 1.05, seat_z + 0.23), m["bakelite"], rot_deg=(90.0, 0.0, 0.0), verts=14, parent=chassis)
    b.add_sculpted_seat_cushion("SeatCushionErgonomic", (0.48, 0.115, 0.46), (0.0, 1.135, seat_z - 0.02), (0.0, 0.0, 0.0), m["leather_seat"], chassis, is_backrest=False)
    b.add_sculpted_seat_cushion("SeatBackrestErgonomic", (0.46, 0.48, 0.115), (0.0, 1.39, seat_z + 0.20), (-12.0, 0.0, 0.0), m["leather_seat"], chassis, is_backrest=True)
    b.add_swept_tube_g(
        "SeatBackrestFrameHoop",
        [(-0.22, 1.16, seat_z + 0.22), (-0.22, 1.62, seat_z + 0.29), (0.0, 1.64, seat_z + 0.29), (0.22, 1.62, seat_z + 0.29), (0.22, 1.16, seat_z + 0.22)],
        0.013, m["cast_iron"], sides=8, parent=chassis,
    )

    # Contoured Sloped Dash Console + Ignition Key + Directional Column Stalk + Exact Gauge Bezel Alignment
    b.add_box_g("DashConsolePod", (0.44, 0.22, 0.24), (0.0, 0.89, -0.46), m["olive_steel"], rot_deg=(36.0, 0.0, 0.0), parent=chassis, bevel=0.008, segments=2)
    b.add_box_g("DashCowlSideFlank_L", (0.04, 0.26, 0.20), (-0.21, 0.96, -0.45), m["cast_iron"], rot_deg=(42.0, 0.0, 0.0), parent=chassis, bevel=0.004)
    b.add_box_g("DashCowlSideFlank_R", (0.04, 0.26, 0.20), (0.21, 0.96, -0.45), m["cast_iron"], rot_deg=(42.0, 0.0, 0.0), parent=chassis, bevel=0.004)
    b.add_box_g("DashGaugePod", (0.40, 0.10, 0.16), (0.0, 1.065, -0.435), m["olive_steel"], rot_deg=(48.0, 0.0, 0.0), parent=chassis, bevel=0.006)
    b.add_box_g("DashGaugeFacePlate", (0.37, 0.016, 0.12), (0.0, 1.1038, -0.3919), m["bakelite"], rot_deg=(48.0, 0.0, 0.0), parent=chassis, bevel=0.002)
    for gx_g in (-0.115, 0.0, 0.115):
        b.add_cyl_g(f"DashGaugeBezel_{int(gx_g*100)}", 0.044, 0.018, (gx_g, 1.1118, -0.3830), m["oiled_steel"], rot_deg=(48.0, 0.0, 0.0), verts=22, parent=chassis)
    # Brass ignition switch & key + diesel fuel-cutoff stop pull-knob on lower dash
    b.add_cyl_g("IgnitionBarrel", 0.016, 0.024, (0.14, 1.00, -0.38), m["brass"], rot_deg=(42.0, 0.0, 0.0), verts=14, parent=chassis)
    b.add_box_g("IgnitionKeyBlade", (0.005, 0.026, 0.018), (0.14, 1.018, -0.365), m["oiled_steel"], rot_deg=(42.0, 25.0, 0.0), parent=chassis, bevel=0.001)
    b.add_cyl_g("FuelStopKnob", 0.014, 0.022, (-0.14, 0.99, -0.37), m["tail_red"], rot_deg=(42.0, 0.0, 0.0), verts=14, parent=chassis)

    b.add_cyl_g("SteeringColumnTube", 0.036, 0.46, (0.0, 1.079, -0.335), m["olive_steel"], rot_deg=(30.0, 0.0, 0.0), verts=18, parent=chassis)
    b.add_cyl_g("SteeringColumnBoot", 0.056, 0.10, (0.0, 0.88, -0.45), m["tire_rubber"], rot_deg=(30.0, 0.0, 0.0), verts=16, parent=chassis)
    b.add_swept_tube_g("ColumnShiftStalk", [(-0.03, 1.22, -0.25), (-0.16, 1.24, -0.24), (-0.21, 1.25, -0.22)], 0.007, m["chrome_rod"], sides=8, parent=chassis)
    b.add_cyl_g("ColumnShiftKnob", 0.016, 0.026, (-0.215, 1.25, -0.218), m["bakelite"], rot_deg=(0.0, 0.0, 75.0), verts=14, parent=chassis)

    # SteeringWheel pivot at top of column
    steer_pivot = b.make_pivot("SteeringWheel", (0.0, 1.28, -0.220), parent=chassis, rot_deg=(30.0, 0.0, 0.0))
    b.add_torus_g("SteeringWheelRim", 0.185, 0.019, (0.0, 0.0, 0.0), m["bakelite"], maj_segs=32, min_segs=10, parent=steer_pivot)
    b.add_cyl_g("SteeringHub", 0.048, 0.042, (0.0, 0.0, 0.0), m["bakelite"], verts=20, parent=steer_pivot)
    b.add_cyl_g("SteeringHornCap", 0.032, 0.018, (0.0, 0.025, 0.0), m["brass"], verts=18, parent=steer_pivot)
    for sp_deg in (90.0, 210.0, 330.0):
        ang = math.radians(sp_deg)
        b.add_box_g(f"SteeringSpoke_{int(sp_deg)}", (0.022, 0.012, 0.165), (math.cos(ang) * 0.09, -0.008, math.sin(ang) * 0.09), m["oiled_steel"], rot_deg=(0.0, 90.0 - sp_deg, 0.0), parent=steer_pivot, bevel=0.001)
    b.add_cyl_g("SteeringSpinnerKnob", 0.020, 0.044, (0.13, 0.034, 0.13), m["bakelite"], verts=14, parent=steer_pivot)

    # Floor Foot Pedals
    for px_p, pw_p, pname in ((-0.16, 0.075, "Clutch"), (-0.03, 0.095, "Brake"), (0.12, 0.058, "Throttle")):
        b.add_box_g(f"PedalArm_{pname}", (0.018, 0.16, 0.018), (px_p, 0.56, -0.49), m["cast_iron"], rot_deg=(-38.0, 0.0, 0.0), parent=chassis, bevel=0.001)
        b.add_box_g(f"PedalPad_{pname}", (pw_p, 0.020, 0.095), (px_p, 0.62, -0.46), m["tire_rubber"], rot_deg=(48.0, 0.0, 0.0), parent=chassis, bevel=0.002)

    # Right-Side Hydraulic Spool Valve Manifold + Braided Hoses + Twin Levers (LeverLiftPivot, LeverTiltPivot)
    b.add_box_g("HydControlValveBox", (0.18, 0.15, 0.24), (0.20, 0.955, -0.30), m["olive_steel"], parent=chassis, bevel=0.005)
    b.add_box_g("HydSpoolBlock", (0.13, 0.09, 0.16), (0.20, 0.87, -0.30), m["cast_iron"], parent=chassis, bevel=0.003)
    for hi, hx_h in enumerate((0.155, 0.185, 0.215, 0.245)):
        b.add_cyl_g(f"HydFitting_{hi}", 0.013, 0.035, (hx_h, 0.84, -0.39), m["brass"], rot_deg=(90.0, 0.0, 0.0), verts=8, parent=chassis)
        b.add_swept_tube_g(
            f"HydValveSupplyHose_{hi}",
            [(hx_h, 0.84, -0.41), (hx_h, 0.72, -0.52), (hx_h * 0.95, 0.52, -0.54), (hx_h * 0.90, 0.44, -0.48)],
            0.010, m["tire_rubber"], sides=8, parent=chassis,
        )
    for lx_l, lname in ((0.165, "LeverLiftPivot"), (0.235, "LeverTiltPivot")):
        b.add_cone_g(f"{lname}_Boot", 0.028, 0.016, 0.058, (lx_l, 1.055, -0.30), m["tire_rubber"], verts=14, parent=chassis)
        lpiv = b.make_pivot(lname, (lx_l, 1.05, -0.30), parent=chassis)
        b.add_swept_tube_g(f"{lname}_Shaft", [(0.0, 0.0, 0.0), (0.0, 0.12, 0.01), (0.0, 0.23, 0.025)], 0.009, m["chrome_rod"], sides=10, parent=lpiv)
        b.add_cyl_g(f"{lname}_Knob", 0.021, 0.052, (0.0, 0.245, 0.028), m["bakelite"], rot_deg=(12.0, 0.0, 0.0), verts=16, parent=lpiv)

    # Left-Side Parking Handbrake Lever (HandbrakePivot)
    b.add_box_g("HandbrakeQuadrant", (0.034, 0.085, 0.15), (-0.25, 0.98, 0.02), m["cast_iron"], parent=chassis, bevel=0.003)
    hb_piv = b.make_pivot("HandbrakePivot", (-0.25, 0.98, 0.02), parent=chassis)
    b.add_cyl_g("HandbrakeShaft", 0.010, 0.26, (0.0, 0.13, 0.0), m["oiled_steel"], verts=12, parent=hb_piv)
    b.add_cyl_g("HandbrakeGrip", 0.019, 0.098, (0.0, 0.26, 0.0), m["bakelite"], verts=14, parent=hb_piv)
    b.add_cyl_g("HandbrakeReleaseButton", 0.010, 0.018, (0.0, 0.315, 0.0), m["chrome_rod"], verts=12, parent=hb_piv)

    # 7. 4 Heavy Pneumatic Chevron Wheels (Larger Front Drive Tires r=0.395, Smaller Rear Steer Tires r=0.305)
    wheel_specs = [
        ("Wheel_FL", "WheelSpin_FL", (-0.59, 0.395, -0.78), 0.395, 0.24, True, -1.0),
        ("Wheel_FR", "WheelSpin_FR", (0.59, 0.395, -0.78), 0.395, 0.24, True, 1.0),
        ("Wheel_RL_Steer", "WheelSpin_RL", (-0.53, 0.305, 0.92), 0.305, 0.19, False, -1.0),
        ("Wheel_RR_Steer", "WheelSpin_RR", (0.53, 0.305, 0.92), 0.305, 0.19, False, 1.0),
    ]
    for piv_name, spin_name, wpos, wrad, wwid, is_fr, s_sign in wheel_specs:
        wp = b.make_pivot(piv_name, wpos, parent=chassis)
        ws = b.make_pivot(spin_name, (0.0, 0.0, 0.0), parent=wp)
        build_wheel_assembly(b, m, wp, ws, wrad, wwid, is_fr, s_sign)

    # 8. Wide-View Duplex Lifting Mast ("Свободный обзор"), Twin Outboard Cylinders, Clear Center Sight Window & High-Vis Forks
    mast_outer = b.make_pivot("MastOuterPivot", (0.0, 0.36, -0.96), parent=chassis)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"MastOuterWeb_{stag}", (0.030, 1.88, 0.140), (sx * 0.415, 0.90, -0.04), m["olive_steel"], parent=mast_outer, bevel=0.0025)
        b.add_box_g(f"MastOuterFlangeF_{stag}", (0.078, 1.88, 0.024), (sx * 0.390, 0.90, -0.102), m["oiled_steel"], parent=mast_outer, bevel=0.002)
        b.add_box_g(f"MastOuterFlangeB_{stag}", (0.078, 1.88, 0.024), (sx * 0.390, 0.90, 0.022), m["olive_steel"], parent=mast_outer, bevel=0.002)
        b.add_box_g(f"MastTiltLug_{stag}", (0.065, 0.15, 0.11), (sx * 0.43, 0.58, 0.02), m["cast_iron"], parent=mast_outer, bevel=0.003)
        b.add_cyl_g(f"MastTiltLugPin_{stag}", 0.022, 0.095, (sx * 0.43, 0.58, 0.02), m["brass"], rot_deg=(0.0, 0.0, 90.0), verts=14, parent=mast_outer)
        # Twin outboard hydraulic lift cylinders tucked behind mast channels (clear central sight window X in [-0.295, +0.295])
        b.add_cyl_g(f"LiftCylBarrel_{stag}", 0.036, 1.56, (sx * 0.345, 0.79, 0.026), m["olive_steel"], verts=22, parent=mast_outer)
        b.add_cyl_g(f"LiftCylGlandNut_{stag}", 0.041, 0.048, (sx * 0.345, 1.57, 0.026), m["brass"], verts=18, parent=mast_outer)
        b.add_box_g(f"LiftCylBaseFoot_{stag}", (0.074, 0.055, 0.084), (sx * 0.345, 0.02, 0.026), m["cast_iron"], parent=mast_outer, bevel=0.002)
        b.add_box_g(f"LiftCylClamp_{stag}", (0.088, 0.040, 0.076), (sx * 0.376, 1.48, 0.026), m["cast_iron"], parent=mast_outer, bevel=0.002)
        # Outboard hydraulic hose sheaves & routed lines along outer mast webs
        b.add_cyl_g(f"MastHosePulley_{stag}", 0.040, 0.022, (sx * 0.432, 1.66, -0.03), m["brass"], rot_deg=(0.0, 0.0, 90.0), verts=18, parent=mast_outer)
        b.add_swept_tube_g(
            f"MastHydHose_{stag}",
            [(sx * 0.432, 0.06, 0.01), (sx * 0.432, 0.85, 0.01), (sx * 0.432, 1.66, -0.03), (sx * 0.39, 1.64, 0.00), (sx * 0.355, 1.54, 0.02)],
            0.012, m["tire_rubber"], sides=8, parent=mast_outer,
        )
    b.add_box_g("MastOuterCrossTie_Bot", (0.80, 0.095, 0.055), (0.0, -0.02, 0.015), m["olive_steel"], parent=mast_outer, bevel=0.003)
    b.add_box_g("MastOuterCrossTie_Top", (0.82, 0.080, 0.052), (0.0, 1.80, 0.015), m["olive_steel"], parent=mast_outer, bevel=0.003)
    b.add_cyl_g("MastHydEqualizerPipe", 0.012, 0.68, (0.0, 0.04, 0.046), m["oiled_steel"], rot_deg=(0.0, 0.0, 90.0), verts=14, parent=mast_outer)

    mast_inner = b.make_pivot("MastInnerStage", (0.0, 0.0, 0.0), parent=mast_outer)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"MastInnerRail_{stag}", (0.036, 1.80, 0.096), (sx * 0.352, 0.92, -0.045), m["oiled_steel"], parent=mast_inner, bevel=0.002)
        b.add_box_g(f"MastRollerGuide_{stag}", (0.048, 0.085, 0.085), (sx * 0.368, 0.10, -0.045), m["cast_iron"], parent=mast_inner, bevel=0.002)
        b.add_cyl_g(f"LiftPistonRod_{stag}", 0.022, 1.54, (sx * 0.345, 1.00, 0.026), m["chrome_rod"], verts=18, parent=mast_inner)
        b.add_cyl_g(f"ChainSheave_{stag}", 0.054, 0.034, (sx * 0.318, 1.79, -0.045), m["cast_iron"], rot_deg=(0.0, 0.0, 90.0), verts=22, parent=mast_inner)
        b.add_cyl_g(f"ChainSheavePin_{stag}", 0.018, 0.062, (sx * 0.318, 1.79, -0.045), m["brass"], rot_deg=(0.0, 0.0, 90.0), verts=14, parent=mast_inner)
        # Articulated multi-link leaf hoist chain runs tucked cleanly behind inner rails (X = +/-0.318)
        for ci in range(13):
            cy_l = 0.26 + ci * 0.12
            w_l = 0.024 if ci % 2 == 0 else 0.018
            b.add_box_g(f"HoistChainLinkR_{stag}_{ci}", (w_l, 0.112, 0.018), (sx * 0.318, cy_l, 0.014), m["cast_iron"], parent=mast_inner, bevel=0.001)
            b.add_box_g(f"HoistChainLinkF_{stag}_{ci}", (w_l, 0.112, 0.018), (sx * 0.318, cy_l + 0.04, -0.098), m["cast_iron"], parent=mast_inner, bevel=0.001)
    b.add_box_g("MastInnerTopCrossHead", (0.70, 0.072, 0.095), (0.0, 1.80, -0.035), m["cast_iron"], parent=mast_inner, bevel=0.003)

    carriage = b.make_pivot("ForkCarriage", (0.0, -0.325, 0.0), parent=mast_outer)
    b.add_box_g("CarriageBarUpper", (1.44, 0.074, 0.054), (0.0, 0.43, -0.145), m["cast_iron"], parent=carriage, bevel=0.003)
    b.add_box_g("CarriageBarLower", (1.44, 0.095, 0.055), (0.0, 0.10, -0.145), m["cast_iron"], parent=carriage, bevel=0.003)
    # Compact Carriage-Mounted Caged Fork Work Lamp (illuminates fork tips without obstructing X = +/-0.30 sightlines)
    b.add_box_g("CarriageLampBracket", (0.055, 0.042, 0.045), (0.0, 0.43, -0.172), m["cast_iron"], parent=carriage, bevel=0.002)
    b.add_cyl_g("CarriageLampCan", 0.046, 0.062, (0.0, 0.425, -0.205), m["cast_iron"], rot_deg=(68.0, 0.0, 0.0), verts=18, parent=carriage)
    b.add_cyl_g("CarriageLampLens", 0.038, 0.012, (0.0, 0.413, -0.236), m["headlight_lens"], rot_deg=(68.0, 0.0, 0.0), verts=18, parent=carriage)
    for gi in (-0.018, 0.018):
        b.add_box_g(f"CarriageLampGuard_{int(gi*1000)}", (0.088, 0.007, 0.007), (0.0, 0.408 + gi * 0.55, -0.244), m["oiled_steel"], rot_deg=(68.0, 0.0, 0.0), parent=carriage, bevel=0.0)
    # Center side-shift hydraulic actuator cylinder mounted behind carriage plate
    b.add_cyl_g("SideShiftCylBarrel", 0.028, 0.44, (0.0, 0.27, -0.105), m["olive_steel"], rot_deg=(0.0, 0.0, 90.0), verts=16, parent=carriage)
    b.add_cyl_g("SideShiftCylRod", 0.018, 0.62, (0.0, 0.27, -0.105), m["chrome_rod"], rot_deg=(0.0, 0.0, 90.0), verts=14, parent=carriage)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"CarriageSidePlate_{stag}", (0.062, 0.42, 0.072), (sx * 0.35, 0.27, -0.125), m["olive_steel"], parent=carriage, bevel=0.002)
        b.add_cyl_g(f"CarriageRoller_{stag}", 0.042, 0.040, (sx * 0.35, 0.27, -0.065), m["oiled_steel"], rot_deg=(0.0, 0.0, 90.0), verts=16, parent=carriage)

    backrest = b.make_pivot("BackrestGuard", (0.0, 0.0, 0.0), parent=carriage)
    b.add_box_g("BackrestTopRail", (1.44, 0.034, 0.030), (0.0, 0.86, -0.158), m["cast_iron"], parent=backrest, bevel=0.003)
    for sx in (-1.0, 1.0):
        stag = "L" if sx < 0.0 else "R"
        b.add_box_g(f"BackrestSideMid_{stag}", (0.24, 0.028, 0.026), (sx * 0.54, 0.64, -0.158), m["cast_iron"], parent=backrest, bevel=0.002)
    for bi, bx_r in enumerate((-0.66, -0.42, 0.42, 0.66)):
        b.add_box_g(f"BackrestVertBar_{bi}", (0.028, 0.76, 0.028), (bx_r, 0.48, -0.158), m["cast_iron"], parent=backrest, bevel=0.002)

    for fx, fname in ((-0.65, "ForkLeft"), (0.65, "ForkRight")):
        f_piv = b.make_pivot(fname, (0.0, 0.0, 0.0), parent=carriage)
        b.add_forged_tine(f"{fname}_ForgedTine", fx, m["fork_steel"], m["fork_tip_hazard"], f_piv)
        b.add_box_g(f"{fname}_LockPinHook", (0.145, 0.055, 0.045), (fx, 0.485, -0.175), m["cast_iron"], parent=f_piv, bevel=0.002)
        b.add_box_g(f"{fname}_HeelSightStripe", (0.138, 0.036, 0.056), (fx, 0.482, -0.196), m["fork_tip_hazard"], parent=f_piv, bevel=0.002)
        b.add_cyl_g(f"{fname}_IndexLatchPin", 0.014, 0.075, (fx, 0.52, -0.175), m["brass"], verts=12, parent=f_piv)

    res = b.finalize_and_export(OUT_GLB, cube_size=0.85)
    print(f"[FORGE-BALKANCAR] DONE -> {OUT_GLB} | {res}")


if __name__ == "__main__":
    build_balkancar_dv1792()
