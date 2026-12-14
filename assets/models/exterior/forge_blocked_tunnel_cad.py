"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Blocked Mountain Tunnel Portal (ТОННЕЛЬ №4).

Generates a >= 135-part beveled, WeightedNormal, TriangulateNgons-verified GLB:
  assets/models/exterior/soviet_blocked_tunnel_portal.glb

Coordinate space (Godot local):
  - Tunnel bore enters the western mountain ridge toward -X; portal face sits at X = +6.0 facing +X East.
  - Roadway centerline is Z = 0.0, grade elevation Y = 0.0.
  - Granite rockslide chokes the bore at X = +7.4..-9.8, bordered by FBS concrete Jersey barriers,
    red/white saw-horse roadblocks, flickering amber beacons, and an illuminated parody billboard stand.

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_blocked_tunnel_cad.py
"""

import math
import os
import random
import sys
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def tunnel_mats(b: CADBuilder) -> dict:
    return {
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.25, 0.25, 1.0), metallic=0.0, roughness=0.92),
        "precast_concrete": b.make_mat("precast_concrete", (0.39, 0.41, 0.39, 1.0), metallic=0.0, roughness=0.88),
        "forged_steel": b.make_mat("forged_steel", (0.16, 0.18, 0.19, 1.0), metallic=0.84, roughness=0.44),
        "rusted_iron": b.make_mat("rusted_iron", (0.34, 0.20, 0.14, 1.0), metallic=0.68, roughness=0.72),
        "cast_iron": b.make_mat("cast_iron", (0.11, 0.12, 0.13, 1.0), metallic=0.76, roughness=0.58),
        "enamel_olive": b.make_mat("enamel_olive", (0.17, 0.26, 0.20, 1.0), metallic=0.22, roughness=0.54),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.82, 0.56, 0.10, 1.0), metallic=0.14, roughness=0.44),
        "alarm_red": b.make_mat("alarm_red", (0.64, 0.14, 0.11, 1.0), metallic=0.24, roughness=0.46),
        "brass": b.make_mat("brass", (0.72, 0.56, 0.24, 1.0), metallic=0.86, roughness=0.32),
        "porcelain_white": b.make_mat("porcelain_white", (0.78, 0.78, 0.74, 1.0), metallic=0.04, roughness=0.46),
        "plaque_pad": b.make_mat("plaque_pad", (0.07, 0.09, 0.08, 1.0), metallic=0.16, roughness=0.72),
        "granite_rock": b.make_mat("granite_rock", (0.21, 0.22, 0.24, 1.0), metallic=0.02, roughness=0.94),
        "snow_cap": b.make_mat("snow_cap", (0.76, 0.82, 0.90, 1.0), metallic=0.0, roughness=0.82),
        "glass_window": b.make_mat("glass_window", (0.72, 0.52, 0.18, 1.0), metallic=0.06, roughness=0.18, alpha=0.55),
        "lamp_lens": b.make_mat(
            "lamp_lens", (1.0, 0.74, 0.26, 1.0), metallic=0.05, roughness=0.18,
            emission=(1.0, 0.62, 0.16, 1.0), emission_strength=1.40
        ),
    }


def add_faceted_rock(b: CADBuilder, name: str, radii: tuple, loc: tuple, mat, seed: int, rot=(0.0, 0.0, 0.0)):
    rng = random.Random(seed)
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    rx, ry, rz = radii[0], radii[2], radii[1]  # Godot (X, Y, Z) -> Blender (X, -Z, Y)
    planes = [
        (Vector((rng.uniform(-1.0, 1.0), rng.uniform(-1.0, 1.0), rng.uniform(0.15, 1.0))).normalized(), rng.uniform(0.68, 0.94))
        for _ in range(5)
    ]
    for v in bm.verts:
        p = v.co.copy()
        n = 1.0 + 0.18 * math.sin(p.x * 3.7 + seed) * math.cos(p.y * 4.1 - seed) + 0.14 * rng.uniform(-1.0, 1.0)
        p *= n
        for pn, pd in planes:
            d = p.dot(pn)
            if d > pd:
                p -= pn * (d - pd) * 0.78
        if p.z < -0.55:
            p.z = -0.55
        v.co = Vector((p.x * rx, p.y * ry, p.z * rz))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.008, segments=1)


def add_soviet_star(b: CADBuilder, name: str, outer_r: float, inner_r: float, depth: float, loc: tuple, mat):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    front_v = []
    back_v = []
    hx = depth * 0.5
    for i in range(10):
        ang = math.radians(90.0 - i * 36.0)
        r = outer_r if (i % 2 == 0) else inner_r
        # Facing +X in Godot -> points spread in Godot Y (up) and Z
        gy = math.sin(ang) * r
        gz = math.cos(ang) * r
        front_v.append(bm.verts.new(g2b(hx, gy, gz)))
        back_v.append(bm.verts.new(g2b(-hx, gy, gz)))
    cf = bm.verts.new(g2b(hx, 0.0, 0.0))
    cb = bm.verts.new(g2b(-hx, 0.0, 0.0))
    for i in range(10):
        ni = (i + 1) % 10
        bm.faces.new((cf, front_v[i], front_v[ni]))
        bm.faces.new((cb, back_v[ni], back_v[i]))
        bm.faces.new((front_v[i], back_v[i], back_v[ni], front_v[ni]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.004, segments=1)


def build_blocked_tunnel_portal(out_path: str) -> int:
    b = CADBuilder("SovietBlockedTunnelPortal")
    m = tunnel_mats(b)

    # 1. Portal Piers, Stepped Retaining Wing-Walls, Cornice & Parapet (Headwall face at X = +6.0)
    # Left & Right main portal piers framing 11.2m roadway opening (Z = +/-5.6..+/-8.4)
    for sz in [-1.0, 1.0]:
        tag = "N" if sz < 0 else "S"
        z_pier = sz * 7.00
        b.add_box(f"PortalPierPlinth_{tag}", (3.40, 1.15, 3.10), g2b(5.00, 0.575, z_pier), m["concrete_dark"], bevel=0.020)
        b.add_box(f"PortalPierShaft_{tag}", (2.90, 5.40, 2.80), g2b(4.85, 3.85, z_pier), m["precast_concrete"], bevel=0.020)
        b.add_box(f"PortalPierButtress_{tag}", (0.85, 6.20, 1.60), g2b(6.18, 3.10, sz * 6.95), m["precast_concrete"], bevel=0.018)
        b.add_box(f"PortalPierCap_{tag}", (1.15, 0.42, 2.05), g2b(6.18, 6.38, sz * 6.95), m["concrete_dark"], bevel=0.015)

        # Flared concrete retaining wing-walls extending East from X=+6.0 to X=+11.6 at Z=+/-8.4..+/-12.2
        b.add_box(f"WingWallMain_{tag}", (6.20, 5.20, 1.35), g2b(8.75, 2.60, sz * 9.55), m["precast_concrete"], rot=rot_g2b(0.0, sz * -24.0, 0.0), bevel=0.020)
        b.add_box(f"WingWallFoot_{tag}", (6.50, 0.75, 1.75), g2b(8.75, 0.375, sz * 9.55), m["concrete_dark"], rot=rot_g2b(0.0, sz * -24.0, 0.0), bevel=0.016)
        b.add_box(f"WingWallCoping_{tag}", (6.40, 0.34, 1.56), g2b(8.75, 5.28, sz * 9.55), m["concrete_dark"], rot=rot_g2b(0.0, sz * -24.0, 0.0), bevel=0.012)
        b.add_box(f"WingWallSnow_{tag}", (5.80, 0.24, 1.30), g2b(8.75, 5.52, sz * 9.55), m["snow_cap"], rot=rot_g2b(0.0, sz * -24.0, 0.0), bevel=0.025)
        for ri in range(3):
            rx = 7.1 + ri * 1.85
            rz = sz * (8.80 + ri * 0.82)
            b.add_box(f"WingRib_{tag}_{ri}", (0.36, 4.90, 0.42), g2b(rx, 2.45, rz), m["concrete_dark"], rot=rot_g2b(0.0, sz * -24.0, 0.0), bevel=0.008)
            b.add_cyl(f"WeepPipe_{tag}_{ri}", 0.065, 0.42, g2b(rx + 0.15, 0.78, rz - sz * 0.65), m["rusted_iron"], rot=rot_g2b(90.0, 0.0, 0.0), verts=10)

    # Overhead Arched Portal Lintel & Soviet Parapet Crown (Y = 6.2..9.6)
    b.add_box("PortalHeaderCore", (3.20, 2.75, 17.20), g2b(4.85, 7.85, 0.0), m["precast_concrete"], bevel=0.020)
    b.add_box("PortalUpperCornice", (1.60, 0.48, 17.80), g2b(5.95, 9.35, 0.0), m["concrete_dark"], bevel=0.015)
    b.add_box("PortalTopSnowDrift", (2.80, 0.36, 17.20), g2b(4.95, 9.68, 0.0), m["snow_cap"], bevel=0.030)
    # Recessed decorative horizontal relief bands + flanking vertical pilaster ribs
    for rz_p in [-7.1, -5.2, 5.2, 7.1]:
        b.add_box(f"HeaderRelief_{int(rz_p*10)}", (0.28, 2.10, 0.52), g2b(6.48, 7.90, rz_p), m["concrete_dark"], bevel=0.008)

    # Portal Frieze Signboard Frame & Dark Plaque Backing (mounted proud of HeaderCore X=6.45, front face X=6.60)
    b.add_box("PortalFriezeFrame", (0.14, 1.06, 7.45), g2b(6.50, 7.65, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("PortalFriezePlaque", (0.12, 0.92, 7.20), g2b(6.54, 7.65, 0.0), m["plaque_pad"], bevel=0.004)
    for bz in [-3.4, -1.8, 0.0, 1.8, 3.4]:
        b.add_hex_bolt(f"FriezeBoltTop_{int(bz*10)}", 0.03, 0.08, g2b(6.58, 8.12, bz), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0))
        b.add_hex_bolt(f"FriezeBoltBot_{int(bz*10)}", 0.03, 0.08, g2b(6.58, 7.18, bz), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0))

    # Soviet 5-Pointed Star Medallion Above Frieze (Y = 8.75)
    b.add_cyl("StarDiscPlate", 0.56, 0.14, g2b(6.50, 8.75, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=24, bevel=0.008)
    add_soviet_star(b, "PortalSovietStar", 0.48, 0.21, 0.12, g2b(6.58, 8.75, 0.0), m["alarm_red"])

    # 2. Arched Portal Opening Ring & Deep Dark Recessed Concrete Bore Vault (X = +6.0..-12.0)
    arch_r = 5.60
    arch_cy = 2.85
    arch_segs = 18
    for ai in range(arch_segs):
        t0 = math.pi * float(ai) / float(arch_segs)
        t1 = math.pi * float(ai + 1) / float(arch_segs)
        tm = 0.5 * (t0 + t1)
        seg_w = 2.0 * arch_r * math.sin(math.pi / (2.0 * arch_segs)) + 0.14
        az = -math.cos(tm) * arch_r
        ay = arch_cy + math.sin(tm) * (arch_r * 0.62)
        rot_x_deg = math.degrees(math.atan2(math.cos(tm) * (arch_r * 0.62), math.sin(tm) * arch_r))
        b.add_box(f"VaultArchLiner_{ai}", (18.20, 0.42, seg_w), g2b(-3.0, ay, az), m["concrete_dark"], rot=rot_g2b(rot_x_deg, 0.0, 0.0), bevel=0.010)
        if ai % 2 == 0:
            b.add_box(f"PortalVoussoir_{ai}", (0.62, 0.56, seg_w * 0.92), g2b(6.22, ay - 0.05, az), m["precast_concrete"], rot=rot_g2b(rot_x_deg, 0.0, 0.0), bevel=0.012)

    # Interior Tunnel Bore Floor Apron, Drainage Curbs, Arch Ribs & Dangling Infrastructure (X = +6.0..-12.0)
    b.add_box("TunnelFloorDeck", (18.40, 0.14, 11.40), g2b(-3.0, -0.04, 0.0), m["concrete_dark"], bevel=0.008)
    for sz in [-1.0, 1.0]:
        b.add_box(f"TunnelSideWall_{'N' if sz < 0 else 'S'}", (18.20, 3.00, 0.55), g2b(-3.0, 1.50, sz * 5.65), m["concrete_dark"], bevel=0.010)
        b.add_box(f"TunnelCurbWalk_{'N' if sz < 0 else 'S'}", (18.00, 0.28, 0.72), g2b(-3.0, 0.14, sz * 5.05), m["precast_concrete"], bevel=0.008)
        b.add_box(f"TunnelCableTray_{'N' if sz < 0 else 'S'}", (17.50, 0.14, 0.24), g2b(-3.0, 2.35, sz * 5.26), m["rusted_iron"], bevel=0.004)

    for rx in [4.2, 0.6, -3.0, -6.6, -10.2]:
        for sz in [-1.0, 1.0]:
            b.add_box(f"BoreRibCol_{int(rx*10)}_{int(sz)}", (0.44, 3.10, 0.36), g2b(rx, 1.55, sz * 5.38), m["precast_concrete"], bevel=0.008)

    # Twin Overhead Ventilation Jet Fan Pods + 3 Caged Interior Sodium Lamps (one crooked/dangling!)
    for fz in [-2.10, 2.10]:
        b.add_cyl(f"TunnelJetFanBody_{int(fz*10)}", 0.44, 2.10, g2b(1.80, 5.40, fz), m["enamel_olive"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        b.add_cyl(f"TunnelJetFanRingF_{int(fz*10)}", 0.48, 0.14, g2b(2.85, 5.40, fz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        b.add_box(f"TunnelJetFanStrut_{int(fz*10)}", (0.14, 0.65, 0.28), g2b(1.80, 5.95, fz), m["forged_steel"], bevel=0.004)
    for li, (lx, ly, lz, lrot) in enumerate([(4.6, 5.75, 0.0, (0, 0, 0)), (1.2, 5.65, 0.0, (12, 8, -18)), (-2.4, 5.75, 0.0, (0, 0, 0))]):
        b.add_box(f"TunnelLampBody_{li}", (0.85, 0.16, 0.32), g2b(lx, ly, lz), m["forged_steel"], rot=rot_g2b(*lrot), bevel=0.005)
        b.add_box(f"TunnelLampLens_{li}", (0.72, 0.09, 0.22), g2b(lx, ly - 0.07, lz), m["lamp_lens"], rot=rot_g2b(*lrot), bevel=0.003)

    # Dark Rock Back Seal at X = -11.5 (guarantees pitch-black seal behind rubble)
    b.add_box("TunnelDeepSealRock", (1.80, 7.60, 12.20), g2b(-11.40, 3.60, 0.0), m["granite_rock"], bevel=0.02)

    # 3. Massive Granite Rockslide & Twisted Steel Beam Debris Choking Tunnel Bore (X = -8.5..+8.0)
    boulder_specs = [
        # Core massive collapse boulders blocking full tunnel width & height
        ((2.6, 2.3, 2.8), (1.2, 1.4, -1.8), 101, (8, 22, -6)),
        ((2.9, 2.6, 3.1), (0.6, 1.8, 1.6), 102, (-12, -18, 10)),
        ((2.2, 1.9, 2.5), (2.8, 1.1, 0.2), 103, (14, 42, -12)),
        ((2.4, 2.2, 2.4), (-1.2, 2.9, -0.4), 104, (-18, 15, 8)),
        ((2.1, 1.8, 2.3), (2.2, 2.7, -2.5), 105, (6, -34, 15)),
        ((2.3, 2.0, 2.2), (2.1, 2.6, 2.6), 106, (-9, 55, -14)),
        ((1.8, 1.6, 2.0), (-0.8, 4.1, 0.6), 107, (16, 12, 20)),
        ((1.9, 1.5, 2.2), (1.0, 3.9, -1.5), 108, (-11, -48, 7)),
        # Mid spill apron boulders reaching X = +4.5..+7.6
        ((1.6, 1.25, 1.8), (4.3, 0.72, -2.4), 109, (9, 32, -8)),
        ((1.8, 1.35, 1.9), (4.6, 0.85, 0.4), 110, (-7, -26, 12)),
        ((1.7, 1.30, 1.7), (4.4, 0.78, 2.8), 111, (14, 65, -5)),
        ((1.4, 1.15, 1.5), (5.5, 0.65, -1.2), 112, (-15, 18, 9)),
        ((1.5, 1.20, 1.6), (5.6, 0.68, 1.5), 113, (8, -42, -11)),
        ((1.3, 0.95, 1.4), (6.4, 0.52, -3.1), 114, (11, 28, 6)),
        ((1.4, 1.00, 1.4), (6.5, 0.55, 0.1), 115, (-12, -14, 8)),
        ((1.2, 0.90, 1.3), (6.3, 0.48, 3.0), 116, (5, 74, -9)),
        ((1.1, 0.70, 1.2), (7.3, 0.36, -1.6), 117, (7, -22, 14)),
        ((1.1, 0.68, 1.1), (7.4, 0.34, 1.8), 118, (-9, 38, -7)),
        ((1.0, 0.62, 1.0), (7.8, 0.30, 0.2), 119, (12, 11, 4)),
        # Left & right corner talus anchoring rubble cleanly to portal piers
        ((1.7, 1.5, 1.8), (3.8, 1.05, -4.4), 120, (14, 19, -12)),
        ((1.7, 1.5, 1.8), (3.8, 1.05, 4.4), 121, (-16, -24, 11)),
    ]
    for bi, (rad, bloc, bseed, brot) in enumerate(boulder_specs):
        add_faceted_rock(b, f"RockslideBoulder_{bi}", rad, g2b(*bloc), m["granite_rock"], bseed, rot=rot_g2b(*brot))

    # Snow caps resting on the forwardmost rockslide boulders
    for si, (rad, sloc, sseed) in enumerate([
        ((1.1, 0.35, 1.2), (4.6, 1.46, 0.4), 201),
        ((0.95, 0.30, 1.1), (5.6, 1.26, 1.5), 202),
        ((0.90, 0.28, 1.0), (5.5, 1.22, -1.2), 203),
    ]):
        add_faceted_rock(b, f"RockslideSnowPatch_{si}", rad, g2b(*sloc), m["snow_cap"], sseed)

    # Shattered concrete lining slabs & twisted steel I-beams protruding from rubble
    b.add_box("FallenSlabA", (2.80, 0.32, 1.90), g2b(5.10, 1.42, -0.75), m["precast_concrete"], rot=rot_g2b(18.0, 14.0, -24.0), bevel=0.015)
    b.add_box("FallenSlabB", (2.40, 0.30, 1.70), g2b(4.80, 1.65, 2.05), m["concrete_dark"], rot=rot_g2b(-22.0, -18.0, -19.0), bevel=0.015)
    b.add_box("TwistedBeamA", (4.20, 0.18, 0.18), g2b(5.40, 1.75, -2.05), m["rusted_iron"], rot=rot_g2b(8.0, 21.0, -26.0), bevel=0.005)
    b.add_box("TwistedBeamB", (3.60, 0.16, 0.16), g2b(5.90, 1.28, 1.25), m["forged_steel"], rot=rot_g2b(-14.0, -15.0, -21.0), bevel=0.005)

    # 4. Precast FBS Concrete Jersey Barriers Across Mouth (X = +10.4..+11.2)
    barrier_specs = [
        (10.60, -3.90, 8.0),
        (11.15, -1.35, -3.0),
        (11.20, 1.35, 2.0),
        (10.55, 3.85, -11.0),
    ]
    for jbi, (jx, jz, jyaw) in enumerate(barrier_specs):
        b.add_box(f"JerseyBarrierBase_{jbi}", (0.66, 0.44, 2.35), g2b(jx, 0.22, jz), m["precast_concrete"], rot=rot_g2b(0.0, jyaw, 0.0), bevel=0.018)
        b.add_box(f"JerseyBarrierTop_{jbi}", (0.38, 0.62, 2.32), g2b(jx, 0.72, jz), m["precast_concrete"], rot=rot_g2b(0.0, jyaw, 0.0), bevel=0.016)
        b.add_box(f"JerseyBarrierHazard_{jbi}", (0.40, 0.18, 2.15), g2b(jx, 0.88, jz), m["hazard_yellow"], rot=rot_g2b(0.0, jyaw, 0.0), bevel=0.005)
        b.add_cyl(f"JerseyLiftHookN_{jbi}", 0.032, 0.16, g2b(jx, 1.06, jz - 0.75), m["rusted_iron"], verts=8)
        b.add_cyl(f"JerseyLiftHookS_{jbi}", 0.032, 0.16, g2b(jx, 1.06, jz + 0.75), m["rusted_iron"], verts=8)

    # Flush plaque pad mounted on center-north Jersey barrier (center at X=11.15, Y=0.68, Z=-1.35 rotated -3 deg -> front at local +0.22)
    b.add_box("BarrierStencilPlate", (0.08, 0.46, 1.92), g2b(11.38, 0.66, -1.35), m["plaque_pad"], rot=rot_g2b(0.0, -3.0, 0.0), bevel=0.005)

    # 5. Red/White Roadblock Saw-Horses & Flashing Amber Hazard Beacons (X = +12.3)
    for shi, (sx, sz, syaw) in enumerate([(12.25, -0.45, 4.0), (12.35, 2.65, -7.0)]):
        b.add_box(f"SawHorseRailTop_{shi}", (0.10, 0.24, 2.40), g2b(sx, 0.96, sz), m["alarm_red"], rot=rot_g2b(0.0, syaw, 0.0), bevel=0.006)
        b.add_box(f"SawHorseRailBot_{shi}", (0.09, 0.18, 2.40), g2b(sx, 0.56, sz), m["porcelain_white"], rot=rot_g2b(0.0, syaw, 0.0), bevel=0.006)
        for end_s in [-0.95, 0.95]:
            b.add_box(f"SawHorseLegF_{shi}_{int(end_s*10)}", (0.08, 1.15, 0.09), g2b(sx + 0.16, 0.54, sz + end_s), m["rusted_iron"], rot=rot_g2b(0.0, syaw, 14.0), bevel=0.004)
            b.add_box(f"SawHorseLegB_{shi}_{int(end_s*10)}", (0.08, 1.15, 0.09), g2b(sx - 0.16, 0.54, sz + end_s), m["rusted_iron"], rot=rot_g2b(0.0, syaw, -14.0), bevel=0.004)
        # Amber Beacon Pod mounted atop rail
        b.add_cyl(f"HazardBeaconBase_{shi}", 0.09, 0.14, g2b(sx, 1.15, sz), m["forged_steel"], verts=14)
        b.add_cyl(f"HazardBeaconDome_{shi}", 0.075, 0.16, g2b(sx, 1.29, sz), m["lamp_lens"], verts=16)

    # 6. Hero Parody Roadblock Billboard Stand (mounted cleanly at local X=+12.60, Z=-4.30, yaw=-18.0 deg!)
    # Driver approaching East->West along Z=0 clearly sees this illuminated 4.8m x 2.5m steel notice board!
    bx_pos = 12.60
    bz_pos = -4.30
    byaw_rad = math.radians(-18.0)

    def bboard_pt(lx: float, ly: float, lz: float) -> tuple:
        # Rotate around Godot +Y by byaw_rad: x' = lx*cos - lz*sin? Wait: in Godot rot_y(theta), +X -> (cos, 0, -sin), +Z -> (sin, 0, cos)
        cy = math.cos(byaw_rad)
        sy = math.sin(byaw_rad)
        gx = bx_pos + lx * cy + lz * sy
        gz = bz_pos - lx * sy + lz * cy
        return g2b(gx, ly, gz)

    b_rot = rot_g2b(0.0, -18.0, 0.0)
    # Twin H-beam steel legs, concrete footings & rear diagonal braces
    for pz_off in [-1.65, 1.65]:
        tag = "L" if pz_off < 0 else "R"
        b.add_box(f"ParodyPostFoot_{tag}", (0.48, 0.36, 0.48), bboard_pt(0.0, 0.18, pz_off), m["concrete_dark"], rot=b_rot, bevel=0.012)
        b.add_box(f"ParodyPostStem_{tag}", (0.16, 4.05, 0.16), bboard_pt(-0.08, 2.025, pz_off), m["rusted_iron"], rot=b_rot, bevel=0.006)
        b.add_box(f"ParodyPostBrace_{tag}", (1.35, 0.11, 0.11), bboard_pt(-0.62, 1.25, pz_off), m["forged_steel"], rot=rot_g2b(0.0, -18.0, 42.0), bevel=0.004)
    # Bolted Steel Board Frame, Matte Dark Enamel Face, Crimson Header Strip & Floodlight Goosenecks
    b.add_box("ParodyBoardSteelBack", (0.10, 2.52, 4.86), bboard_pt(0.02, 2.65, 0.0), m["forged_steel"], rot=b_rot, bevel=0.010)
    b.add_box("ParodyBoardEnamelFace", (0.06, 2.36, 4.68), bboard_pt(0.065, 2.65, 0.0), m["plaque_pad"], rot=b_rot, bevel=0.004)
    b.add_box("ParodyBoardRedHeader", (0.08, 0.34, 4.74), bboard_pt(0.075, 3.68, 0.0), m["alarm_red"], rot=b_rot, bevel=0.005)
    b.add_box("ParodyBoardYellowTrim", (0.09, 0.10, 4.74), bboard_pt(0.075, 1.48, 0.0), m["hazard_yellow"], rot=b_rot, bevel=0.004)
    for l_off in [-1.25, 1.25]:
        lt_tag = "L" if l_off < 0 else "R"
        b.add_box(f"ParodyLampArm_{lt_tag}", (0.88, 0.07, 0.07), bboard_pt(0.46, 4.08, l_off), m["rusted_iron"], rot=b_rot, bevel=0.003)
        b.add_box(f"ParodyLampHood_{lt_tag}", (0.38, 0.14, 0.44), bboard_pt(0.86, 4.02, l_off), m["enamel_olive"], rot=rot_g2b(0.0, -18.0, -28.0), bevel=0.005)
        b.add_box(f"ParodyLampLens_{lt_tag}", (0.30, 0.06, 0.34), bboard_pt(0.84, 3.96, l_off), m["lamp_lens"], rot=rot_g2b(0.0, -18.0, -28.0), bevel=0.002)

    res = b.finalize_and_export(out_path, "BlockedTunnelPortal", cube_size=1.0)
    print(f"[FORGE_TUNNEL] parts={b.part_count} verify={res}")
    assert b.part_count >= 135, f"Blocked tunnel part_count={b.part_count} < 135"
    return b.part_count


def main() -> None:
    out_glb = os.path.join(SCRIPT_DIR, "soviet_blocked_tunnel_portal.glb")
    build_blocked_tunnel_portal(out_glb)


if __name__ == "__main__":
    main()
