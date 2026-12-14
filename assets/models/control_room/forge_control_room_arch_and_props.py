"""Blender 5.3 Architectural & Organic Lived-In Forge: Floor 2 Control Room A ("BShU-4") (7 GLB Assemblies).

Exports SEVEN 90-130+ part 1984 Soviet architectural & organic/lived-in .glb assemblies
under res://assets/models/control_room/ (ZERO reactor control panels — those bays remain clean/reserved):
  1. bshu_monumental_arch_rib.glb         (6.40m brutalist concrete arch pilaster, steel haunch gussets, conduit & sconce collar)
  2. bshu_gantry_crane_and_hoist.glb      (11.2m yellow overhead maintenance bridge crane, festoon cables, chain hoist & hook)
  3. bshu_shift_briefing_table.glb        (2.6m oak/steel shift briefing table, brass samovar, mugs, Pravda sheets, binders, lamp)
  4. bshu_soviet_lounge_sofa.glb          (tufted leather 3-seat Soviet break-alcove sofa w/ walnut arms & draped wool throw)
  5. bshu_organic_fiddle_fig_planter.glb  (turned terrazzo & brass-banded planter w/ branching stems & 26 broad curved leaves)
  6. bshu_wall_telemetry_clock_board.glb  (non-interactive wall Shift Roster, Moscow analog/Nixie clock & acoustic louver board)
  7. bshu_reserved_bay_conduit_stub.glb   (subfloor conduit stub-up manifold w/ 6 swept armored hoses & brass blanking caps)
"""

import json
import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
SERVER_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "server_room"))
if SERVER_DIR not in sys.path:
    sys.path.insert(0, SERVER_DIR)

from forge_komrad_server_room_cad import CADBuilder, server_mats, g2b, rot_g2b

OUT_DIR = SCRIPT_DIR


def control_mats(b):
    m = server_mats(b)
    m["wood_walnut"] = b.make_mat("wood_walnut", (0.28, 0.17, 0.10, 1.0), metallic=0.04, roughness=0.46)
    m["wooden_panels"] = b.make_mat("wooden_panels", (0.36, 0.24, 0.14, 1.0), metallic=0.02, roughness=0.52)
    if "vinyl_brown" not in m:
        m["vinyl_brown"] = b.make_mat("vinyl_brown", (0.24, 0.13, 0.09, 1.0), metallic=0.02, roughness=0.58)
    m["terrazzo_stone"] = b.make_mat("terrazzo_stone", (0.58, 0.55, 0.49, 1.0), metallic=0.02, roughness=0.50)
    m["soil_dirt"] = b.make_mat("soil_dirt", (0.20, 0.14, 0.10, 1.0), metallic=0.0, roughness=0.95)
    m["plant_foliage"] = b.make_mat("plant_foliage", (0.14, 0.28, 0.14, 1.0), metallic=0.02, roughness=0.38)
    m["wool_cloth"] = b.make_mat("wool_cloth", (0.28, 0.12, 0.11, 1.0), metallic=0.0, roughness=0.88)
    m["brushed_concrete"] = b.make_mat("brushed_concrete", (0.34, 0.36, 0.34, 1.0), metallic=0.02, roughness=0.84)
    return m


