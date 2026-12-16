"""Blender 5.3 Hard-Surface CAD Forge: RZM-488 Phase 5 Tactile Spaker & Elena Mimic Control Desk.

150+ part beveled industrial CAD assembly in Sector 84 1984 Soviet palette.
Front faces -Y in Blender (+Z in Godot), height along +Z in Blender (+Y in Godot), width along X.
Top height strictly <= 1.15m so the West Observation Booth East panoramic view stays unobstructed!

Layout (2.74m wide x 0.94m deep):
  - Centered low-profile 17" CRT cradle above Zone 2 at Blender (0.0, 0.16, 1.01) -> Godot (0.0, 1.01, -0.16),
    tilted CRT_TILT = -35 deg UPWARD toward Y=1.70m standing eyes.
  - Sloped 12 deg deck: DECK_ORIGIN = (0.0, -0.14, 0.87) -> Godot (0.0, 0.87, 0.14), rot_x = -78 deg.
  - Zone 1 (X=-0.82): CRANE MOVEMENT with 2 stainless quadrant spaker slots (BridgeLever X=-1.11,
    TrolleyLever X=-0.94) + Fine-Jog 4-way green D-pad (X=-0.60).
  - Zone 2 (X=0.00): CHANNEL SEAL with Brass Analog Manometer (-0.125, +0.110), EQUALIZED lamp (+0.035, +0.110),
    2 stacked button wells (X=-0.06), and stainless SnoutSealLever quadrant slot (X=+0.19, Y=-0.045).
  - Zone 3 (X=+0.72): FUEL HANDLING 2x2 numbered button wells (LoadFresh, ExtractSpent, InsertFresh, DropPool).
  - Left Rear Wing: RZM-488 REFUELING CONSOLE plaque (X=-0.98) + 4-Lamp Fresh Magazine Stock Readout (X=-0.50).
  - Right Rear Wing: 4-Channel Elena Mimic Selector panel (X=+0.60) + Hoist Drum window (X=+1.08).
Output: res://assets/models/reactor/rzm_control_desk.glb
"""

import json
import math
import os
import struct
import bpy
import bmesh
from mathutils import Vector, Euler

OUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "rzm_control_desk.glb")
)

bpy.ops.wm.read_factory_settings(use_empty=True)
col = bpy.context.scene.collection


def make_mat(name, rgba, metallic=0.65, roughness=0.46):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat


MAT_SOVIET_OLIVE = make_mat("mat_soviet_olive", (0.16, 0.23, 0.19, 1.0), 0.34, 0.48)
MAT_DARK_STEEL = make_mat("mat_dark_steel", (0.09, 0.10, 0.11, 1.0), 0.84, 0.42)
MAT_CAST_IRON = make_mat("mat_cast_iron", (0.06, 0.065, 0.07, 1.0), 0.82, 0.54)
MAT_STAINLESS = make_mat("mat_stainless_steel", (0.58, 0.62, 0.64, 1.0), 0.90, 0.28)
MAT_RZM_YELLOW = make_mat("mat_rzm_yellow", (0.72, 0.48, 0.06, 1.0), 0.26, 0.48)
MAT_BRASS = make_mat("mat_brass", (0.64, 0.48, 0.16, 1.0), 0.86, 0.30)
MAT_ALARM_RED = make_mat("mat_alarm_red", (0.64, 0.09, 0.08, 1.0), 0.25, 0.42)
MAT_BAKELITE = make_mat("mat_bakelite", (0.045, 0.045, 0.048, 1.0), 0.08, 0.34)
MAT_PLAQUE = make_mat("mat_plaque", (0.10, 0.12, 0.11, 1.0), 0.35, 0.76)

PART_COUNT = 0


def finalize_obj(obj, mat, bevel_width=0.004, segments=2):
    global PART_COUNT
    PART_COUNT += 1
    obj.data.materials.append(mat)
    if bevel_width > 0.0:
        bev = obj.modifiers.new(name="Bevel", type="BEVEL")
        bev.width = bevel_width
        bev.segments = segments
        bev.limit_method = "ANGLE"
        bev.angle_limit = math.radians(32.0)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True
    return obj


