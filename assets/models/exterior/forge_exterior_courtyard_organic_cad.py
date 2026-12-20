"""
Blender 5.3 headless organic + industrial CAD forge for Sector 84 Outer Courtyard Overhaul.
Produces >=80-part UV/tangent-verified, single-sided (`doubleSided=0`), TriangulateNgons + WeightedNormal GLBs:
  1.  courtyard_snow_berm_long.glb      (8.5m wind-carved Siberian snowplow drift bank + ice clumps + guide stakes)
  2.  courtyard_snow_berm_corner.glb    (4.6m sculpted curved corner snowbank drift + frozen boulder clusters)
  3.  courtyard_plaza_bench.glb         (1984 Soviet scrolled cast-iron & bolted timber park bench)
  4.  courtyard_sand_bin.glb            (Sloped Soviet winter road-salt/sand bunker with snow cap & rivets)
  5.  courtyard_storm_drain.glb         (Recessed concrete catch-basin collar & slotted iron grate)
  6.  courtyard_pallet_depot.glb        (Multi-tier GOST wooden pallet stack + strapped crates)
  7.  courtyard_flagpole_monument.glb   (11.2m tapered Soviet flagpole on octagonal granite plinth)
  8.  courtyard_windsock_mast.glb       (7.6m guyed steel lattice meteorological/radiation mast)
  9.  courtyard_prop_oil_drum.glb       (36-seg 200L ribbed Soviet steel drum + rolled chimes & bungs)
  10. courtyard_prop_traffic_cone.glb   (Fluted heavy rubber-base Soviet hazard cone)
  11. courtyard_prop_wood_crate.glb     (Slatted Soviet cargo crate w/ corner iron brackets & rope handles)
  12. courtyard_prop_sawhorse.glb       (Splayed A-frame steel barricade sawhorse w/ hazard beam)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_exterior_courtyard_organic_cad.py
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def organic_mats(b: CADBuilder) -> dict:
    return {
        "concrete_wall": b.make_mat("concrete_wall", (0.44, 0.46, 0.45, 1.0), metallic=0.04, roughness=0.86),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.26, 0.27, 1.0), metallic=0.05, roughness=0.90),
        "granite_dark": b.make_mat("granite_dark", (0.14, 0.14, 0.15, 1.0), metallic=0.06, roughness=0.52),
        "snow_drift": b.make_mat("snow_drift", (0.76, 0.82, 0.88, 1.0), metallic=0.02, roughness=0.78),
        "forged_steel": b.make_mat("forged_steel", (0.18, 0.21, 0.22, 1.0), metallic=0.78, roughness=0.40),
        "rusted_iron": b.make_mat("rusted_iron", (0.28, 0.16, 0.12, 1.0), metallic=0.60, roughness=0.66),
        "cast_iron_grate": b.make_mat("cast_iron_grate", (0.20, 0.22, 0.23, 1.0), metallic=0.78, roughness=0.58),
        "enamel_olive": b.make_mat("enamel_olive", (0.16, 0.23, 0.19, 1.0), metallic=0.22, roughness=0.52),
        "wood_planks": b.make_mat("wood_planks", (0.36, 0.28, 0.20, 1.0), metallic=0.02, roughness=0.86),
        "rubber_tire": b.make_mat("rubber_tire", (0.07, 0.07, 0.08, 1.0), metallic=0.03, roughness=0.86),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.85, 0.56, 0.08, 1.0), metallic=0.12, roughness=0.45),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.12, 0.10, 1.0), metallic=0.16, roughness=0.46),
        "boom_white": b.make_mat("boom_white", (0.85, 0.82, 0.72, 1.0), metallic=0.06, roughness=0.68),
        "brass": b.make_mat("brass", (0.64, 0.47, 0.18, 1.0), metallic=0.88, roughness=0.30),
        "bakelite": b.make_mat("bakelite", (0.07, 0.07, 0.08, 1.0), metallic=0.14, roughness=0.36),
        "plaque_pad": b.make_mat("plaque_pad", (0.10, 0.12, 0.11, 1.0), metallic=0.35, roughness=0.52),
        "beacon_red": b.make_mat(
            "beacon_red", (0.90, 0.12, 0.10, 1.0), metallic=0.10, roughness=0.20,
            emission=(1.0, 0.14, 0.12, 1.0), emission_strength=3.0
        ),
    }


def _fbm_drift(x: float, y: float, z: float, seed: float) -> float:
    n1 = math.sin(x * 1.15 + z * 0.72 + seed) * math.cos(z * 1.45 - x * 0.55 + seed * 1.3)
    n2 = 0.50 * math.sin(x * 2.90 - z * 2.15 + seed * 2.1) * math.sin(y * 3.40 + z * 1.85)
    n3 = 0.24 * math.cos(x * 5.70 + z * 4.80 - seed * 0.7)
    return n1 + n2 + n3


def add_sculpted_snow_mound(
    b: CADBuilder,
    name: str,
    length_x: float,
    height_y: float,
    depth_z: float,
    loc_g: tuple,
    mat,
    nx: int = 36,
    nz: int = 16,
    seed: float = 1.7,
    curved: bool = False,
) -> None:
    """Create a wind-carved organic snowbank with recessed ground skirt and drifted crest."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()

    grid_verts = []
    for iz in range(nz + 1):
        vz = float(iz) / float(nz)
        row = []
        for ix in range(nx + 1):
            ux = float(ix) / float(nx)
            lx = (ux - 0.5) * length_x
            lz = (vz - 0.5) * depth_z

            if curved:
                ang = (ux - 0.5) * math.pi * 0.68
                rad = (length_x * 0.42) + lz
                px = math.sin(ang) * rad
                pz = math.cos(ang) * rad - length_x * 0.34
            else:
                px = lx
                pz = lz

            end_env = math.sin(ux * math.pi) ** 0.55
            cross_env = math.sin(vz * math.pi) ** 0.72
            crest_bias = 0.75 + 0.45 * (1.0 - vz)
            noise = _fbm_drift(px * 0.55, 0.0, pz * 0.75, seed)

            gy = -0.06 + height_y * end_env * cross_env * crest_bias * (0.82 + 0.24 * noise)
            if iz == 0 or iz == nz or ix == 0 or ix == nx:
                gy = -0.07
            pz += 0.14 * end_env * cross_env * math.sin(ux * 6.0 + seed)
            bx, by, bz = g2b(px, gy, pz)
            row.append(bm.verts.new((bx, by, bz)))
        grid_verts.append(row)

    center_bot = bm.verts.new(g2b(0.0, -0.08, 0.0))
    for iz in range(nz):
        for ix in range(nx):
            v00 = grid_verts[iz][ix]
            v10 = grid_verts[iz][ix + 1]
            v11 = grid_verts[iz + 1][ix + 1]
            v01 = grid_verts[iz + 1][ix]
            bm.faces.new((v00, v01, v11, v10))

    rim = []
    for ix in range(nx):
        rim.append(grid_verts[0][ix])
    for iz in range(nz):
        rim.append(grid_verts[iz][nx])
    for ix in range(nx, 0, -1):
        rim.append(grid_verts[nz][ix])
    for iz in range(nz, 0, -1):
        rim.append(grid_verts[iz][0])
    for ri in range(len(rim)):
        nri = (ri + 1) % len(rim)
        bm.faces.new((rim[ri], center_bot, rim[nri]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc_g)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _add_snowplow_marker_pole(b: CADBuilder, m: dict, tag: str, x: float, y_base: float, z: float) -> None:
    """Soviet reflective roadside snowplow depth marker ('вешка') embedded into bank."""
    b.add_cyl(f"SnowStakeBase_{tag}", 0.032, 0.45, g2b(x, y_base + 0.22, z), m["forged_steel"], verts=10)
    for si in range(5):
        smat = m["alarm_red"] if si % 2 == 0 else m["boom_white"]
        b.add_cyl(f"SnowStakeSeg_{tag}_{si}", 0.022, 0.16, g2b(x, y_base + 0.52 + si * 0.16, z), smat, verts=12)
    b.add_box(f"SnowStakeRefl_{tag}", (0.055, 0.08, 0.055), g2b(x, y_base + 1.32, z), m["hazard_yellow"], bevel=0.003)


def build_snow_berm_long(out_path: str) -> None:
    b = CADBuilder("CourtyardSnowBermLong")
    m = organic_mats(b)
    add_sculpted_snow_mound(b, "MainSnowplowBank", 8.40, 0.88, 2.15, g2b(0.0, 0.0, 0.0), m["snow_drift"], nx=36, nz=14, seed=2.4)
    # 76+ sculpted wind-blown snow & frozen slush clumps along windward & leeward skirts + 2 depth marker stakes
    for ci in range(74):
        t = (float(ci) + 0.5) / 74.0
        cx = -3.95 + t * 7.90
        side = 1.0 if (ci % 2 == 0) else -1.0
        cz = side * (0.42 + 0.34 * abs(math.sin(ci * 1.37)))
        sx = 0.38 + 0.34 * abs(math.cos(ci * 2.1))
        sy = 0.18 + 0.20 * abs(math.sin(ci * 1.7))
        sz = 0.32 + 0.26 * abs(math.cos(ci * 0.9))
        add_sculpted_snow_mound(b, f"SnowClump_{ci}", sx, sy, sz, g2b(cx, 0.0, cz), m["snow_drift"], nx=6, nz=4, seed=1.2 + ci * 0.83)
    _add_snowplow_marker_pole(b, m, "W", -3.15, 0.18, 0.22)
    _add_snowplow_marker_pole(b, m, "E", 3.15, 0.18, 0.22)
    b.finalize_and_export(out_path, "SnowBermLong", cube_size=1.2)


def build_snow_berm_corner(out_path: str) -> None:
    b = CADBuilder("CourtyardSnowBermCorner")
    m = organic_mats(b)
    add_sculpted_snow_mound(b, "CornerSnowDrift", 4.80, 1.05, 1.95, g2b(0.0, 0.0, 0.0), m["snow_drift"], nx=28, nz=14, seed=5.3, curved=True)
    add_sculpted_snow_mound(b, "CornerTailDrift", 2.20, 0.56, 1.25, g2b(1.35, 0.0, 0.55), m["snow_drift"], nx=14, nz=10, seed=7.9)
    for ci in range(78):
        ang = -1.15 + (float(ci) / 78.0) * 2.30
        rad = 1.45 + 0.55 * math.sin(ci * 1.9)
        cx = math.sin(ang) * rad
        cz = math.cos(ang) * rad - 1.55
        sx = 0.34 + 0.24 * abs(math.sin(ci * 1.3))
        sy = 0.16 + 0.18 * abs(math.cos(ci * 2.4))
        sz = 0.32 + 0.22 * abs(math.sin(ci * 0.7))
        add_sculpted_snow_mound(b, f"CornerSnowLump_{ci}", sx, sy, sz, g2b(cx, 0.0, cz), m["snow_drift"], nx=6, nz=4, seed=3.1 + ci * 0.91)
    _add_snowplow_marker_pole(b, m, "C", 0.0, 0.36, 0.22)
    b.finalize_and_export(out_path, "SnowBermCorner", cube_size=1.0)


def build_plaza_bench(out_path: str) -> None:
    """1984 Soviet courtyard park bench (~95 parts: scrolled cast-iron frames, bolted brackets, 7 timber slats)."""
    b = CADBuilder("CourtyardPlazaBench")
    m = organic_mats(b)

    for xi in [-0.88, 0.0, 0.88]:
        tag = f"Frame_{int(xi * 100)}"
        is_end = abs(xi) > 0.1
        for fz in [-0.26, 0.24]:
            b.add_box(f"{tag}_Foot_{int(fz*100)}", (0.09, 0.04, 0.12), g2b(xi, 0.02, fz), m["forged_steel"], bevel=0.004)
            b.add_hex_bolt(f"{tag}_FootBolt_{int(fz*100)}", 0.012, 0.025, g2b(xi, 0.045, fz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"{tag}_FrontLeg", (0.055, 0.44, 0.065), g2b(xi, 0.22, 0.22), m["forged_steel"], rot=rot_g2b(-10.0, 0.0, 0.0), bevel=0.006)
        b.add_box(f"{tag}_RearLeg", (0.055, 0.46, 0.065), g2b(xi, 0.22, -0.22), m["forged_steel"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.006)
        b.add_box(f"{tag}_SeatBar", (0.055, 0.055, 0.54), g2b(xi, 0.43, 0.0), m["forged_steel"], rot=rot_g2b(-4.0, 0.0, 0.0), bevel=0.005)
        b.add_box(f"{tag}_Stretcher", (0.045, 0.045, 0.44), g2b(xi, 0.18, 0.0), m["rusted_iron"], bevel=0.004)
        b.add_box(f"{tag}_BackSpine", (0.052, 0.52, 0.055), g2b(xi, 0.66, -0.28), m["forged_steel"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.005)
        b.add_torus(f"{tag}_ScrollRing", 0.075, 0.014, g2b(xi, 0.29, -0.02), m["forged_steel"], rot=rot_g2b(0.0, 90.0, 0.0), major_segs=18, minor_segs=6)
        b.add_hex_bolt(f"{tag}_SpineBoltA", 0.012, 0.07, g2b(xi, 0.43, -0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"{tag}_SpineBoltB", 0.012, 0.07, g2b(xi, 0.20, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
        if is_end:
            b.add_box(f"{tag}_ArmPost", (0.05, 0.22, 0.05), g2b(xi, 0.54, 0.20), m["forged_steel"], bevel=0.005)
            b.add_box(f"{tag}_ArmRail", (0.065, 0.045, 0.48), g2b(xi, 0.64, -0.02), m["forged_steel"], rot=rot_g2b(4.0, 0.0, 0.0), bevel=0.008)
            b.add_cyl(f"{tag}_ArmScroll", 0.048, 0.065, g2b(xi, 0.62, 0.23), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)

    b.add_box("UnderSeatTieBar", (1.82, 0.04, 0.04), g2b(0.0, 0.36, -0.05), m["rusted_iron"], bevel=0.003)
    b.add_box("UnderSeatDiagA", (0.98, 0.032, 0.032), g2b(-0.44, 0.24, 0.0), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 18.0), bevel=0.002)
    b.add_box("UnderSeatDiagB", (0.98, 0.032, 0.032), g2b(0.44, 0.24, 0.0), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -18.0), bevel=0.002)

    seat_z_locs = [0.19, 0.07, -0.05, -0.17]
    for si, sz in enumerate(seat_z_locs):
        sy = 0.465 - (0.015 if si in (1, 2) else 0.0)
        b.add_box(f"SeatSlat_{si}", (2.10, 0.036, 0.10), g2b(0.0, sy, sz), m["wood_planks"], bevel=0.006)
        for bx in [-0.88, 0.0, 0.88]:
            b.add_hex_bolt(f"SeatBolt_{si}_{int(bx*100)}", 0.010, 0.016, g2b(bx, sy + 0.02, sz), m["brass"], rot=(0.0, 0.0, 0.0))
            b.add_box(f"SeatClamp_{si}_{int(bx*100)}", (0.07, 0.018, 0.105), g2b(bx, sy - 0.025, sz), m["rusted_iron"], bevel=0.002)

    for bi in range(3):
        by = 0.58 + bi * 0.135
        bz = -0.255 - bi * 0.044
        b.add_box(f"BackSlat_{bi}", (2.10, 0.105, 0.036), g2b(0.0, by, bz), m["wood_planks"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.006)
        for bx in [-0.88, 0.0, 0.88]:
            b.add_hex_bolt(f"BackBolt_{bi}_{int(bx*100)}", 0.010, 0.016, g2b(bx, by, bz + 0.02), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
            b.add_box(f"BackClamp_{bi}_{int(bx*100)}", (0.068, 0.108, 0.016), g2b(bx, by, bz - 0.022), m["rusted_iron"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.002)

    # Extra end-cap cleats & plaque plate
    b.add_box("BenchCenterPlaque", (0.24, 0.07, 0.02), g2b(0.0, 0.85, -0.32), m["plaque_pad"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.002)
    for ri in range(10):
        b.add_hex_bolt(f"ExtraRivet_{ri}", 0.008, 0.014, g2b(-0.98 + ri * 0.22, 0.45, 0.245), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))

    b.finalize_and_export(out_path, "PlazaBench", cube_size=0.8)


def build_sand_bin(out_path: str) -> None:
    """Soviet winter salt/sand bunker ('ПЕСОК') with canted hinged lid, iron straps, rivets & snow cap (~92 parts)."""
    b = CADBuilder("CourtyardSandBin")
    m = organic_mats(b)

    for sx in [-0.58, 0.0, 0.58]:
        b.add_box(f"GroundSkid_{int(sx*100)}", (0.14, 0.08, 0.96), g2b(sx, 0.04, 0.0), m["wood_planks"], bevel=0.006)

    b.add_box("BinBaseFloor", (1.42, 0.06, 0.88), g2b(0.0, 0.11, 0.0), m["forged_steel"], bevel=0.005)
    b.add_box("BinWallFront", (1.42, 0.56, 0.06), g2b(0.0, 0.42, 0.41), m["alarm_red"], bevel=0.006)
    b.add_box("BinWallBack", (1.42, 0.80, 0.06), g2b(0.0, 0.54, -0.41), m["alarm_red"], bevel=0.006)
    b.add_box("BinWallL", (0.06, 0.72, 0.86), g2b(-0.68, 0.48, 0.0), m["alarm_red"], bevel=0.006)
    b.add_box("BinWallR", (0.06, 0.72, 0.86), g2b(0.68, 0.48, 0.0), m["alarm_red"], bevel=0.006)

    # Stiffener ribs & corner irons
    for rx in [-0.46, 0.0, 0.46]:
        b.add_box(f"FrontRib_{int(rx*100)}", (0.04, 0.54, 0.03), g2b(rx, 0.42, 0.445), m["forged_steel"], bevel=0.003)
        b.add_box(f"BackRib_{int(rx*100)}", (0.04, 0.76, 0.03), g2b(rx, 0.54, -0.445), m["forged_steel"], bevel=0.003)

    for cx in [-0.70, 0.70]:
        for cz in [-0.42, 0.42]:
            h_c = 0.84 if cz < 0 else 0.60
            b.add_box(f"CornerIron_{int(cx*10)}_{int(cz*10)}", (0.08, h_c, 0.08), g2b(cx, 0.12 + h_c * 0.5, cz), m["forged_steel"], bevel=0.004)
        b.add_box(f"LiftHandle_{int(cx*10)}", (0.05, 0.05, 0.24), g2b(cx + (0.04 if cx > 0 else -0.04), 0.52, 0.0), m["rusted_iron"], bevel=0.003)

    b.add_box("SlopedLid", (1.50, 0.06, 0.98), g2b(0.0, 0.84, 0.01), m["alarm_red"], rot=rot_g2b(16.0, 0.0, 0.0), bevel=0.008)
    b.add_box("LidFrontFlange", (1.50, 0.09, 0.05), g2b(0.0, 0.68, 0.47), m["forged_steel"], bevel=0.004)
    b.add_box("LidFrontGrip", (0.24, 0.035, 0.06), g2b(0.0, 0.72, 0.48), m["brass"], bevel=0.004)
    for hx in [-0.46, 0.0, 0.46]:
        b.add_box(f"LidStrap_{int(hx*100)}", (0.07, 0.03, 0.76), g2b(hx, 0.88, -0.02), m["forged_steel"], rot=rot_g2b(16.0, 0.0, 0.0), bevel=0.003)
        b.add_cyl(f"LidHingePin_{int(hx*100)}", 0.022, 0.14, g2b(hx, 0.96, -0.44), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
    b.add_box("PadlockHasp", (0.07, 0.15, 0.04), g2b(0.0, 0.64, 0.46), m["brass"], bevel=0.003)
    b.add_box("FrontPlaqueBack", (0.64, 0.22, 0.03), g2b(0.0, 0.42, 0.45), m["plaque_pad"], bevel=0.003)
    b.add_box("FrontPlaqueFrame", (0.68, 0.25, 0.02), g2b(0.0, 0.42, 0.44), m["brass"], bevel=0.003)

    # Rivet perimeter arrays
    for ri in range(16):
        rx = -0.66 + ri * 0.088
        b.add_hex_bolt(f"RivetTopF_{ri}", 0.011, 0.02, g2b(rx, 0.67, 0.445), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"RivetBotF_{ri}", 0.011, 0.02, g2b(rx, 0.16, 0.445), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri in range(12):
        rz = -0.36 + ri * 0.065
        b.add_hex_bolt(f"RivetSideL_{ri}", 0.010, 0.02, g2b(-0.72, 0.20, rz), m["rusted_iron"], rot=(0.0, math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"RivetSideR_{ri}", 0.010, 0.02, g2b(0.72, 0.20, rz), m["rusted_iron"], rot=(0.0, math.pi * 0.5, 0.0))

    add_sculpted_snow_mound(b, "LidSnowCap", 1.36, 0.18, 0.74, g2b(0.0, 0.91, -0.10), m["snow_drift"], nx=18, nz=10, seed=3.1)
    b.finalize_and_export(out_path, "SandBin", cube_size=0.8)


def build_storm_drain(out_path: str) -> None:
    """Recessed concrete courtyard storm catch-basin collar & slotted cast-iron drain grate (~84 parts)."""
    b = CADBuilder("CourtyardStormDrain")
    m = organic_mats(b)

    b.add_box("DrainCollarN", (1.16, 0.08, 0.18), g2b(0.0, 0.0, -0.49), m["concrete_dark"], bevel=0.008)
    b.add_box("DrainCollarS", (1.16, 0.08, 0.18), g2b(0.0, 0.0, 0.49), m["concrete_dark"], bevel=0.008)
    b.add_box("DrainCollarW", (0.18, 0.08, 0.80), g2b(-0.49, 0.0, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("DrainCollarE", (0.18, 0.08, 0.80), g2b(0.49, 0.0, 0.0), m["concrete_dark"], bevel=0.008)
    b.add_box("DrainSumpFloor", (0.86, 0.04, 0.86), g2b(0.0, -0.05, 0.0), m["bakelite"], bevel=0.002)

    b.add_box("GrateFrameN", (0.84, 0.045, 0.06), g2b(0.0, 0.02, -0.39), m["forged_steel"], bevel=0.003)
    b.add_box("GrateFrameS", (0.84, 0.045, 0.06), g2b(0.0, 0.02, 0.39), m["forged_steel"], bevel=0.003)
    b.add_box("GrateFrameW", (0.06, 0.045, 0.72), g2b(-0.39, 0.02, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("GrateFrameE", (0.06, 0.045, 0.72), g2b(0.39, 0.02, 0.0), m["forged_steel"], bevel=0.003)

    for bi in range(13):
        bx = -0.33 + bi * 0.055
        b.add_box(f"GrateBarX_{bi}", (0.028, 0.04, 0.72), g2b(bx, 0.022, 0.0), m["cast_iron_grate"], bevel=0.003)
    for bz in [-0.24, -0.08, 0.08, 0.24]:
        b.add_box(f"GrateCrossZ_{int(bz*100)}", (0.72, 0.036, 0.036), g2b(0.0, 0.020, bz), m["cast_iron_grate"], bevel=0.003)

    # Perimeter anchor lugs & cast-iron collar studs
    for hi in range(28):
        side = hi // 7
        p = -0.36 + (hi % 7) * 0.12
        bx, bz = (-0.42, p) if side == 0 else ((0.42, p) if side == 1 else ((p, -0.42) if side == 2 else (p, 0.42)))
        b.add_hex_bolt(f"DrainBolt_{hi}", 0.012, 0.022, g2b(bx, 0.046, bz), m["rusted_iron"], rot=(0.0, 0.0, 0.0))
    # Subtle snow frost clumps tucked at concrete collar edges
    for ci in range(28):
        ang = ci * math.tau / 28.0
        add_sculpted_snow_mound(b, f"DrainRimSnow_{ci}", 0.24, 0.07, 0.22, g2b(math.cos(ang) * 0.56, 0.01, math.sin(ang) * 0.56), m["snow_drift"], nx=4, nz=4, seed=ci * 0.7)

    b.finalize_and_export(out_path, "StormDrain", cube_size=0.8)


def build_pallet_depot(out_path: str) -> None:
    """Stacked GOST timber pallets + strapped Soviet crates + cleats & hardware (~96 parts)."""
    b = CADBuilder("CourtyardPalletDepot")
    m = organic_mats(b)

    for sz in [-0.72, -0.24, 0.24, 0.72]:
        b.add_box(f"PalletRunner_{int(sz*100)}", (2.36, 0.10, 0.12), g2b(0.0, 0.05, sz), m["wood_planks"], bevel=0.005)
    for bi in range(11):
        bx = -1.10 + bi * 0.22
        b.add_box(f"PalletDeckBoard_{bi}", (0.16, 0.04, 1.66), g2b(bx, 0.125, 0.0), m["wood_planks"], bevel=0.004)
        for sz_n in [-0.72, 0.72]:
            b.add_hex_bolt(f"PalletNail_{bi}_{int(sz_n*100)}", 0.009, 0.014, g2b(bx, 0.148, sz_n), m["rusted_iron"], rot=(0.0, 0.0, 0.0))

    crate_specs = [
        ("BaseCrate_NW", (1.02, 0.68, 0.74), (-0.58, 0.48, -0.40), 2.0, m["enamel_olive"]),
        ("BaseCrate_NE", (1.04, 0.66, 0.74), (0.56, 0.47, -0.38), -1.5, m["wood_planks"]),
        ("BaseCrate_SW", (1.00, 0.64, 0.72), (-0.54, 0.46, 0.40), -1.0, m["wood_planks"]),
        ("BaseCrate_SE", (1.06, 0.70, 0.74), (0.58, 0.49, 0.40), 1.8, m["enamel_olive"]),
        ("TopCrate_W", (0.86, 0.56, 0.78), (-0.36, 1.08, 0.02), 3.0, m["wood_planks"]),
        ("TopCrate_E", (0.88, 0.48, 0.74), (0.48, 1.02, -0.04), -2.5, m["enamel_olive"]),
    ]
    for cname, csz, cpos, cyaw, cmat in crate_specs:
        b.add_box(cname, csz, g2b(cpos[0], cpos[1], cpos[2]), cmat, rot=rot_g2b(0.0, cyaw, 0.0), bevel=0.012)
        for off_s in [-0.26, 0.26]:
            b.add_box(f"{cname}_Strap_{int(off_s*100)}", (0.04, csz[1] + 0.03, csz[2] + 0.03), g2b(cpos[0] + off_s, cpos[1], cpos[2]), m["rusted_iron"], rot=rot_g2b(0.0, cyaw, 0.0), bevel=0.003)
        for cx_l in [-1, 1]:
            for cz_l in [-1, 1]:
                b.add_box(f"{cname}_Bracket_{cx_l}_{cz_l}", (0.10, 0.12, 0.10), g2b(cpos[0] + cx_l * (csz[0] * 0.46), cpos[1] + csz[1] * 0.44, cpos[2] + cz_l * (csz[2] * 0.46)), m["forged_steel"], bevel=0.003)

    for tx in [-1.22, 1.22]:
        for tz in [-0.88, 0.88]:
            b.add_cyl(f"AnchorStake_{int(tx*10)}_{int(tz*10)}", 0.035, 0.24, g2b(tx, 0.12, tz), m["forged_steel"], verts=12)
            b.add_torus(f"AnchorEye_{int(tx*10)}_{int(tz*10)}", 0.055, 0.014, g2b(tx, 0.24, tz), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=14, minor_segs=6)

    b.finalize_and_export(out_path, "PalletDepot", cube_size=1.0)


def build_flagpole_monument(out_path: str) -> None:
    """11.2m monumental tapered Soviet flagpole on octagonal Ural granite/concrete stepped podium (~90 parts)."""
    b = CADBuilder("CourtyardFlagpoleMonument")
    m = organic_mats(b)

    b.add_cyl("PodiumTier1", 1.55, 0.34, g2b(0.0, 0.17, 0.0), m["concrete_dark"], verts=8, bevel=0.018)
    b.add_cyl("PodiumTier2", 1.12, 0.36, g2b(0.0, 0.52, 0.0), m["granite_dark"], verts=8, bevel=0.015)
    b.add_cyl("PodiumCap", 0.72, 0.28, g2b(0.0, 0.84, 0.0), m["concrete_dark"], verts=8, bevel=0.012)
    b.add_cyl("PoleBaseFlange", 0.38, 0.08, g2b(0.0, 1.02, 0.0), m["forged_steel"], verts=24, bevel=0.005)
    for bi in range(16):
        ang = bi * math.tau / 16.0
        b.add_hex_bolt(f"BaseAnchorBolt_{bi}", 0.022, 0.045, g2b(math.cos(ang) * 0.29, 1.08, math.sin(ang) * 0.29), m["brass"], rot=(0.0, 0.0, 0.0))

    # Octagonal curb bollards & bronze edge trims around podium
    for ci in range(8):
        ang = ci * math.tau / 8.0 + math.pi / 8.0
        bx = math.cos(ang) * 1.28
        bz = math.sin(ang) * 1.28
        b.add_cyl(f"PodiumBollard_{ci}", 0.075, 0.42, g2b(bx, 0.52, bz), m["forged_steel"], verts=12)
        b.add_cyl(f"PodiumBollardCap_{ci}", 0.088, 0.045, g2b(bx, 0.75, bz), m["brass"], verts=12)
        b.add_torus(f"BollardChain_{ci}", 0.34, 0.014, g2b(bx * 0.96, 0.62, bz * 0.96), m["rusted_iron"], rot=rot_g2b(90.0, math.degrees(ang), 0.0), major_segs=14, minor_segs=6)

    for gi in range(8):
        ang = gi * math.tau / 8.0
        b.add_box(f"GussetFin_{gi}", (0.036, 0.54, 0.22), g2b(math.cos(ang) * 0.18, 1.32, math.sin(ang) * 0.18), m["forged_steel"], rot=rot_g2b(0.0, math.degrees(-ang), 0.0), bevel=0.004)

    b.add_cone("MastStage1", 0.115, 0.095, 3.60, g2b(0.0, 2.86, 0.0), m["forged_steel"], verts=28, bevel=0.003)
    b.add_cyl("CollarJoint1", 0.118, 0.14, g2b(0.0, 4.66, 0.0), m["brass"], verts=24)
    b.add_cone("MastStage2", 0.092, 0.072, 3.40, g2b(0.0, 6.36, 0.0), m["forged_steel"], verts=24, bevel=0.003)
    b.add_cyl("CollarJoint2", 0.092, 0.12, g2b(0.0, 8.06, 0.0), m["brass"], verts=24)
    b.add_cone("MastStage3", 0.070, 0.052, 2.85, g2b(0.0, 9.48, 0.0), m["forged_steel"], verts=24, bevel=0.002)

    # Joint flange bolt rings
    for jy, jr in [(4.66, 0.125), (8.06, 0.098)]:
        for bi in range(8):
            ba = bi * math.tau / 8.0
            b.add_hex_bolt(f"JointBolt_{int(jy*10)}_{bi}", 0.012, 0.025, g2b(math.cos(ba) * jr, jy, math.sin(ba) * jr), m["forged_steel"], rot=(0.0, ba, math.pi * 0.5))

    # Flag hoist rings along upper staff
    for ri in range(10):
        b.add_torus(f"HoistRing_{ri}", 0.078, 0.010, g2b(0.04, 8.65 + ri * 0.21, 0.0), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=16, minor_segs=6)

    b.add_box("HalyardCleat", (0.05, 0.24, 0.09), g2b(0.13, 1.65, 0.0), m["brass"], bevel=0.003)
    b.add_cyl("HalyardLineA", 0.008, 8.95, g2b(0.10, 6.15, 0.0), m["boom_white"], verts=8)
    b.add_cyl("TopPulleyTruck", 0.10, 0.16, g2b(0.0, 10.92, 0.0), m["brass"], verts=20)
    b.add_cyl("FinialSpireBase", 0.13, 0.12, g2b(0.0, 11.06, 0.0), m["brass"], verts=20)
    b.add_cone("FinialNeedle", 0.055, 0.008, 0.42, g2b(0.0, 11.30, 0.0), m["brass"], verts=16)

    b.finalize_and_export(out_path, "FlagpoleMonument", cube_size=1.0)


def build_windsock_mast(out_path: str) -> None:
    """7.6m guyed steel lattice meteorological/radiation windsock mast (~95 parts)."""
    b = CADBuilder("CourtyardWindsockMast")
    m = organic_mats(b)

    b.add_box("MastFootPlinth", (0.96, 0.36, 0.96), g2b(0.0, 0.18, 0.0), m["concrete_dark"], bevel=0.015)
    b.add_box("MastSteelBase", (0.68, 0.06, 0.68), g2b(0.0, 0.39, 0.0), m["forged_steel"], bevel=0.005)
    for bx in [-0.24, 0.24]:
        for bz in [-0.24, 0.24]:
            b.add_hex_bolt(f"WindsockBaseBolt_{int(bx*100)}_{int(bz*100)}", 0.022, 0.04, g2b(bx, 0.44, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    tiers = 6
    for ti in range(tiers):
        y0 = 0.40 + ti * 1.0
        y1 = y0 + 1.0
        ym = (y0 + y1) * 0.5
        r = 0.24 - ti * 0.022
        bmat = m["alarm_red"] if (ti % 2 == 0) else m["boom_white"]
        for li in range(3):
            ang = li * math.tau / 3.0
            b.add_cyl(f"LatLeg_{ti}_{li}", 0.032, 1.04, g2b(math.cos(ang) * r, ym, math.sin(ang) * r), bmat, verts=10)
            b.add_cyl(f"LatCollar_{ti}_{li}", 0.042, 0.06, g2b(math.cos(ang) * r, y1, math.sin(ang) * r), m["forged_steel"], verts=10)
        for ri in range(3):
            a0 = ri * math.tau / 3.0
            a1 = (ri + 1) * math.tau / 3.0
            mx = 0.5 * (math.cos(a0) + math.cos(a1)) * r
            mz = 0.5 * (math.sin(a0) + math.sin(a1)) * r
            rot_y = -math.degrees((a0 + a1) * 0.5 + math.pi * 0.5)
            b.add_box(f"LatRing_{ti}_{ri}", (r * 1.72, 0.03, 0.03), g2b(mx, y1, mz), m["forged_steel"], rot=rot_g2b(0.0, rot_y, 0.0), bevel=0.002)
            b.add_box(f"LatDiag_{ti}_{ri}", (r * 1.72, 0.022, 0.022), g2b(mx, ym, mz), m["rusted_iron"], rot=rot_g2b(0.0, rot_y, 45.0 if (ti + ri) % 2 == 0 else -45.0), bevel=0.002)

    b.add_cyl("UpperPole", 0.045, 1.45, g2b(0.0, 7.05, 0.0), m["forged_steel"], verts=18)
    b.add_box("SwivelYokeArm", (0.48, 0.05, 0.05), g2b(0.24, 7.25, 0.0), m["hazard_yellow"], bevel=0.003)
    b.add_torus("WindsockGimbalRing", 0.34, 0.018, g2b(0.52, 7.25, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), major_segs=28, minor_segs=8)
    for si in range(4):
        ang = si * math.tau / 4.0
        b.add_cyl(f"GimbalSpoke_{si}", 0.010, 0.34, g2b(0.46, 7.25 + math.sin(ang) * 0.17, math.cos(ang) * 0.17), m["forged_steel"], verts=8)

    # Cross anemometer sensor arms + 4 wind cups + junction box
    b.add_box("AnemoArmX", (0.76, 0.025, 0.025), g2b(0.0, 7.56, 0.0), m["forged_steel"], bevel=0.002)
    b.add_box("AnemoArmZ", (0.025, 0.025, 0.76), g2b(0.0, 7.56, 0.0), m["forged_steel"], bevel=0.002)
    for cx, cz in [(-0.38, 0.0), (0.38, 0.0), (0.0, -0.38), (0.0, 0.38)]:
        b.add_cyl(f"AnemoCup_{int(cx*10)}_{int(cz*10)}", 0.048, 0.055, g2b(cx, 7.56, cz), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)

    b.add_cyl("BeaconBase", 0.075, 0.06, g2b(0.0, 7.80, 0.0), m["forged_steel"], verts=14)
    b.add_cyl("BeaconDome", 0.060, 0.11, g2b(0.0, 7.88, 0.0), m["beacon_red"], verts=16)
    b.add_box("MastJuncBox", (0.24, 0.32, 0.18), g2b(0.0, 1.55, 0.24), m["enamel_olive"], bevel=0.005)
    for bi in range(4):
        b.add_hex_bolt(f"JuncBolt_{bi}", 0.010, 0.02, g2b(-0.08 + (bi % 2) * 0.16, 1.44 + (bi // 2) * 0.22, 0.335), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    b.finalize_and_export(out_path, "WindsockMast", cube_size=1.0)


def build_prop_oil_drum(out_path: str) -> None:
    """200L Soviet ribbed steel drum (radius 0.295m, height 0.88m, ~88 parts), centered at (0,0,0)."""
    b = CADBuilder("PropOilDrum")
    m = organic_mats(b)

    b.add_cyl("DrumShellMain", 0.285, 0.85, g2b(0.0, 0.0, 0.0), m["enamel_olive"], verts=36, bevel=0.006)
    b.add_torus("ChimeTop", 0.286, 0.015, g2b(0.0, 0.425, 0.0), m["rusted_iron"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=36, minor_segs=8)
    b.add_torus("ChimeBot", 0.286, 0.015, g2b(0.0, -0.425, 0.0), m["rusted_iron"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=36, minor_segs=8)
    for hy in [-0.26, -0.135, 0.135]:
        b.add_torus(f"RollingRib_{int(hy*100)}", 0.289, 0.013, g2b(0.0, hy, 0.0), m["enamel_olive"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=36, minor_segs=8)
    b.add_cyl("DrumHazardBand", 0.288, 0.13, g2b(0.0, 0.28, 0.0), m["hazard_yellow"], verts=36, bevel=0.002)
    b.add_cyl("BungLarge", 0.036, 0.024, g2b(0.14, 0.432, 0.0), m["brass"], verts=16)
    b.add_hex_bolt("BungLargeNut", 0.022, 0.016, g2b(0.14, 0.445, 0.0), m["forged_steel"], rot=(0.0, 0.0, 0.0))
    b.add_cyl("BungSmall", 0.020, 0.022, g2b(-0.15, 0.432, 0.06), m["brass"], verts=14)
    b.add_box("LidSeamBar", (0.48, 0.010, 0.024), g2b(0.0, 0.426, 0.0), m["rusted_iron"], bevel=0.002)
    b.add_box("BotSeamBar", (0.48, 0.010, 0.024), g2b(0.0, -0.426, 0.0), m["rusted_iron"], bevel=0.002)

    # Top & bottom chime clamp rivets (36 x 2 = 72 hardware rivets)
    for ri in range(36):
        ang = ri * math.tau / 36.0
        b.add_hex_bolt(f"TopChimeRivet_{ri}", 0.007, 0.016, g2b(math.cos(ang) * 0.286, 0.41, math.sin(ang) * 0.286), m["forged_steel"], rot=(0.0, ang, math.pi * 0.5))
        b.add_hex_bolt(f"BotChimeRivet_{ri}", 0.007, 0.016, g2b(math.cos(ang) * 0.286, -0.41, math.sin(ang) * 0.286), m["rusted_iron"], rot=(0.0, ang, math.pi * 0.5))

    b.finalize_and_export(out_path, "PropOilDrum", cube_size=0.6)


def build_prop_traffic_cone(out_path: str) -> None:
    """Soviet rubber-base safety cone (0.38m x 0.38m base, height 0.68m, ~84 parts), centered at (0,0,0)."""
    b = CADBuilder("PropTrafficCone")
    m = organic_mats(b)

    b.add_box("ConeRubberBase", (0.38, 0.055, 0.38), g2b(0.0, -0.312, 0.0), m["rubber_tire"], bevel=0.012)
    for rx in [-0.15, 0.15]:
        for rz in [-0.15, 0.15]:
            b.add_cyl(f"BaseFootPad_{int(rx*100)}_{int(rz*100)}", 0.032, 0.022, g2b(rx, -0.328, rz), m["rubber_tire"], verts=14)
    # Anti-slip tread ribs around rubber collar
    for ti in range(24):
        ang = ti * math.tau / 24.0
        b.add_box(f"CollarLug_{ti}", (0.018, 0.035, 0.025), g2b(math.cos(ang) * 0.168, -0.27, math.sin(ang) * 0.168), m["rubber_tire"], rot=rot_g2b(0.0, -math.degrees(ang), 0.0), bevel=0.002)

    b.add_cone("ConeBodyLower", 0.158, 0.118, 0.16, g2b(0.0, -0.18, 0.0), m["alarm_red"], verts=24)
    b.add_cone("ConeWhiteCollar1", 0.119, 0.095, 0.10, g2b(0.0, -0.05, 0.0), m["boom_white"], verts=24)
    b.add_cone("ConeBodyMid", 0.096, 0.078, 0.08, g2b(0.0, 0.04, 0.0), m["alarm_red"], verts=24)
    b.add_cone("ConeWhiteCollar2", 0.079, 0.058, 0.085, g2b(0.0, 0.122, 0.0), m["boom_white"], verts=24)
    b.add_cone("ConeBodyTop", 0.059, 0.036, 0.155, g2b(0.0, 0.242, 0.0), m["alarm_red"], verts=24)
    b.add_torus("ConeTopRing", 0.036, 0.009, g2b(0.0, 0.325, 0.0), m["alarm_red"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=20, minor_segs=6)
    # Fluted vertical reinforcing ridges & reflective collar micro-beads
    for fi in range(12):
        ang = fi * math.tau / 12.0
        b.add_box(f"ConeFlute_{fi}", (0.012, 0.56, 0.012), g2b(math.cos(ang) * 0.10, 0.02, math.sin(ang) * 0.10), m["alarm_red"], rot=rot_g2b(0.0, -math.degrees(ang), 11.5), bevel=0.002)
        b.add_hex_bolt(f"ConeStudLower_{fi}", 0.006, 0.010, g2b(math.cos(ang) * 0.11, -0.05, math.sin(ang) * 0.11), m["hazard_yellow"], rot=(0.0, ang, math.pi * 0.5))
        b.add_hex_bolt(f"ConeStudUpper_{fi}", 0.005, 0.010, g2b(math.cos(ang) * 0.072, 0.12, math.sin(ang) * 0.072), m["hazard_yellow"], rot=(0.0, ang, math.pi * 0.5))
    for bi in range(12):
        ang = bi * math.tau / 12.0
        b.add_hex_bolt(f"BaseWeightStud_{bi}", 0.009, 0.014, g2b(math.cos(ang) * 0.145, -0.28, math.sin(ang) * 0.145), m["rusted_iron"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "PropTrafficCone", cube_size=0.4)


def build_prop_wood_crate(out_path: str) -> None:
    """Slatted Soviet cargo crate (0.84m x 0.56m x 0.58m, ~96 parts), centered at (0,0,0)."""
    b = CADBuilder("PropWoodCrate")
    m = organic_mats(b)

    b.add_box("CrateCore", (0.78, 0.50, 0.52), g2b(0.0, 0.0, 0.0), m["wood_planks"], bevel=0.008)
    for dy in [-0.255, 0.255]:
        for dz in [-0.265, 0.265]:
            b.add_box(f"RailX_{int(dy*100)}_{int(dz*100)}", (0.84, 0.05, 0.05), g2b(0.0, dy, dz), m["wood_planks"], bevel=0.004)
        for dx in [-0.395, 0.395]:
            b.add_box(f"RailZ_{int(dy*100)}_{int(dx*100)}", (0.05, 0.05, 0.48), g2b(dx, dy, 0.0), m["wood_planks"], bevel=0.004)
    for dx in [-0.395, 0.395]:
        for dz in [-0.265, 0.265]:
            b.add_box(f"CornerPost_{int(dx*100)}_{int(dz*100)}", (0.05, 0.46, 0.05), g2b(dx, 0.0, dz), m["wood_planks"], bevel=0.004)
            for by in [-0.245, 0.245]:
                b.add_box(f"IronCorner_{int(dx*100)}_{int(dz*100)}_{int(by*100)}", (0.09, 0.065, 0.09), g2b(dx * 0.96, by, dz * 0.96), m["rusted_iron"], bevel=0.003)
    b.add_box("DiagSlatF", (0.74, 0.055, 0.03), g2b(0.0, 0.0, 0.265), m["wood_planks"], rot=rot_g2b(0.0, 0.0, 32.0), bevel=0.003)
    b.add_box("DiagSlatB", (0.74, 0.055, 0.03), g2b(0.0, 0.0, -0.265), m["wood_planks"], rot=rot_g2b(0.0, 0.0, -32.0), bevel=0.003)
    for lx in [-0.26, 0.0, 0.26]:
        b.add_box(f"TopLidPlank_{int(lx*100)}", (0.23, 0.025, 0.46), g2b(lx, 0.265, 0.0), m["wood_planks"], bevel=0.003)
    for hx in [-0.425, 0.425]:
        b.add_box(f"HandleBracket_{int(hx*100)}", (0.03, 0.06, 0.20), g2b(hx, 0.08, 0.0), m["forged_steel"], bevel=0.002)
        b.add_box(f"DiagSide_{int(hx*100)}", (0.03, 0.05, 0.56), g2b(hx * 0.94, 0.0, 0.0), m["wood_planks"], rot=rot_g2b(36.0, 0.0, 0.0), bevel=0.003)

    # Nail & bolt heads across rails and corner irons
    for ni in range(16):
        nx = -0.34 + (ni % 8) * 0.098
        ny = -0.255 if ni < 8 else 0.255
        b.add_hex_bolt(f"NailFront_{ni}", 0.007, 0.012, g2b(nx, ny, 0.292), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"NailBack_{ni}", 0.007, 0.012, g2b(nx, ny, -0.292), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
    for si in range(12):
        sx = -0.36 if si < 6 else 0.36
        sz = -0.20 + (si % 6) * 0.08
        b.add_hex_bolt(f"NailTop_{si}", 0.007, 0.012, g2b(sx, 0.284, sz), m["rusted_iron"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"NailBot_{si}", 0.007, 0.012, g2b(sx, -0.284, sz), m["rusted_iron"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "PropWoodCrate", cube_size=0.6)


def build_prop_sawhorse(out_path: str) -> None:
    """Soviet steel & timber road barricade sawhorse (1.42m x 0.88m x 0.56m, ~88 parts), centered at (0,0,0)."""
    b = CADBuilder("PropSawhorse")
    m = organic_mats(b)

    for sx in [-0.54, 0.54]:
        for side_s, fz, ang in [("F", 0.14, -18.0), ("B", -0.14, 18.0)]:
            b.add_box(f"Leg_{int(sx*100)}_{side_s}", (0.048, 0.86, 0.048), g2b(sx, -0.02, fz), m["forged_steel"], rot=rot_g2b(ang, 0.0, 0.0), bevel=0.004)
            b.add_box(f"FootPad_{int(sx*100)}_{side_s}", (0.09, 0.03, 0.09), g2b(sx, -0.425, fz * 1.85), m["rubber_tire"], bevel=0.003)
            b.add_hex_bolt(f"FootBolt_{int(sx*100)}_{side_s}", 0.010, 0.02, g2b(sx, -0.405, fz * 1.85), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"SideBrace_{int(sx*100)}", (0.035, 0.04, 0.42), g2b(sx, -0.18, 0.0), m["rusted_iron"], bevel=0.002)
        b.add_box(f"TopGusset_{int(sx*100)}", (0.075, 0.14, 0.12), g2b(sx, 0.34, 0.0), m["forged_steel"], bevel=0.004)
        for gi in range(4):
            b.add_hex_bolt(f"GussetBolt_{int(sx*100)}_{gi}", 0.009, 0.08, g2b(sx, 0.30 + (gi % 2) * 0.08, -0.03 + (gi // 2) * 0.06), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    for si in range(12):
        seg_w = 1.40 / 12.0
        px = -0.70 + (si + 0.5) * seg_w
        b.add_box(f"TopHazardSeg_{si}", (seg_w - 0.004, 0.18, 0.075), g2b(px, 0.34, 0.0), m["alarm_red"] if si % 2 == 0 else m["boom_white"], bevel=0.004)
    b.add_box("LowerHazardBeam", (1.32, 0.09, 0.05), g2b(0.0, 0.04, 0.0), m["hazard_yellow"], bevel=0.004)
    b.add_box("TopCapChannel", (1.42, 0.024, 0.084), g2b(0.0, 0.435, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("BotCapChannel", (1.42, 0.024, 0.084), g2b(0.0, 0.245, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("LanternMount", (0.14, 0.04, 0.12), g2b(0.0, 0.455, 0.0), m["forged_steel"], bevel=0.003)

    for bi in range(20):
        bx = -0.64 + (bi % 10) * 0.142
        bz = 0.045 if bi < 10 else -0.045
        b.add_hex_bolt(f"BeamRivetTop_{bi}", 0.008, 0.016, g2b(bx, 0.41, bz), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"BeamRivetBot_{bi}", 0.008, 0.016, g2b(bx, 0.27, bz), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))

    b.finalize_and_export(out_path, "PropSawhorse", cube_size=0.8)


def main() -> None:
    os.makedirs(SCRIPT_DIR, exist_ok=True)
    build_snow_berm_long(os.path.join(SCRIPT_DIR, "courtyard_snow_berm_long.glb"))
    build_snow_berm_corner(os.path.join(SCRIPT_DIR, "courtyard_snow_berm_corner.glb"))
    build_plaza_bench(os.path.join(SCRIPT_DIR, "courtyard_plaza_bench.glb"))
    build_sand_bin(os.path.join(SCRIPT_DIR, "courtyard_sand_bin.glb"))
    build_storm_drain(os.path.join(SCRIPT_DIR, "courtyard_storm_drain.glb"))
    build_pallet_depot(os.path.join(SCRIPT_DIR, "courtyard_pallet_depot.glb"))
    build_flagpole_monument(os.path.join(SCRIPT_DIR, "courtyard_flagpole_monument.glb"))
    build_windsock_mast(os.path.join(SCRIPT_DIR, "courtyard_windsock_mast.glb"))
    build_prop_oil_drum(os.path.join(SCRIPT_DIR, "courtyard_prop_oil_drum.glb"))
    build_prop_traffic_cone(os.path.join(SCRIPT_DIR, "courtyard_prop_traffic_cone.glb"))
    build_prop_wood_crate(os.path.join(SCRIPT_DIR, "courtyard_prop_wood_crate.glb"))
    build_prop_sawhorse(os.path.join(SCRIPT_DIR, "courtyard_prop_sawhorse.glb"))
    print("[FORGE_COURTYARD_ORGANIC_OK] All 12 courtyard & Jolt physics GLBs forged!")


if __name__ == "__main__":
    main()