def add_draped_blanket(b, name, loc, mat, rot=(0.0, 0.0, 0.0)):
    """Create a thick sculpted pleated wool blanket draped organically over a sofa backrest."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    nu = 18
    nv = 14
    thick = 0.012
    width = 0.64
    outer_g = []
    inner_g = []
    pts_zy = [
        (-0.22, 0.04), (-0.12, 0.08), (0.0, 0.095), (0.10, 0.06),
        (0.16, -0.06), (0.18, -0.24), (0.17, -0.44), (0.19, -0.60),
    ]
    # Resample smoothly across nv+1 steps
    for iv in range(nv + 1):
        v = iv / float(nv)
        f_idx = v * (len(pts_zy) - 1)
        i0 = min(len(pts_zy) - 2, int(f_idx))
        ft = f_idx - i0
        pz = pts_zy[i0][0] * (1.0 - ft) + pts_zy[i0 + 1][0] * ft
        py = pts_zy[i0][1] * (1.0 - ft) + pts_zy[i0 + 1][1] * ft
        row_o = []
        row_i = []
        for iu in range(nu + 1):
            u = iu / float(nu)
            px = (u - 0.5) * width
            pleat = (math.sin(u * math.pi * 6.0) * 0.012 + math.sin(u * math.pi * 11.0 + 0.5) * 0.005) * (0.25 + 0.75 * v)
            hem_wave = math.sin(u * math.pi * 5.0 + 0.3) * 0.014 * (v * v)
            bl_o = g2b(px, py - hem_wave + (pleat if v < 0.45 else 0.0), pz + (pleat if v >= 0.45 else 0.0))
            bl_i = g2b(px, py - hem_wave - thick, pz - thick * 0.7)
            row_o.append(bm.verts.new(Vector(bl_o)))
            row_i.append(bm.verts.new(Vector(bl_i)))
        outer_g.append(row_o)
        inner_g.append(row_i)
    for iv in range(nv):
        for iu in range(nu):
            bm.faces.new((outer_g[iv][iu], outer_g[iv + 1][iu], outer_g[iv + 1][iu + 1], outer_g[iv][iu + 1]))
            bm.faces.new((inner_g[iv][iu], inner_g[iv][iu + 1], inner_g[iv + 1][iu + 1], inner_g[iv + 1][iu]))
    for iu in range(nu):
        bm.faces.new((outer_g[0][iu], outer_g[0][iu + 1], inner_g[0][iu + 1], inner_g[0][iu]))
        bm.faces.new((outer_g[nv][iu], inner_g[nv][iu], inner_g[nv][iu + 1], outer_g[nv][iu + 1]))
    for iv in range(nv):
        bm.faces.new((outer_g[iv][0], inner_g[iv][0], inner_g[iv + 1][0], outer_g[iv + 1][0]))
        bm.faces.new((outer_g[iv][nu], outer_g[iv + 1][nu], inner_g[iv + 1][nu], inner_g[iv][nu]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.0)


def add_broad_fiddle_leaf(b, name, length, width, arch_drop, twist_deg, loc, mat, rot=(0.0, 0.0, 0.0)):
    """Create a broad wavy-edged fiddle-leaf fig blade with arched midrib & authored UVs."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()
    nu = 12
    nw = 6
    top_grid = []
    bot_grid = []
    twist_rad = math.radians(twist_deg)
    for iu in range(nu + 1):
        t = iu / float(nu)
        # Fiddle shape: narrow petiole neck, cinched waist at t=0.35, broad rounded paddle toward tip
        base_env = math.sin(math.pow(t, 0.58) * math.pi)
        fiddle_waist = 0.72 + 0.36 * math.sin(t * math.pi * 1.45 - 0.35)
        ripple = 1.0 + 0.07 * math.sin(t * math.pi * 6.0)
        half_w = 0.5 * width * max(0.12, base_env * fiddle_waist) * ripple
        z_arch = (t * 0.30 - (t * t) * 1.15) * arch_drop
        y_dist = t * length
        tw = t * twist_rad
        ct, st = math.cos(tw), math.sin(tw)
        row_t = []
        row_b = []
        for iw in range(nw + 1):
            s = (iw / float(nw)) * 2.0 - 1.0
            x_local = s * half_w
            wave_edge = math.sin(t * math.pi * 5.0) * 0.010 * (s * s)
            cup = (s * s) * 0.022 * base_env + wave_edge - (1.0 - min(1.0, abs(s) * 3.5)) * 0.005
            thick = max(0.0014, 0.0038 * (1.0 - 0.55 * abs(s)) * (1.0 - 0.45 * t))
            rx = x_local * ct - cup * st
            rz = x_local * st + cup * ct + z_arch
            row_t.append(bm.verts.new(Vector((rx, -y_dist, rz + thick * 0.5))))
            row_b.append(bm.verts.new(Vector((rx, -y_dist, rz - thick * 0.5))))
        top_grid.append(row_t)
        bot_grid.append(row_b)
    for iu in range(nu):
        for iw in range(nw):
            f1 = bm.faces.new((top_grid[iu][iw], top_grid[iu][iw + 1], top_grid[iu + 1][iw + 1], top_grid[iu + 1][iw]))
            f2 = bm.faces.new((bot_grid[iu][iw], bot_grid[iu + 1][iw], bot_grid[iu + 1][iw + 1], bot_grid[iu][iw + 1]))
            for l_i, lp in enumerate(f1.loops):
                u_v = (iw + (1 if l_i in (1, 2) else 0)) / float(nw)
                v_v = (iu + (1 if l_i in (2, 3) else 0)) / float(nu)
                lp[uv_layer].uv = (u_v, v_v)
            for l_i, lp in enumerate(f2.loops):
                u_v = (iw + (1 if l_i in (2, 3) else 0)) / float(nw)
                v_v = (iu + (1 if l_i in (1, 2) else 0)) / float(nu)
                lp[uv_layer].uv = (u_v, v_v)
    for iw in range(nw):
        bm.faces.new((top_grid[0][iw], bot_grid[0][iw], bot_grid[0][iw + 1], top_grid[0][iw + 1]))
        bm.faces.new((top_grid[nu][iw], top_grid[nu][iw + 1], bot_grid[nu][iw + 1], bot_grid[nu][iw]))
    for iu in range(nu):
        bm.faces.new((top_grid[iu][0], top_grid[iu + 1][0], bot_grid[iu + 1][0], bot_grid[iu][0]))
        bm.faces.new((top_grid[iu][nw], bot_grid[iu][nw], bot_grid[iu + 1][nw], top_grid[iu + 1][nw]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.0, preserve_uv=True)


# ==============================================================================
# 1. bshu_monumental_arch_rib.glb
#    6.40m Structural Brutalist Concrete Arch Pilaster w/ Haunch & Conduit Riser
#    Faces +Z into the room; back sits at Z = 0.0
# ==============================================================================
def build_monumental_arch_rib():
    b = CADBuilder("BShUMonumentalArchRib")
    m = control_mats(b)

    # Stepped cast-iron base plinth + anchor bolts (Y = 0..0.46m)
    b.add_box("BaseAnchorPlate", (0.96, 0.08, 0.72), g2b(0.0, 0.04, 0.36), m["cast_iron"], bevel=0.004)
    b.add_box("BaseConcreteFoot", (0.86, 0.38, 0.64), g2b(0.0, 0.27, 0.32), m["brushed_concrete"], bevel=0.006)
    for bx in (-0.42, -0.18, 0.18, 0.42):
        for bz in (0.06, 0.66):
            b.add_hex_bolt(f"FootBolt_{int(bx*100)}_{int(bz*100)}", 0.018, 0.032, g2b(bx, 0.09, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main 6.40m brutalist concrete shaft w/ chamfered flutes
    b.add_box("MainColumnCore", (0.76, 5.94, 0.56), g2b(0.0, 3.43, 0.28), m["brushed_concrete"], bevel=0.008)
    for sx in (-0.39, 0.39):
        b.add_box(f"ColumnEdgeAngle_{int(sx*100)}", (0.045, 5.90, 0.58), g2b(sx, 3.43, 0.29), m["forged_steel"], bevel=0.003)
    # Mid-height steel dado collar band (Y = 1.82m) + upper steel crane-corbel collar (Y = 4.65m)
    b.add_box("DadoCollarBand", (0.84, 0.16, 0.62), g2b(0.0, 1.82, 0.31), m["cast_iron"], bevel=0.004)
    b.add_box("UpperCorbelBand", (0.86, 0.22, 0.66), g2b(0.0, 4.65, 0.33), m["cast_iron"], bevel=0.004)
    for bi in range(12):
        bx = -0.36 + bi * 0.065
        b.add_hex_bolt(f"DadoRivet_{bi}", 0.009, 0.016, g2b(bx, 1.82, 0.625), m["brass"])
        b.add_hex_bolt(f"CorbelRivet_{bi}", 0.010, 0.018, g2b(bx, 4.65, 0.665), m["brass"])

    # Angled Concrete Arch Haunch & Riveted Steel Gusset Web (Y = 4.70..6.40, Z = 0.30..1.75)
    b.add_box("HaunchBraceConcrete", (0.64, 0.52, 2.05), g2b(0.0, 5.45, 0.92), m["brushed_concrete"], rot=rot_g2b(-42.0, 0.0, 0.0), bevel=0.008)
    b.add_box("HaunchTopCap", (0.76, 0.34, 1.85), g2b(0.0, 6.23, 0.925), m["brushed_concrete"], bevel=0.006)
    for sx in (-0.33, 0.33):
        b.add_box(f"HaunchGussetPlate_{int(sx*100)}", (0.024, 0.96, 1.12), g2b(sx, 5.75, 0.88), m["forged_steel"], bevel=0.002)
        for gi in range(6):
            ang = gi * 0.5
            b.add_hex_bolt(f"GussetBolt_{int(sx*100)}_{gi}", 0.011, 0.026, g2b(sx + (0.018 if sx > 0 else -0.018), 5.38 + (gi % 3) * 0.28, 0.58 + (gi // 3) * 0.42), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Crane Runway Steel Corbel Bracket at Y = 5.05m
    b.add_box("CraneCorbelBeam", (0.48, 0.28, 0.72), g2b(0.0, 5.05, 0.86), m["hazard_yellow"], bevel=0.004)
    b.add_box("CraneCorbelPad", (0.52, 0.06, 0.52), g2b(0.0, 5.22, 0.94), m["cast_iron"], bevel=0.003)

    # Vertical Armored Conduit Riser + Brass Junction Boxes + 8 U-Bolt Saddles
    for cx_off, rad, cmat in ((-0.26, 0.024, m["forged_steel"]), (-0.18, 0.020, m["copper_bus"]), (0.24, 0.028, m["cable_jacket"])):
        b.add_cyl(f"ColPipe_{int(cx_off*100)}", rad, 5.75, g2b(cx_off, 3.30, 0.59), cmat, verts=14)
    for sy_i in range(7):
        sy = 0.75 + sy_i * 0.82
        b.add_box(f"PipeSaddle_{sy_i}", (0.64, 0.045, 0.055), g2b(0.0, sy, 0.59), m["cast_iron"], bevel=0.002)
        b.add_hex_bolt(f"SaddleBoltL_{sy_i}", 0.008, 0.018, g2b(-0.31, sy, 0.62), m["brass"])
        b.add_hex_bolt(f"SaddleBoltR_{sy_i}", 0.008, 0.018, g2b(0.31, sy, 0.62), m["brass"])

    b.add_box("ColumnJunctionBox", (0.30, 0.38, 0.14), g2b(0.02, 1.48, 0.63), m["enamel_olive"], bevel=0.004)
    b.add_cyl("ColumnAmberPilot", 0.028, 0.065, g2b(0.02, 2.38, 0.61), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_torus("ColumnPilotCage", 0.036, 0.006, g2b(0.02, 2.38, 0.62), m["cast_iron"], major_segs=18, minor_segs=6)
    b.add_box("ColumnNumberPad", (0.34, 0.16, 0.022), g2b(0.0, 2.75, 0.575), m["cast_iron"], bevel=0.002)
    for rx in (-0.14, 0.14):
        for ry in (2.69, 2.81):
            b.add_hex_bolt(f"PadRivet_{int(rx*100)}_{int(ry*100)}", 0.006, 0.010, g2b(rx, ry, 0.588), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_monumental_arch_rib.glb"), "ArchRib", cube_size=0.60)


# ==============================================================================
# 2. bshu_gantry_crane_and_hoist.glb
#    11.2m Overhead Maintenance Bridge Crane Carriage (Y = 0.0 at runway top, hangs -1.35m)
# ==============================================================================
def build_gantry_crane_and_hoist():
    b = CADBuilder("BShUGantryCrane")
    m = control_mats(b)

    span_z = 11.20
    # Twin Yellow Box-Girder Bridge Beams spanning Z = -5.60..+5.60 at Y = -0.18m
    for bx in (-0.42, 0.42):
        b.add_box(f"BridgeGirderWeb_{int(bx*100)}", (0.24, 0.46, span_z), g2b(bx, -0.18, 0.0), m["hazard_yellow"], bevel=0.004)
        b.add_box(f"BridgeTopFlange_{int(bx*100)}", (0.32, 0.045, span_z + 0.06), g2b(bx, 0.06, 0.0), m["cast_iron"], bevel=0.002)
        b.add_box(f"BridgeBotFlange_{int(bx*100)}", (0.32, 0.045, span_z + 0.06), g2b(bx, -0.42, 0.0), m["cast_iron"], bevel=0.002)
        # Web stiffener ribs + rivets along the 11.2m span
        for wi in range(11):
            wz = -4.80 + wi * 0.96
            b.add_box(f"WebStiffener_{int(bx*100)}_{wi}", (0.28, 0.40, 0.036), g2b(bx, -0.18, wz), m["forged_steel"], bevel=0.002)
            b.add_hex_bolt(f"WebBolt_{int(bx*100)}_{wi}", 0.012, 0.30, g2b(bx, -0.18, wz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # End-Truck Bogies & Flanged Steel Runway Wheels at Z = -5.45 & +5.45
    for ez in (-5.45, 5.45):
        b.add_box(f"EndTruckBody_{int(ez*100)}", (1.85, 0.34, 0.36), g2b(0.0, -0.18, ez), m["cast_iron"], bevel=0.004)
        b.add_box(f"EndTruckBumper_{int(ez*100)}", (1.96, 0.16, 0.42), g2b(0.0, -0.18, ez), m["alarm_red"], bevel=0.003)
        for wx in (-0.72, 0.72):
            b.add_cyl(f"BogieWheel_{int(ez*100)}_{int(wx*100)}", 0.14, 0.09, g2b(wx, -0.02, ez), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
            b.add_cyl(f"BogieAxle_{int(ez*100)}_{int(wx*100)}", 0.045, 0.44, g2b(wx, -0.02, ez), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    # Central Motorized Chain Hoist Trolley & Hook Block (at Z = +0.85m)
    tz = 0.85
    b.add_box("HoistTrolleyFrame", (1.16, 0.38, 0.92), g2b(0.0, -0.58, tz), m["forged_steel"], bevel=0.005)
    b.add_cyl("HoistMotorDrum", 0.18, 0.56, g2b(-0.22, -0.68, tz), m["enamel_olive"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    for fi in range(8):
        b.add_cyl(f"HoistMotorFin_{fi}", 0.195, 0.016, g2b(-0.22, -0.68, tz - 0.20 + fi * 0.056), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_box("HoistContactorBox", (0.28, 0.34, 0.42), g2b(0.36, -0.62, tz), m["enamel_olive"], bevel=0.004)
    b.add_cyl("HoistBeaconDome", 0.048, 0.09, g2b(0.36, -0.39, tz), m["led_amber"], verts=16)

    # Twin wire hoist ropes + forged steel sheave block + curved hook
    for cx in (-0.08, 0.08):
        b.add_cyl(f"HoistWireRope_{int(cx*100)}", 0.014, 0.82, g2b(cx, -1.06, tz), m["forged_steel"], verts=10)
    b.add_box("HookSheaveBlock", (0.28, 0.24, 0.18), g2b(0.0, -1.48, tz), m["hazard_yellow"], bevel=0.005)
    b.add_cyl("HookSwivelPin", 0.036, 0.12, g2b(0.0, -1.62, tz), m["brass"], verts=16)
    b.add_swept_tube(
        "ForgedCraneHook",
        [
            g2b(0.0, -1.65, tz), g2b(0.04, -1.72, tz), g2b(0.07, -1.80, tz),
            g2b(0.02, -1.88, tz), g2b(-0.07, -1.86, tz), g2b(-0.09, -1.78, tz),
        ],
        [0.028, 0.034, 0.036, 0.032, 0.026, 0.018],
        m["cast_iron"],
        sides=12,
    )

    # Festooned Power Cable Loops hanging cleanly beneath North Girder
    for fli in range(6):
        z0 = -4.60 + fli * 0.90
        z1 = z0 + 0.90
        zm = (z0 + z1) * 0.5
        b.add_box(f"FestoonCarriage_{fli}", (0.06, 0.06, 0.08), g2b(0.60, -0.38, z0), m["brass"], bevel=0.002)
        b.add_swept_tube(
            f"FestoonLoop_{fli}",
            [g2b(0.60, -0.41, z0), g2b(0.60, -0.68, z0 + 0.22), g2b(0.60, -0.78, zm), g2b(0.60, -0.68, z1 - 0.22), g2b(0.60, -0.41, z1)],
            0.014,
            m["cable_jacket"],
            sides=10,
        )

    # Capacity Plaque Pad at center of crane bridge
    b.add_box("CranePlaquePad", (0.03, 0.28, 1.35), g2b(0.56, -0.18, 0.0), m["cast_iron"], bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_gantry_crane_and_hoist.glb"), "GantryCrane", cube_size=0.80)


# ==============================================================================
# 3. bshu_shift_briefing_table.glb
#    2.60m Soviet Oak & Steel Shift-Change Briefing Table w/ Samovar, Mugs & Papers
# ==============================================================================
def build_shift_briefing_table():
    b = CADBuilder("BShUShiftBriefingTable")
    m = control_mats(b)

    # Heavy tubular steel H-frame legs + walnut tabletop + lower logbook shelf (2.60 x 0.78 x 1.15)
    for lx in (-1.14, 1.14):
        for lz in (-0.46, 0.46):
            b.add_cyl(f"TableLeg_{int(lx*100)}_{int(lz*100)}", 0.030, 0.73, g2b(lx, 0.37, lz), m["cast_iron"], verts=16)
            b.add_cyl(f"TableBrassFoot_{int(lx*100)}_{int(lz*100)}", 0.038, 0.028, g2b(lx, 0.014, lz), m["brass"], verts=16)
        b.add_box(f"TableEndStretcher_{int(lx*100)}", (0.045, 0.045, 0.94), g2b(lx, 0.20, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("TableLongStretcher", (2.28, 0.045, 0.045), g2b(0.0, 0.20, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("TableLowerShelf", (2.18, 0.028, 0.78), g2b(0.0, 0.23, 0.0), m["wooden_panels"], bevel=0.003)
    b.add_box("TableApronFrame", (2.46, 0.075, 1.04), g2b(0.0, 0.70, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("TableWalnutTop", (2.60, 0.052, 1.16), g2b(0.0, 0.76, 0.0), m["wood_walnut"], bevel=0.005)
    for ri in range(16):
        rx = -1.16 + ri * 0.155
        b.add_hex_bolt(f"ApronBoltN_{ri}", 0.007, 0.012, g2b(rx, 0.70, -0.525), m["brass"])
        b.add_hex_bolt(f"ApronBoltS_{ri}", 0.007, 0.012, g2b(rx, 0.70, 0.525), m["brass"])

    # Brass Soviet Electric Samovar & Serving Tray (left-center)
    sx, sz = -0.68, -0.06
    b.add_cyl("SamovarTray", 0.22, 0.014, g2b(sx, 0.793, sz), m["brass"], verts=28)
    b.add_turned_lathe(
        "SamovarUrnBody",
        [
            (0.0, 0.80), (0.095, 0.80), (0.088, 0.85), (0.058, 0.88),
            (0.115, 0.98), (0.125, 1.10), (0.095, 1.20), (0.105, 1.24),
            (0.070, 1.27), (0.032, 1.29), (0.022, 1.33), (0.0, 1.34),
        ],
        g2b(sx, 0.0, sz),
        m["brass"],
        segs=28,
    )
    for hside in (-1.0, 1.0):
        b.add_swept_tube(
            f"SamovarHandle_{int(hside)}",
            [g2b(sx + hside * 0.11, 1.15, sz), g2b(sx + hside * 0.175, 1.12, sz), g2b(sx + hside * 0.165, 1.00, sz), g2b(sx + hside * 0.115, 0.96, sz)],
            0.010,
            m["bakelite"],
            sides=10,
        )
    b.add_cyl("SamovarSpout", 0.014, 0.085, g2b(sx, 0.93, sz + 0.135), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    b.add_cyl("SamovarTapKey", 0.012, 0.055, g2b(sx, 0.965, sz + 0.165), m["bakelite"], verts=10)

    # 4 Ceramic Soviet Tea Mugs & Glass-in-Podstakannik Holders
    mug_pos = [(-0.34, 0.24), (-0.16, -0.26), (0.36, 0.28), (0.78, -0.18)]
    for mi, (mx, mz) in enumerate(mug_pos):
        b.add_turned_lathe(f"TeaMug_{mi}", [(0.0, 0.786), (0.042, 0.786), (0.044, 0.888), (0.037, 0.888), (0.037, 0.805), (0.0, 0.805)], g2b(mx, 0.0, mz), m["ceramic_white"] if mi % 2 == 0 else m["brass"], segs=20)
        b.add_torus(f"MugEar_{mi}", 0.025, 0.0055, g2b(mx + 0.044, 0.838, mz), m["ceramic_white"] if mi % 2 == 0 else m["brass"], major_segs=14, minor_segs=6)

    # Open Broadsheet Pravda Newspapers & Shift Logbooks on Top + Lower Shelf Binders
    for pi, (px, pz, ry) in enumerate(((0.18, 0.04, 14.0), (0.62, 0.18, -18.0), (-0.28, -0.12, 6.0))):
        b.add_box(f"PravdaSheet_{pi}", (0.42, 0.008, 0.30), g2b(px, 0.790 + pi * 0.004, pz), m["aged_paper"], rot=rot_g2b(0.0, ry, 0.0), bevel=0.001)
    for bi in range(4):
        b.add_box(f"ShiftBinder_{bi}", (0.32, 0.042, 0.24), g2b(-0.82 + bi * 0.12, 0.27 + bi * 0.044, 0.06), m["alarm_red"] if bi % 2 == 0 else m["enamel_olive"], rot=rot_g2b(0.0, bi * 7.0 - 10.0, 0.0), bevel=0.002)
        b.add_box(f"ShiftBinderPages_{bi}", (0.30, 0.034, 0.22), g2b(-0.82 + bi * 0.12, 0.27 + bi * 0.044, 0.06), m["aged_paper"], rot=rot_g2b(0.0, bi * 7.0 - 10.0, 0.0), bevel=0.001)

    # Rolled Blueprint Tubes & Bakelite Ashtray
    for rti, (rtx, rtz, rty) in enumerate(((0.92, 0.05, 22.0), (0.96, 0.14, 18.0), (0.94, 0.09, 20.0))):
        yy = 0.818 if rti < 2 else 0.865
        b.add_cyl(f"BlueprintRoll_{rti}", 0.032, 0.62, g2b(rtx, yy, rtz), m["aged_paper"], rot=rot_g2b(90.0, rty, 0.0), verts=16)
        b.add_torus(f"BlueprintBand_{rti}", 0.033, 0.004, g2b(rtx, yy, rtz), m["alarm_red"], rot=rot_g2b(0.0, rty, 0.0), major_segs=16, minor_segs=6)
    b.add_turned_lathe("BriefingAshtray", [(0.0, 0.786), (0.072, 0.786), (0.076, 0.820), (0.058, 0.820), (0.054, 0.802), (0.0, 0.802)], g2b(0.06, 0.0, 0.34), m["bakelite"], segs=20)

    # Classic Articulated Soviet Architect Desk Lamp on Right End
    b.add_cyl("BriefLampBase", 0.105, 0.032, g2b(1.02, 0.802, -0.34), m["cast_iron"], verts=24)
    b.add_swept_tube("BriefLampArm", [g2b(1.02, 0.82, -0.34), g2b(0.98, 1.18, -0.32), g2b(0.82, 1.38, -0.18), g2b(0.68, 1.28, -0.06)], 0.011, m["brass"], sides=10)
    b.add_cone("BriefLampShade", 0.115, 0.042, 0.16, g2b(0.66, 1.24, -0.04), m["enamel_olive"], rot=rot_g2b(28.0, 0.0, 22.0), verts=24)
    b.add_sphere("BriefLampBulb", 0.032, g2b(0.65, 1.20, -0.02), m["led_amber"], segs=12, rings=8)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_shift_briefing_table.glb"), "BriefingTable", cube_size=0.60)


# ==============================================================================
# 4. bshu_soviet_lounge_sofa.glb
#    Tufted Leather 3-Seat Soviet Break-Alcove Sofa w/ Draped Wool Throw
# ==============================================================================
def build_soviet_lounge_sofa():
    b = CADBuilder("BShUSovietLoungeSofa")
    m = control_mats(b)

    # Steel & walnut plinth base + 6 tapered brass-ferruled legs
    b.add_box("SofaBaseApron", (2.10, 0.11, 0.82), g2b(0.0, 0.21, 0.0), m["wood_walnut"], bevel=0.006)
    for lx in (-0.96, 0.0, 0.96):
        for lz in (-0.34, 0.34):
            b.add_cone(f"SofaLeg_{int(lx*100)}_{int(lz*100)}", 0.020, 0.032, 0.16, g2b(lx, 0.09, lz), m["wood_walnut"], verts=14)
            b.add_cyl(f"SofaFootFerrule_{int(lx*100)}_{int(lz*100)}", 0.021, 0.040, g2b(lx, 0.02, lz), m["brass"], verts=14)

    # 3 Sculpted Tufted Leather Seat Cushions + 3 Backrest Cushions w/ Brass Tuft Buttons
    for ci in range(3):
        cx = -0.66 + ci * 0.66
        b.add_box(f"SeatCushion_{ci}", (0.64, 0.16, 0.74), g2b(cx, 0.35, 0.04), m["vinyl_brown"], bevel=0.024, segments=3)
        b.add_box(f"BackCushion_{ci}", (0.64, 0.44, 0.17), g2b(cx, 0.62, -0.30), m["vinyl_brown"], rot=rot_g2b(-12.0, 0.0, 0.0), bevel=0.024, segments=3)
        for bx_off in (-0.16, 0.16):
            b.add_sphere(f"SeatButton_{ci}_{int(bx_off*100)}", 0.013, g2b(cx + bx_off, 0.432, 0.05), m["brass"], segs=10, rings=6)
            for by_off in (-0.09, 0.09):
                b.add_sphere(f"BackButton_{ci}_{int(bx_off*100)}_{int(by_off*100)}", 0.013, g2b(cx + bx_off, 0.62 + by_off, -0.215), m["brass"], segs=10, rings=6)

    # Padded Armrests + Outer Walnut Trim Rails + Tubular Steel Side Frames + Rear Walnut Slats + Brass Upholstery Studs
    b.add_box("SofaBackFrame", (2.12, 0.56, 0.07), g2b(0.0, 0.54, -0.39), m["wood_walnut"], bevel=0.008)
    for si_w in range(9):
        wx = -0.88 + si_w * 0.22
        b.add_box(f"SofaBackSlat_{si_w}", (0.08, 0.46, 0.024), g2b(wx, 0.54, -0.43), m["forged_steel"], bevel=0.002)
        b.add_hex_bolt(f"SofaBackSlatBolt_{si_w}", 0.007, 0.014, g2b(wx, 0.74, -0.445), m["brass"])
    for ti_b in range(22):
        tx = -0.96 + ti_b * 0.091
        b.add_sphere(f"SofaApronTack_{ti_b}", 0.008, g2b(tx, 0.21, 0.415), m["brass"], segs=8, rings=5)
        b.add_sphere(f"SofaBackTack_{ti_b}", 0.008, g2b(tx, 0.78, -0.36), m["brass"], segs=8, rings=5)
    for sx in (-1.04, 1.04):
        b.add_box(f"SofaArmLeather_{int(sx*100)}", (0.14, 0.28, 0.82), g2b(sx, 0.42, 0.0), m["vinyl_brown"], bevel=0.020, segments=3)
        b.add_box(f"SofaArmWoodCap_{int(sx*100)}", (0.15, 0.036, 0.84), g2b(sx, 0.57, 0.0), m["wood_walnut"], bevel=0.006)
        b.add_swept_tube(f"SofaSideBrace_{int(sx*100)}", [g2b(sx * 1.07, 0.22, -0.36), g2b(sx * 1.07, 0.56, -0.36), g2b(sx * 1.07, 0.56, 0.34), g2b(sx * 1.07, 0.22, 0.34)], 0.014, m["forged_steel"], sides=10)
        for ri in range(4):
            b.add_hex_bolt(f"ArmBraceBolt_{int(sx*100)}_{ri}", 0.007, 0.014, g2b(sx * 1.08, 0.56, -0.28 + ri * 0.18), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Draped pleated Soviet crimson wool throw blanket over the right backrest + armrest bolster
    add_draped_blanket(b, "DrapedWoolBlanket", g2b(0.46, 0.78, -0.18), m["wool_cloth"], rot=rot_g2b(0.0, -8.0, 0.0))
    b.add_cyl("SofaBolsterPillow", 0.095, 0.42, g2b(-0.76, 0.52, -0.12), m["wool_cloth"], rot=rot_g2b(78.0, 18.0, 0.0), verts=18)

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_soviet_lounge_sofa.glb"), "LoungeSofa", cube_size=0.55)


# ==============================================================================
# 5. bshu_organic_fiddle_fig_planter.glb
#    Turned Terrazzo & Brass Planter w/ Branching Stems & 26 Broad Fiddle Leaves
# ==============================================================================
def build_organic_fiddle_fig_planter():
    b = CADBuilder("BShUOrganicFiddlePlanter")
    m = control_mats(b)

    b.add_turned_lathe(
        "PlanterSaucer",
        [(0.0, 0.0), (0.31, 0.0), (0.33, 0.048), (0.30, 0.052), (0.28, 0.016), (0.0, 0.016)],
        g2b(0.0, 0.0, 0.0),
        m["cast_iron"],
        segs=32,
    )
    b.add_turned_lathe(
        "PlanterVessel",
        [
            (0.0, 0.018), (0.23, 0.018), (0.25, 0.09), (0.31, 0.28),
            (0.34, 0.50), (0.32, 0.59), (0.36, 0.62), (0.36, 0.66),
            (0.30, 0.66), (0.29, 0.57), (0.0, 0.57),
        ],
        g2b(0.0, 0.0, 0.0),
        m["terrazzo_stone"],
        segs=32,
    )
    for ry, rr in ((0.20, 0.288), (0.54, 0.335)):
        b.add_torus(f"PlanterBrassBand_{int(ry*100)}", rr, 0.012, g2b(0.0, ry, 0.0), m["brass"], major_segs=32, minor_segs=10)
    for ri in range(16):
        ang = 2.0 * math.pi * ri / 16.0
        b.add_cyl(f"PlanterFlute_{ri}", 0.011, 0.30, g2b(math.cos(ang) * 0.322, 0.36, math.sin(ang) * 0.322), m["brass"] if ri % 4 == 0 else m["terrazzo_stone"], verts=10)
        b.add_hex_bolt(f"PlanterRivet_{ri}", 0.006, 0.012, g2b(math.cos(ang) * 0.342, 0.54, math.sin(ang) * 0.342), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))

    b.add_turned_lathe("PlanterSoil", [(0.0, 0.618), (0.16, 0.608), (0.285, 0.578), (0.285, 0.560), (0.0, 0.560)], g2b(0.0, 0.0, 0.0), m["soil_dirt"], segs=24)
    for ci in range(8):
        ang = 2.0 * math.pi * ci / 8.0 + 0.30
        rad = 0.09 + (ci % 3) * 0.055
        b.add_sphere(f"SoilClod_{ci}", 0.024 + (ci % 2) * 0.008, g2b(math.cos(ang) * rad, 0.605, math.sin(ang) * rad), m["soil_dirt"], segs=10, rings=6)

    # 3 Woody Branching Trunks
    trunks = [
        [(0.0, 0.58, 0.0), (0.02, 0.88, 0.02), (-0.02, 1.22, 0.04), (0.03, 1.54, -0.02), (0.05, 1.78, -0.04)],
        [(-0.05, 0.58, 0.04), (-0.12, 0.90, 0.08), (-0.21, 1.20, 0.14), (-0.27, 1.46, 0.16)],
        [(0.06, 0.58, -0.04), (0.14, 0.86, -0.08), (0.23, 1.18, -0.11), (0.30, 1.42, -0.07)],
    ]
    for ti, pts in enumerate(trunks):
        b.add_swept_tube(f"FigTrunk_{ti}", [g2b(*p) for p in pts], [0.026 - i * 0.004 for i in range(len(pts))], m["wood_walnut"], sides=10)

    # 26 Broad Wavy Fiddle-Leaf Fig Blades
    leaves = [
        ((0.05, 1.78, -0.04), 12.0, -52.0, 0.34, 0.22, 0.10, 8.0),
        ((0.04, 1.70, -0.03), 105.0, -44.0, 0.36, 0.24, 0.12, -10.0),
        ((0.03, 1.62, -0.02), 198.0, -38.0, 0.38, 0.25, 0.14, 12.0),
        ((0.02, 1.54, -0.01), 292.0, -36.0, 0.38, 0.25, 0.14, -8.0),
        ((0.00, 1.42, 0.01), 52.0, -30.0, 0.42, 0.27, 0.17, 10.0),
        ((-0.01, 1.32, 0.03), 148.0, -26.0, 0.44, 0.28, 0.18, -12.0),
        ((-0.02, 1.22, 0.04), 235.0, -24.0, 0.44, 0.28, 0.19, 10.0),
        ((0.00, 1.08, 0.03), 320.0, -22.0, 0.40, 0.26, 0.16, -8.0),
        ((0.01, 0.96, 0.02), 86.0, -20.0, 0.38, 0.24, 0.15, 12.0),
        ((-0.27, 1.46, 0.16), 155.0, -46.0, 0.34, 0.22, 0.12, 10.0),
        ((-0.25, 1.36, 0.15), 225.0, -34.0, 0.38, 0.25, 0.15, -12.0),
        ((-0.21, 1.24, 0.14), 300.0, -26.0, 0.40, 0.26, 0.17, 10.0),
        ((-0.18, 1.12, 0.12), 68.0, -28.0, 0.38, 0.24, 0.16, -10.0),
        ((-0.14, 0.98, 0.09), 185.0, -20.0, 0.38, 0.24, 0.16, 12.0),
        ((-0.10, 0.84, 0.06), 275.0, -18.0, 0.36, 0.22, 0.15, -8.0),
        ((0.30, 1.42, -0.07), -32.0, -44.0, 0.34, 0.22, 0.12, -10.0),
        ((0.28, 1.32, -0.08), 44.0, -34.0, 0.38, 0.25, 0.15, 12.0),
        ((0.24, 1.20, -0.10), 125.0, -26.0, 0.40, 0.26, 0.17, -10.0),
        ((0.20, 1.08, -0.09), 245.0, -26.0, 0.38, 0.24, 0.16, 8.0),
        ((0.16, 0.94, -0.08), 330.0, -18.0, 0.36, 0.23, 0.15, -10.0),
        ((0.11, 0.80, -0.06), 92.0, -20.0, 0.34, 0.21, 0.14, 8.0),
        ((-0.10, 0.70, -0.10), 215.0, -40.0, 0.30, 0.19, 0.10, 8.0),
        ((0.10, 0.68, 0.11), 22.0, -38.0, 0.32, 0.20, 0.11, -10.0),
        ((-0.11, 0.64, 0.08), 132.0, -36.0, 0.28, 0.18, 0.09, 10.0),
        ((0.05, 1.82, -0.04), 192.0, -64.0, 0.24, 0.15, 0.06, 6.0),
        ((0.04, 1.80, -0.04), 18.0, -60.0, 0.25, 0.16, 0.07, -6.0),
    ]
    for li, (pos, yaw_d, pitch_d, llen, lwid, arch_d, twist_d) in enumerate(leaves):
        ry = math.radians(yaw_d)
        px = pos[0] + math.sin(ry) * 0.04
        pz = pos[2] + math.cos(ry) * 0.04
        py = pos[1] + 0.025
        b.add_swept_tube(f"FigPetiole_{li}", [g2b(*pos), g2b(px, py, pz)], [0.008, 0.004], m["plant_foliage"], sides=6)
        add_broad_fiddle_leaf(b, f"FigLeaf_{li}", llen, lwid, arch_d, twist_d, g2b(px, py, pz), m["plant_foliage"], rot=rot_g2b(pitch_d, yaw_d, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_organic_fiddle_fig_planter.glb"), "FiddlePlanter", cube_size=0.45)


# ==============================================================================
# 6. bshu_wall_telemetry_clock_board.glb
#    Architectural Wall Shift Roster, Moscow Clock & Acoustic Louver Board (Z = 0 back)
# ==============================================================================
def build_wall_telemetry_clock_board():
    b = CADBuilder("BShUWallTelemetryClockBoard")
    m = control_mats(b)

    # Heavy riveted wall frame (2.60W x 1.50H x 0.16D, centered at Y=0, Z>=0)
    b.add_box("BoardOuterFrame", (2.60, 1.50, 0.08), g2b(0.0, 0.0, 0.04), m["cast_iron"], bevel=0.005)
    b.add_box("BoardEnamelBack", (2.46, 1.36, 0.05), g2b(0.0, 0.0, 0.065), m["enamel_olive"], bevel=0.003)
    b.add_box("BoardUpperHeaderPad", (2.20, 0.20, 0.03), g2b(0.0, 0.56, 0.095), m["forged_steel"], bevel=0.002)
    for ri in range(18):
        rx = -1.20 + ri * 0.141
        b.add_hex_bolt(f"FrameBoltTop_{ri}", 0.009, 0.016, g2b(rx, 0.71, 0.085), m["brass"])
        b.add_hex_bolt(f"FrameBoltBot_{ri}", 0.009, 0.016, g2b(rx, -0.71, 0.085), m["brass"])

    # Left Third: Slatted Walnut Acoustic Vent Grille + BrassLouvers (X = -0.78)
    b.add_box("AcousticGrilleFrame", (0.72, 0.92, 0.04), g2b(-0.78, -0.08, 0.095), m["wood_walnut"], bevel=0.003)
    for li in range(12):
        ly = -0.46 + li * 0.070
        b.add_box(f"AcousticLouver_{li}", (0.64, 0.022, 0.028), g2b(-0.78, ly, 0.115), m["forged_steel"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.001)

    # Center Third: Monumental Moscow Master Analog Clock + Nixie Date Strip (X = 0.0)
    b.add_cyl("ClockBrassBezel", 0.34, 0.08, g2b(0.0, -0.02, 0.115), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=36)
    b.add_cyl("ClockCreamFace", 0.30, 0.02, g2b(0.0, -0.02, 0.142), m["aged_paper"], rot=(math.pi * 0.5, 0.0, 0.0), verts=36)
    for ti in range(12):
        ta = 2.0 * math.pi * ti / 12.0
        b.add_box(f"ClockTick_{ti}", (0.014, 0.044, 0.012), g2b(math.sin(ta) * 0.25, -0.02 + math.cos(ta) * 0.25, 0.155), m["bakelite"], rot=rot_g2b(0.0, 0.0, -math.degrees(ta)), bevel=0.001)
    b.add_box("ClockHourHand", (0.022, 0.16, 0.012), g2b(-0.04, 0.03, 0.162), m["bakelite"], rot=rot_g2b(0.0, 0.0, 38.0), bevel=0.001)
    b.add_box("ClockMinuteHand", (0.016, 0.23, 0.012), g2b(0.06, 0.05, 0.168), m["alarm_red"], rot=rot_g2b(0.0, 0.0, -52.0), bevel=0.001)
    b.add_cyl("ClockCenterCap", 0.024, 0.022, g2b(0.0, -0.02, 0.170), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # Right Third: Shift Roster Pegboard, Clipboards & Warning Status Jewels (X = +0.78)
    b.add_box("RosterBackPanel", (0.72, 0.92, 0.036), g2b(0.78, -0.08, 0.095), m["wooden_panels"], bevel=0.003)
    for pi in range(2):
        px = 0.60 + pi * 0.36
        b.add_box(f"RosterPaper_{pi}", (0.28, 0.38, 0.014), g2b(px, -0.04, 0.118), m["aged_paper"], rot=rot_g2b(0.0, 0.0, -3.0 if pi == 0 else 2.5), bevel=0.001)
        b.add_box(f"RosterClip_{pi}", (0.12, 0.036, 0.022), g2b(px, 0.16, 0.126), m["chrome_bezel"], bevel=0.002)
    for ji in range(6):
        jx = 0.50 + ji * 0.11
        jmat = m["led_green"] if ji < 4 else m["led_amber"]
        b.add_cyl(f"BoardStatusJewel_{ji}", 0.020, 0.026, g2b(jx, -0.40, 0.118), jmat, rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_torus(f"BoardJewelBezel_{ji}", 0.023, 0.005, g2b(jx, -0.40, 0.124), m["brass"], major_segs=14, minor_segs=6)

    # Bottom Conduit Drop Gland Collars & Perimeter Corner Gusset Rivets
    for cx in (-0.95, 0.0, 0.95):
        b.add_cyl(f"BoardDropGland_{int(cx*100)}", 0.034, 0.12, g2b(cx, -0.78, 0.06), m["brass"], verts=16)
    for si in range(10):
        sy = -0.58 + si * 0.128
        b.add_hex_bolt(f"BoardSideBoltL_{si}", 0.008, 0.016, g2b(-1.26, sy, 0.085), m["brass"])
        b.add_hex_bolt(f"BoardSideBoltR_{si}", 0.008, 0.016, g2b(1.26, sy, 0.085), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_wall_telemetry_clock_board.glb"), "TelemetryBoard", cube_size=0.55)


# ==============================================================================
# 7. bshu_reserved_bay_conduit_stub.glb
#    Subfloor Conduit Stub-Up Pedestal & Blanking Flange (Reserved Console Bay Hook)
# ==============================================================================
def build_reserved_bay_conduit_stub():
    b = CADBuilder("BShUReservedBayConduitStub")
    m = control_mats(b)

    # Heavy cast-iron bolted hatch plate flush on floor (0.96W x 0.04H x 0.60D)
    b.add_box("StubHatchPlate", (0.96, 0.044, 0.60), g2b(0.0, 0.022, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("StubHazardCollar", (0.86, 0.032, 0.50), g2b(0.0, 0.056, 0.0), m["hazard_yellow"], bevel=0.003)
    for bx in (-0.43, -0.22, 0.0, 0.22, 0.43):
        for bz in (-0.25, 0.25):
            b.add_hex_bolt(f"HatchAnchor_{int(bx*100)}_{int(bz*100)}", 0.012, 0.022, g2b(bx, 0.048, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Twin upright steel junction stanchions + cast manifold bridge (Y = 0.06..0.52m)
    for sx in (-0.28, 0.28):
        b.add_box(f"StubPost_{int(sx*100)}", (0.09, 0.44, 0.12), g2b(sx, 0.28, -0.06), m["forged_steel"], bevel=0.003)
    b.add_box("StubManifoldBox", (0.72, 0.22, 0.22), g2b(0.0, 0.46, -0.06), m["enamel_olive"], bevel=0.005)
    b.add_box("StubTopBlankPlate", (0.68, 0.028, 0.18), g2b(0.0, 0.582, -0.06), m["cast_iron"], bevel=0.003)
    for ri in range(8):
        rx = -0.28 + ri * 0.08
        b.add_hex_bolt(f"BlankPlateBolt_{ri}", 0.009, 0.018, g2b(rx, 0.60, -0.06), m["brass"], rot=(0.0, 0.0, 0.0))

    # 6 Swept Braided Armored Conduits emerging from floor glands into manifold w/ brass collars
    for ci in range(6):
        px = -0.30 + ci * 0.12
        pz_floor = 0.14 if ci % 2 == 0 else 0.08
        b.add_cyl(f"FloorGland_{ci}", 0.032, 0.07, g2b(px, 0.09, pz_floor), m["brass"], verts=14)
        b.add_swept_tube(
            f"ConduitWhip_{ci}",
            [
                g2b(px, 0.08, pz_floor),
                g2b(px + (0.02 if ci % 2 == 0 else -0.02), 0.22, pz_floor + 0.03),
                g2b(px, 0.36, 0.02),
                g2b(px, 0.42, -0.04),
            ],
            0.020,
            m["cable_jacket"] if ci % 3 != 1 else m["copper_bus"],
            sides=12,
        )
        b.add_cyl(f"TopBlankPlug_{ci}", 0.024, 0.045, g2b(px, 0.605, -0.06 + (0.04 if ci % 2 == 0 else -0.04)), m["brass"], verts=14)

    # Coiled spare copper grounding strap + front warning plaque pad + side flange bolts
    for ti in range(2):
        b.add_torus(f"EarthCoil_{ti}", 0.12 + ti * 0.025, 0.010, g2b(0.32, 0.082 + ti * 0.018, 0.14), m["copper_bus"], major_segs=22, minor_segs=8)
    b.add_box("StubPlaquePad", (0.44, 0.12, 0.022), g2b(0.0, 0.46, 0.056), m["cast_iron"], bevel=0.002)
    for rx in (-0.19, 0.19):
        for ry in (0.42, 0.50):
            b.add_hex_bolt(f"StubPlaqueRivet_{int(rx*100)}_{int(ry*100)}", 0.006, 0.012, g2b(rx, ry, 0.068), m["brass"])
    for si in range(12):
        bx = -0.38 + (si % 6) * 0.15
        bz = -0.26 if si < 6 else 0.26
        b.add_hex_bolt(f"CollarFlangeBolt_{si}", 0.008, 0.016, g2b(bx, 0.074, bz * 0.92), m["brass"], rot=(0.0, 0.0, 0.0))
    for side_x in (-0.37, 0.37):
        for bi_s in range(6):
            b.add_hex_bolt(f"ManifoldSideBolt_{int(side_x*100)}_{bi_s}", 0.007, 0.016, g2b(side_x, 0.39 + (bi_s % 3) * 0.06, -0.12 + (bi_s // 3) * 0.12), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for gi in range(8):
        b.add_hex_bolt(f"HatchEdgeRivet_{gi}", 0.009, 0.018, g2b(-0.44 if gi < 4 else 0.44, 0.048, -0.18 + (gi % 4) * 0.12), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "bshu_reserved_bay_conduit_stub.glb"), "ConduitStub", cube_size=0.45)


def main():
    results = [
        build_monumental_arch_rib(),
        build_gantry_crane_and_hoist(),
        build_shift_briefing_table(),
        build_soviet_lounge_sofa(),
        build_organic_fiddle_fig_planter(),
        build_wall_telemetry_clock_board(),
        build_reserved_bay_conduit_stub(),
    ]
    total_parts = sum(r["parts"] for r in results)
    print(f"[FORGE-CONTROL-ROOM-ALL-OK] count={len(results)} total_parts={total_parts}")
    for r in results:
        print(f"  - {r['file']}: parts={r['parts']} meshes={r['meshes']} verts={r['verts']}")


if __name__ == "__main__":
    main()