def add_box(name, size, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.004):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


def add_cyl(name, radius, depth, loc, mat, rot=(0.0, 0.0, 0.0), verts=24, parent=None, bevel=0.003):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=verts,
        radius1=radius,
        radius2=radius,
        depth=depth,
    )
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    if parent:
        obj.parent = parent
    return finalize_obj(obj, mat, bevel_width=bevel)


root = bpy.data.objects.new("RZM488_ControlDesk", None)
col.objects.link(root)

# ============================================================================
# 1. BASE KICKPLATE, TWIN PEDESTAL CABINETS & LOUVERED SERVICE HATCHES (2.74m wide)
# ============================================================================
add_box("Desk_BasePlinth", (2.68, 0.88, 0.07), (0.0, 0.02, 0.035), MAT_CAST_IRON, parent=root, bevel=0.006)
for fx in (-1.24, -0.52, 0.52, 1.24):
    for fy in (-0.36, 0.40):
        add_cyl(f"Desk_LevelPad_{fx:.2f}_{fy:.2f}", 0.038, 0.03, (fx, fy, 0.015), MAT_DARK_STEEL, verts=12, parent=root, bevel=0.002)

for side_tag, px in (("L", -0.92), ("R", 0.92)):
    add_box(f"Desk_PedestalBody_{side_tag}", (0.80, 0.82, 0.67), (px, 0.03, 0.405), MAT_SOVIET_OLIVE, parent=root, bevel=0.008)
    hatch_y = -0.39
    add_box(f"Desk_HatchFrame_{side_tag}", (0.62, 0.024, 0.51), (px, hatch_y, 0.405), MAT_DARK_STEEL, parent=root, bevel=0.004)
    for li in range(5):
        lz = 0.24 + li * 0.075
        add_box(f"Desk_HatchLouver_{side_tag}_{li}", (0.48, 0.022, 0.032), (px, hatch_y - 0.010, lz), MAT_SOVIET_OLIVE, rot=(math.radians(24.0), 0.0, 0.0), parent=root, bevel=0.002)
    add_box(f"Desk_HatchLatch_{side_tag}", (0.045, 0.025, 0.08), (px + 0.24, hatch_y - 0.015, 0.44), MAT_STAINLESS, parent=root, bevel=0.002)
    for bx_s in (-0.27, 0.27):
        for bz_s in (-0.22, 0.22):
            add_cyl(f"Desk_HatchBolt_{side_tag}_{bx_s:.2f}_{bz_s:.2f}", 0.010, 0.018, (px + bx_s, hatch_y - 0.012, 0.405 + bz_s), MAT_CAST_IRON, rot=(math.pi * 0.5, 0.0, 0.0), verts=6, parent=root, bevel=0.001)

# Center knee-well modesty panel & cable conduit trough
add_box("Desk_ModestyPanel", (1.06, 0.14, 0.65), (0.0, 0.24, 0.395), MAT_DARK_STEEL, parent=root, bevel=0.005)
add_cyl("Desk_CableConduit", 0.044, 0.65, (0.0, 0.34, 0.395), MAT_CAST_IRON, verts=16, parent=root, bevel=0.003)
add_cyl("Desk_ConduitCollar", 0.065, 0.04, (0.0, 0.34, 0.10), MAT_STAINLESS, verts=16, parent=root, bevel=0.002)

# ============================================================================
# 2. MAIN APRON, BAKELITE WRIST BOLSTER & SLOPED OPERATOR DECK (12 deg UPWARD)
# ============================================================================
add_box("Desk_MainApron", (2.74, 0.92, 0.12), (0.0, 0.01, 0.79), MAT_SOVIET_OLIVE, parent=root, bevel=0.008)
add_box("Desk_ApronTrimFront", (2.76, 0.04, 0.09), (0.0, -0.45, 0.79), MAT_DARK_STEEL, parent=root, bevel=0.004)
add_box("Desk_WristBolster", (2.70, 0.06, 0.045), (0.0, -0.46, 0.845), MAT_BAKELITE, parent=root, bevel=0.008)
for sx in (-1.375, 1.375):
    add_box(f"Desk_SideBumper_{sx:.2f}", (0.035, 0.94, 0.08), (sx, 0.01, 0.81), MAT_RZM_YELLOW, parent=root, bevel=0.004)

DECK_SLOPE_RAD = math.radians(12.0)
DECK_ORIGIN = Vector((0.0, -0.14, 0.87))
DECK_ROT = Euler((DECK_SLOPE_RAD, 0.0, 0.0), "XYZ")
DECK_MAT = DECK_ROT.to_matrix()

add_box("Desk_SlopedDeck", (2.68, 0.58, 0.045), DECK_ORIGIN, MAT_DARK_STEEL, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.006)

# ============================================================================
# 3. CENTERED LOW-PROFILE 17" CRT CRADLE (X=0.0, Y=0.16, Z=1.01, TILT -35 deg)
# ============================================================================
CRT_X = 0.0
CRT_Y = 0.16
CRT_Z = 1.01
CRT_TILT = math.radians(-35.0)
CRT_CENTER = Vector((CRT_X, CRT_Y, CRT_Z))
CRT_ROT = Euler((CRT_TILT, 0.0, 0.0), "XYZ")
CRT_MAT = CRT_ROT.to_matrix()

add_box("Desk_CRTCradleBase", (0.50, 0.24, 0.06), (CRT_X, 0.22, 0.88), MAT_CAST_IRON, parent=root, bevel=0.004)
for cy_x in (-0.21, 0.21):
    add_box(f"Desk_CRTCradleSide_{cy_x:.2f}", (0.04, 0.14, 0.14), (CRT_X + cy_x, 0.22, 0.96), MAT_SOVIET_OLIVE, parent=root, bevel=0.003)

add_box("Desk_CRTHousing", (0.49, 0.16, 0.36), CRT_CENTER + CRT_MAT @ Vector((0.0, 0.10, 0.0)), MAT_SOVIET_OLIVE, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.006)
for rib_i in range(3):
    add_box(f"Desk_CRTRearRib_{rib_i}", (0.38, 0.020, 0.032), CRT_CENTER + CRT_MAT @ Vector((0.0, 0.185, -0.07 + rib_i * 0.07)), MAT_CAST_IRON, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)
add_box("Desk_CRTBackplate", (0.44, 0.02, 0.32), CRT_CENTER + CRT_MAT @ Vector((0.0, 0.015, 0.0)), MAT_CAST_IRON, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)

add_box("Desk_CRTBezelTop", (0.464, 0.026, 0.022), CRT_CENTER + CRT_MAT @ Vector((0.0, -0.006, 0.161)), MAT_BAKELITE, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)
add_box("Desk_CRTBezelBot", (0.464, 0.026, 0.024), CRT_CENTER + CRT_MAT @ Vector((0.0, -0.006, -0.162)), MAT_BAKELITE, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)
add_box("Desk_CRTBezelL", (0.022, 0.026, 0.304), CRT_CENTER + CRT_MAT @ Vector((-0.221, -0.006, 0.0)), MAT_BAKELITE, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)
add_box("Desk_CRTBezelR", (0.022, 0.026, 0.304), CRT_CENTER + CRT_MAT @ Vector((0.221, -0.006, 0.0)), MAT_BAKELITE, rot=(CRT_TILT, 0.0, 0.0), parent=root, bevel=0.002)
for ki, kx in enumerate((-0.15, 0.15)):
    add_cyl(f"Desk_CRTKnob_{ki}", 0.013, 0.018, CRT_CENTER + CRT_MAT @ Vector((kx, -0.020, -0.163)), MAT_STAINLESS, rot=(math.pi * 0.5 + CRT_TILT, 0.0, 0.0), verts=14, parent=root, bevel=0.002)


# ============================================================================
# 4. 3-ZONE ENGLISH DECK + REAL STAINLESS QUADRANT SPAKER LEVER SLOTS
# ============================================================================
def deck_pt(dx, dy, dz):
    return DECK_ORIGIN + DECK_MAT @ Vector((dx, dy, dz))


def add_spaker_quadrant_slot(slot_name, sx, sy, accent_mat):
    """Build a real recessed stainless quadrant slot bezel with slotted rails, ticks, and corner bolts."""
    # Cast-iron outer mounting well
    add_box(f"{slot_name}_WellBase", (0.115, 0.255, 0.018), deck_pt(sx, sy, 0.032), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.003)
    # Brushed stainless left & right slotted arch cheeks leaving a clean 0.024m center slot channel!
    for cside, cx_off in (("L", -0.030), ("R", 0.030)):
        add_box(f"{slot_name}_Rail_{cside}", (0.036, 0.228, 0.014), deck_pt(sx + cx_off, sy, 0.044), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)
    # Top & bottom end stop plates
    for eside, ey_off in (("Top", 0.104), ("Bot", -0.104)):
        add_box(f"{slot_name}_Stop_{eside}", (0.096, 0.020, 0.014), deck_pt(sx, sy + ey_off, 0.044), accent_mat, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)
    # Dark interior slot recess floor + center neutral detent notch bar
    add_box(f"{slot_name}_SlotChannel", (0.026, 0.192, 0.006), deck_pt(sx, sy, 0.038), MAT_BAKELITE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.001)
    add_box(f"{slot_name}_DetentTick", (0.088, 0.008, 0.004), deck_pt(sx, sy, 0.052), MAT_ALARM_RED if accent_mat == MAT_RZM_YELLOW else MAT_RZM_YELLOW, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.001)
    # 4 corner hex screws
    for bx_o in (-0.046, 0.046):
        for by_o in (-0.114, 0.114):
            add_cyl(f"{slot_name}_Bolt_{bx_o:.3f}_{by_o:.3f}", 0.005, 0.008, deck_pt(sx + bx_o, sy + by_o, 0.046), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=6, parent=root, bevel=0.001)


# ZONE 1 (X = -0.82, width 0.86m): CRANE MOVEMENT (BridgeLever + TrolleyLever + Fine-Jog D-Pad)
Z1_X = -0.82
add_box("Desk_Zone1Panel", (0.86, 0.40, 0.020), deck_pt(Z1_X, -0.02, 0.024), MAT_DARK_STEEL, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_Zone1Plaque", (0.82, 0.058, 0.012), deck_pt(Z1_X, 0.215, 0.028), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)

add_spaker_quadrant_slot("Desk_SlotBridge", -1.11, 0.005, MAT_RZM_YELLOW)
add_spaker_quadrant_slot("Desk_SlotTrolley", -0.94, 0.005, MAT_RZM_YELLOW)
add_box("Desk_LeverLblBridge", (0.115, 0.036, 0.008), deck_pt(-1.11, -0.155, 0.034), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.001)
add_box("Desk_LeverLblTrolley", (0.115, 0.036, 0.008), deck_pt(-0.94, -0.155, 0.034), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.001)

DPAD_CX = -0.60
DPAD_OFFS = (
    ("Forward", 0.0, 0.105),
    ("Backward", 0.0, -0.105),
    ("Left", -0.110, 0.0),
    ("Right", 0.110, 0.0),
)
for b_name, bx_o, by_o in DPAD_OFFS:
    add_box(f"Desk_BtnBezel_{b_name}", (0.100, 0.098, 0.018), deck_pt(DPAD_CX + bx_o, -0.02 + by_o, 0.036), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.003)
    add_box(f"Desk_BtnCollar_{b_name}", (0.090, 0.088, 0.010), deck_pt(DPAD_CX + bx_o, -0.02 + by_o, 0.044), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)
add_cyl("Desk_DPadCenterCap", 0.028, 0.016, deck_pt(DPAD_CX, -0.02, 0.038), MAT_BAKELITE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=16, parent=root, bevel=0.002)

# ZONE 2 (X = 0.00, width 0.62m): CHANNEL SEAL + Manometer + EQUALIZED + Buttons + SnoutSealLever
Z2_X = 0.00
add_box("Desk_Zone2Panel", (0.62, 0.40, 0.020), deck_pt(Z2_X, -0.02, 0.024), MAT_DARK_STEEL, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_Zone2Plaque", (0.58, 0.056, 0.012), deck_pt(Z2_X, 0.215, 0.028), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)

# Brass Analog Manometer well at (-0.135, +0.110)
add_cyl("Desk_ManometerBrassBezel", 0.066, 0.024, deck_pt(-0.135, 0.110, 0.038), MAT_BRASS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=28, parent=root, bevel=0.003)
add_cyl("Desk_ManometerInnerRim", 0.056, 0.026, deck_pt(-0.135, 0.110, 0.039), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=28, parent=root, bevel=0.002)
for mi in range(4):
    mang = mi * math.pi * 0.5 + math.pi * 0.25
    add_cyl(f"Desk_ManometerScrew_{mi}", 0.005, 0.008, deck_pt(-0.135 + math.cos(mang) * 0.060, 0.110 + math.sin(mang) * 0.060, 0.052), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=8, parent=root, bevel=0.001)

# EQUALIZED jewel lamp bezel at (+0.025, +0.110)
add_cyl("Desk_EqLampBezel", 0.036, 0.024, deck_pt(0.025, 0.110, 0.040), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=18, parent=root, bevel=0.003)
add_cyl("Desk_EqLampRing", 0.028, 0.028, deck_pt(0.025, 0.110, 0.042), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=18, parent=root, bevel=0.002)
add_box("Desk_EqLampPlaque", (0.145, 0.038, 0.010), deck_pt(0.025, 0.052, 0.034), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)

# 2 Stacked Button Bezels at X = -0.06
add_box("Desk_BtnGuard_ClampSeal", (0.228, 0.088, 0.016), deck_pt(-0.06, -0.015, 0.035), MAT_RZM_YELLOW, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.003)
add_box("Desk_BtnBezel_ClampSeal", (0.208, 0.076, 0.018), deck_pt(-0.06, -0.015, 0.041), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)
add_box("Desk_BtnBezel_UnclampRaise", (0.208, 0.076, 0.018), deck_pt(-0.06, -0.125, 0.036), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.003)
add_box("Desk_BtnCollar_UnclampRaise", (0.194, 0.068, 0.010), deck_pt(-0.06, -0.125, 0.044), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)

# SnoutSealLever Stainless Quadrant Slot at X = +0.195, Y = -0.005
add_spaker_quadrant_slot("Desk_SlotSnoutSeal", 0.195, -0.005, MAT_ALARM_RED)
add_box("Desk_LeverLblSnoutSeal", (0.125, 0.036, 0.008), deck_pt(0.195, -0.165, 0.034), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.001)

# ZONE 3 (X = +0.76, width 0.54m): FUEL HANDLING 2x2 Numbered Button Bezels
Z3_X = 0.76
add_box("Desk_Zone3Panel", (0.52, 0.40, 0.020), deck_pt(Z3_X, -0.02, 0.024), MAT_DARK_STEEL, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_Zone3Plaque", (0.48, 0.058, 0.012), deck_pt(Z3_X, 0.215, 0.028), MAT_PLAQUE, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)
Z3_BTNS = (
    ("LoadFresh", -0.115, 0.075),
    ("ExtractSpent", 0.115, 0.075),
    ("InsertFresh", -0.115, -0.065),
    ("DropPool", 0.115, -0.065),
)
for zname, zx_o, zy_o in Z3_BTNS:
    add_box(f"Desk_BtnBezel_{zname}", (0.176, 0.108, 0.018), deck_pt(Z3_X + zx_o, -0.02 + zy_o, 0.036), MAT_CAST_IRON, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.003)
    add_box(f"Desk_BtnCollar_{zname}", (0.164, 0.098, 0.010), deck_pt(Z3_X + zx_o, -0.02 + zy_o, 0.044), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), parent=root, bevel=0.002)

# ============================================================================
# 5. LEFT REAR WING (RZM PLAQUE + 4-LAMP FRESH STOCK READOUT)
#    & RIGHT REAR WING (4-CHANNEL ELENA MIMIC SELECTOR + HOIST DRUM)
# ============================================================================
add_box("Desk_WingLeft", (1.02, 0.26, 0.14), (-0.80, 0.24, 0.94), MAT_SOVIET_OLIVE, parent=root, bevel=0.006)
add_box("Desk_WingRight", (1.02, 0.26, 0.14), (0.80, 0.24, 0.94), MAT_SOVIET_OLIVE, parent=root, bevel=0.006)

# Left wing: RZM-488 REFUELING CONSOLE plaque at X = -1.00
HDR_TILT = math.radians(-24.0)
HDR_CENTER = Vector((-1.00, 0.16, 1.045))
HDR_ROT = Euler((HDR_TILT, 0.0, 0.0), "XYZ")
HDR_MAT = HDR_ROT.to_matrix()
add_box("Desk_HeaderBacking", (0.56, 0.022, 0.125), HDR_CENTER + HDR_MAT @ Vector((0.0, 0.011, 0.0)), MAT_DARK_STEEL, rot=(HDR_TILT, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_HeaderPlaque", (0.52, 0.018, 0.105), HDR_CENTER, MAT_PLAQUE, rot=(HDR_TILT, 0.0, 0.0), parent=root, bevel=0.003)
for rx in (-0.23, 0.23):
    for rz in (-0.038, 0.038):
        add_cyl(f"Desk_HeaderRivet_{rx:.2f}_{rz:.2f}", 0.007, 0.012, HDR_CENTER + HDR_MAT @ Vector((rx, -0.010, rz)), MAT_STAINLESS, rot=(math.pi * 0.5 + HDR_TILT, 0.0, 0.0), verts=8, parent=root, bevel=0.001)

# Left inner wing (X = -0.49): Fresh Magazine 4-Lamp Stock Readout Panel tilted -26 deg
STK_TILT = math.radians(-26.0)
STK_CENTER = Vector((-0.49, 0.16, 1.045))
STK_MAT = Euler((STK_TILT, 0.0, 0.0), "XYZ").to_matrix()
add_box("Desk_StockPanelBase", (0.40, 0.026, 0.145), STK_CENTER + STK_MAT @ Vector((0.0, 0.012, 0.0)), MAT_DARK_STEEL, rot=(STK_TILT, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_StockHeaderPlaque", (0.36, 0.012, 0.030), STK_CENTER + STK_MAT @ Vector((0.0, -0.004, 0.048)), MAT_PLAQUE, rot=(STK_TILT, 0.0, 0.0), parent=root, bevel=0.002)
for si in range(4):
    lx_o = -0.12 + si * 0.062
    add_cyl(f"Desk_StockLampBezel_{si}", 0.018, 0.018, STK_CENTER + STK_MAT @ Vector((lx_o, -0.008, 0.0)), MAT_CAST_IRON, rot=(math.pi * 0.5 + STK_TILT, 0.0, 0.0), verts=14, parent=root, bevel=0.002)
add_cyl("Desk_RestockWarnBezel", 0.020, 0.020, STK_CENTER + STK_MAT @ Vector((0.145, -0.008, 0.0)), MAT_ALARM_RED, rot=(math.pi * 0.5 + STK_TILT, 0.0, 0.0), verts=14, parent=root, bevel=0.002)

# Right inner wing (X = +0.58): 4-Channel Elena Mimic Selector Panel tilted -26 deg (top <= 1.13m!)
ELN_TILT = math.radians(-26.0)
ELN_CENTER = Vector((0.58, 0.16, 1.045))
ELN_MAT = Euler((ELN_TILT, 0.0, 0.0), "XYZ").to_matrix()
add_box("Desk_ElenaMimicBase", (0.56, 0.028, 0.155), ELN_CENTER + ELN_MAT @ Vector((0.0, 0.012, 0.0)), MAT_DARK_STEEL, rot=(ELN_TILT, 0.0, 0.0), parent=root, bevel=0.004)
add_box("Desk_ElenaMimicHeader", (0.50, 0.012, 0.028), ELN_CENTER + ELN_MAT @ Vector((0.0, -0.004, 0.054)), MAT_PLAQUE, rot=(ELN_TILT, 0.0, 0.0), parent=root, bevel=0.002)
for ci in range(4):
    cx_o = -0.195 + ci * 0.130
    add_box(f"Desk_ElenaBtnBezel_{ci}", (0.105, 0.016, 0.052), ELN_CENTER + ELN_MAT @ Vector((cx_o, -0.006, -0.008)), MAT_CAST_IRON, rot=(ELN_TILT, 0.0, 0.0), parent=root, bevel=0.002)
    add_cyl(f"Desk_ElenaJewelBezel_{ci}", 0.013, 0.014, ELN_CENTER + ELN_MAT @ Vector((cx_o, -0.007, -0.048)), MAT_STAINLESS, rot=(math.pi * 0.5 + ELN_TILT, 0.0, 0.0), verts=12, parent=root, bevel=0.001)

# Right outer wing (X = +1.08): Hoist Drum casing + viewing window
add_cyl("Desk_HoistDrumCasing", 0.090, 0.28, (1.08, 0.22, 1.02), MAT_CAST_IRON, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.004)
add_cyl("Desk_HoistDrumFlangeL", 0.108, 0.020, (0.93, 0.22, 1.02), MAT_SOVIET_OLIVE, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.003)
add_cyl("Desk_HoistDrumFlangeR", 0.108, 0.020, (1.23, 0.22, 1.02), MAT_SOVIET_OLIVE, rot=(0.0, math.pi * 0.5, 0.0), verts=24, parent=root, bevel=0.003)
add_box("Desk_HoistDrumWindow", (0.22, 0.03, 0.062), (1.08, 0.130, 1.02), MAT_BAKELITE, parent=root, bevel=0.003)

# Corner hex bolts on Zone 1/2/3 deck sub-panels (12 parts)
for zc_x, zc_hw in ((-0.82, 0.40), (0.00, 0.28), (0.76, 0.23)):
    for sx_b in (-zc_hw, zc_hw):
        for sy_b in (-0.195, 0.155):
            add_cyl(f"Desk_ZoneBolt_{zc_x:.2f}_{sx_b:.2f}_{sy_b:.2f}", 0.006, 0.010, deck_pt(zc_x + sx_b, sy_b, 0.036), MAT_STAINLESS, rot=(DECK_SLOPE_RAD, 0.0, 0.0), verts=6, parent=root, bevel=0.001)


def apply_modifiers_and_project_box_uvs(cube_size=1.0):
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


def _join_objects(objs, target_name, parent_obj):
    if not objs:
        return None
    bpy.context.view_layer.update()
    for o in objs:
        wm = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = wm
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = target_name
    wm_final = joined.matrix_world.copy()
    joined.parent = parent_obj
    joined.matrix_world = wm_final
    return joined


def merge_meshes_for_batching():
    bpy.context.view_layer.update()
    direct_meshes = [ch for ch in root.children if ch.type == "MESH"]
    by_mat = {}
    for obj in direct_meshes:
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, objs in by_mat.items():
        _join_objects(objs, f"RZM_Desk_{mname}", root)


def verify_glb_binary(glb_path):
    with open(glb_path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {glb_path}"
        clen, ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = 0
    missing_tan = 0
    prim_count = 0
    for m in meshes:
        for pr in m.get("primitives", []):
            prim_count += 1
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    ds_count = sum(1 for m in mats if m.get("doubleSided", False))
    print(
        f"[VERIFY-GLB] {os.path.basename(glb_path)}: parts={PART_COUNT} meshes={len(meshes)} prims={prim_count} "
        f"missing_uv={missing_uv} missing_tan={missing_tan} mats={len(mats)} doubleSided={ds_count}"
    )
    assert PART_COUNT >= 120, f"Expected >= 120 CAD parts, got {PART_COUNT}"
    assert missing_uv == 0, f"Missing TEXCOORD_0 on {missing_uv} primitives!"
    assert missing_tan == 0, f"Missing TANGENT on {missing_tan} primitives!"
    assert ds_count == 0, f"Found {ds_count} doubleSided materials!"


apply_modifiers_and_project_box_uvs(cube_size=1.0)
merge_meshes_for_batching()

os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT_PATH,
    export_format="GLB",
    export_yup=True,
    export_apply=True,
    export_texcoords=True,
    export_normals=True,
    export_tangents=True,
    export_materials="EXPORT",
)
verify_glb_binary(OUT_PATH)
print(f"[FORGE] Exported {OUT_PATH} with {PART_COUNT} distinct CAD parts.")
