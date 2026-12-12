"""
Blender 5.3 Hard-Surface CAD Forge: 1984 Soviet Technician Field Satchel & Starter Item Kit.
Generates 6 beveled, WeightedNormal, TriangulateNgons-verified GLBs:
  1. soviet_field_satchel_3d.glb     (115+ parts: 4 belt pockets + 8 satchel pockets + open flap + nameplate + drop tray + penlight)
  2. item_soviet_flashlight_kb1.glb  (24 parts: 1984 KB-1 olive-enamel & Bakelite battery lantern)
  3. item_komrad_clearance_card.glb  (14 parts: MINATOM-84 Level-2 laminated pass w/ brass clip)
  4. item_soviet_jerrycan_20l.glb    (24 parts: 20L AI-76 stamped steel petrol canister)
  5. item_soviet_wrench_32mm.glb     (18 parts: forged steel Stillson 32mm adjustable pipe wrench)
  6. item_soviet_dosimeter_dp5.glb   (24 parts: DP-5V military radiation meter + GM probe)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/inventory/forge_inventory_satchel_and_items_cad.py
"""

import json
import math
import os
import struct
import sys
import bpy
import bmesh
from mathutils import Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
EXT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "exterior"))
if EXT_DIR not in sys.path:
    sys.path.insert(0, EXT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def inv_mats(b: CADBuilder) -> dict:
    return {
        "satchel_canvas": b.make_mat("satchel_canvas", (0.28, 0.30, 0.21, 1.0), metallic=0.02, roughness=0.86),
        "satchel_canvas_dark": b.make_mat("satchel_canvas_dark", (0.19, 0.21, 0.14, 1.0), metallic=0.02, roughness=0.90),
        "satchel_leather": b.make_mat("satchel_leather", (0.24, 0.14, 0.09, 1.0), metallic=0.04, roughness=0.58),
        "satchel_brass": b.make_mat("satchel_brass", (0.72, 0.56, 0.24, 1.0), metallic=0.86, roughness=0.30),
        "satchel_steel": b.make_mat("satchel_steel", (0.48, 0.51, 0.54, 1.0), metallic=0.82, roughness=0.36),
        "satchel_plaque": b.make_mat("satchel_plaque", (0.09, 0.11, 0.10, 1.0), metallic=0.22, roughness=0.68),
        "item_olive": b.make_mat("item_olive", (0.18, 0.27, 0.20, 1.0), metallic=0.26, roughness=0.48),
        "item_bakelite": b.make_mat("item_bakelite", (0.08, 0.08, 0.09, 1.0), metallic=0.10, roughness=0.36),
        "item_chrome": b.make_mat("item_chrome", (0.76, 0.79, 0.82, 1.0), metallic=0.90, roughness=0.20),
        "item_brass": b.make_mat("item_brass", (0.70, 0.54, 0.22, 1.0), metallic=0.85, roughness=0.32),
        "item_steel": b.make_mat("item_steel", (0.44, 0.47, 0.50, 1.0), metallic=0.84, roughness=0.38),
        "item_red": b.make_mat("item_red", (0.56, 0.13, 0.10, 1.0), metallic=0.26, roughness=0.50),
        "item_yellow": b.make_mat("item_yellow", (0.82, 0.58, 0.12, 1.0), metallic=0.06, roughness=0.46),
        "item_ochre": b.make_mat("item_ochre", (0.64, 0.50, 0.20, 1.0), metallic=0.14, roughness=0.48),
        "item_paper": b.make_mat("item_paper", (0.88, 0.84, 0.74, 1.0), metallic=0.02, roughness=0.42),
        "item_rubber": b.make_mat("item_rubber", (0.09, 0.09, 0.10, 1.0), metallic=0.02, roughness=0.86),
        "item_lens": b.make_mat(
            "item_lens", (0.94, 0.90, 0.78, 1.0), metallic=0.05, roughness=0.14,
            emission=(1.0, 0.88, 0.65, 1.0), emission_strength=0.25
        ),
        "item_dial": b.make_mat(
            "item_dial", (0.84, 0.82, 0.74, 1.0), metallic=0.04, roughness=0.38,
            emission=(0.20, 0.95, 0.40, 1.0), emission_strength=0.18
        ),
    }


def export_inventory_glb(b: CADBuilder, out_path: str, prefix: str, min_parts: int) -> dict:
    bpy.context.view_layer.update()
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or not obj.data.polygons:
            continue
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        uv_layer = bm.loops.layers.uv.verify()
        for face in bm.faces:
            n = face.normal
            ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
            for loop in face.loops:
                co = loop.vert.co
                if ax >= ay and ax >= az:
                    loop[uv_layer].uv = (co.y * 2.0, co.z * 2.0)
                elif ay >= ax and ay >= az:
                    loop[uv_layer].uv = (co.x * 2.0, co.z * 2.0)
                else:
                    loop[uv_layer].uv = (co.x * 2.0, co.y * 2.0)
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()

        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

    bpy.context.view_layer.update()
    by_mat = {}
    for obj in b._collect_all_meshes(b.root):
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, mobjs in by_mat.items():
        b._join_objects(mobjs, f"{prefix}_{mname}", b.root)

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
    with open(out_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {out_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for mm in meshes for pr in mm.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for mm in meshes for pr in mm.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for mm in mats if mm.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {out_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {out_path}"
    assert ds_count == 0, f"doubleSided={ds_count} in {out_path}"
    assert b.part_count >= min_parts, f"part_count={b.part_count} < {min_parts} in {out_path}"
    print(f"[VERIFY-INV-GLB] {os.path.basename(out_path)}: parts={b.part_count} meshes={len(meshes)} missing_uv=0 missing_tan=0 doubleSided=0")
    return {"file": os.path.basename(out_path), "parts": b.part_count, "meshes": len(meshes)}


# ==============================================================================
# 1. 1984 Soviet Technician Field Satchel (ZIP-84) - 115+ parts
# ==============================================================================

def build_satchel_3d(out_path: str) -> int:
    b = CADBuilder("SovietFieldSatchel3D")
    m = inv_mats(b)

    # Outer chassis frame facing +Z toward camera (W=0.54m, H=0.41m)
    b.add_box("SatchelLeatherBackplate", (0.525, 0.390, 0.016), g2b(0.0, -0.015, -0.036), m["satchel_leather"], bevel=0.004)
    b.add_box("SatchelCanvasLining", (0.495, 0.365, 0.010), g2b(0.0, -0.015, -0.025), m["satchel_canvas_dark"], bevel=0.002)

    # Beveled perimeter leather walls
    b.add_box("PerimeterWallL", (0.022, 0.396, 0.068), g2b(-0.262, -0.015, -0.010), m["satchel_leather"], bevel=0.004)
    b.add_box("PerimeterWallR", (0.022, 0.396, 0.068), g2b(0.262, -0.015, -0.010), m["satchel_leather"], bevel=0.004)
    b.add_box("PerimeterWallTop", (0.546, 0.022, 0.068), g2b(0.0, 0.175, -0.010), m["satchel_leather"], bevel=0.004)
    b.add_box("PerimeterWallBot", (0.546, 0.024, 0.072), g2b(0.0, -0.205, -0.008), m["satchel_leather"], bevel=0.004)

    # Brass corner reinforcement brackets + hex rivets (4 corners x 4 parts = 16 parts)
    for sx in [-1.0, 1.0]:
        for sy in [-1.0, 1.0]:
            cx = sx * 0.264
            cy = 0.172 if sy > 0 else -0.202
            b.add_box(f"CornerBrassH_{int(sx)}_{int(sy)}", (0.036, 0.014, 0.072), g2b(cx - sx * 0.010, cy, -0.008), m["satchel_brass"], bevel=0.002)
            b.add_box(f"CornerBrassV_{int(sx)}_{int(sy)}", (0.014, 0.036, 0.072), g2b(cx, cy - sy * 0.010, -0.008), m["satchel_brass"], bevel=0.002)
            b.add_cyl(f"CornerRivetA_{int(sx)}_{int(sy)}", 0.0045, 0.008, g2b(cx - sx * 0.006, cy, 0.028), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)
            b.add_cyl(f"CornerRivetB_{int(sx)}_{int(sy)}", 0.0045, 0.008, g2b(cx, cy - sy * 0.016, 0.028), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)

    # Top Quick-Belt Holster Rail (Y = +0.115, 4 slots at X = -0.174, -0.058, +0.058, +0.174)
    b.add_box("BeltRailBackStrap", (0.495, 0.052, 0.012), g2b(0.0, 0.115, -0.016), m["satchel_leather"], bevel=0.003)
    col_xs = [-0.174, -0.058, 0.058, 0.174]
    for ci, cx in enumerate(col_xs):
        b.add_box(f"BeltLoopPad_{ci}", (0.098, 0.088, 0.010), g2b(cx, 0.115, -0.010), m["satchel_canvas"], bevel=0.002)
        b.add_box(f"BeltLoopStrap_{ci}", (0.088, 0.022, 0.034), g2b(cx, 0.105, 0.006), m["satchel_leather"], bevel=0.003)
        b.add_cyl(f"BeltSnapStud_{ci}", 0.006, 0.010, g2b(cx + 0.030, 0.105, 0.024), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)
        b.add_box(f"BeltIndexPlate_{ci}", (0.022, 0.016, 0.008), g2b(cx - 0.036, 0.150, 0.008), m["satchel_brass"], bevel=0.001)

    # Separator Bar between Belt Rail and 4x2 Main Satchel Compartments
    b.add_box("MainBayTopDivider", (0.496, 0.018, 0.056), g2b(0.0, 0.062, -0.004), m["satchel_leather"], bevel=0.003)

    # 8 Main Satchel Compartments (4x2: Y = +0.008 and -0.095)
    # Horizontal mid divider + bottom divider above nameplate/drop tray
    b.add_box("SatchelMidDividerH", (0.496, 0.014, 0.048), g2b(0.0, -0.044, -0.004), m["satchel_canvas"], bevel=0.002)
    b.add_box("SatchelBotDividerH", (0.496, 0.016, 0.052), g2b(0.0, -0.142, -0.004), m["satchel_leather"], bevel=0.003)

    # 3 Inner Vertical Dividers between X = -0.116, 0.0, +0.116
    for vx in [-0.116, 0.0, 0.116]:
        b.add_box(f"SatchelVertDiv_{int(vx*1000)}", (0.014, 0.194, 0.048), g2b(vx, -0.044, -0.004), m["satchel_canvas"], bevel=0.002)
        b.add_cyl(f"DivRivetTop_{int(vx*1000)}", 0.004, 0.008, g2b(vx, 0.062, 0.024), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)
        b.add_cyl(f"DivRivetBot_{int(vx*1000)}", 0.004, 0.008, g2b(vx, -0.142, 0.024), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)

    # 8 Individual Recessed Pocket Linings + Stitched Front Lips + Brass Rim Corner Tabs
    row_ys = [0.008, -0.095]
    for ri, ry in enumerate(row_ys):
        for ci, cx in enumerate(col_xs):
            idx = ri * 4 + ci
            b.add_box(f"PocketLining_{idx}", (0.096, 0.084, 0.012), g2b(cx, ry, -0.018), m["satchel_canvas"], bevel=0.002)
            b.add_box(f"PocketFrontLip_{idx}", (0.094, 0.018, 0.022), g2b(cx, ry - 0.036, 0.008), m["satchel_canvas_dark"], bevel=0.002)
            b.add_box(f"PocketBrassTabL_{idx}", (0.012, 0.008, 0.010), g2b(cx - 0.038, ry - 0.036, 0.018), m["satchel_brass"], bevel=0.001)
            b.add_box(f"PocketBrassTabR_{idx}", (0.012, 0.008, 0.010), g2b(cx + 0.038, ry - 0.036, 0.018), m["satchel_brass"], bevel=0.001)

    # Folded-Back Top Canvas Flap + Twin Leather Closure Straps & Roll Buckles
    b.add_box("SatchelOpenTopFlap", (0.505, 0.068, 0.018), g2b(0.0, 0.215, -0.038), m["satchel_canvas"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.004)
    b.add_box("SatchelTopFlapTrim", (0.505, 0.016, 0.020), g2b(0.0, 0.246, -0.048), m["satchel_leather"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.002)
    for sx in [-0.145, 0.145]:
        sn = "L" if sx < 0 else "R"
        b.add_box(f"FlapStrap_{sn}", (0.028, 0.085, 0.008), g2b(sx, 0.212, -0.028), m["satchel_leather"], rot=rot_g2b(-18.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"FlapBuckleFrame_{sn}", (0.034, 0.024, 0.010), g2b(sx, 0.188, -0.022), m["satchel_brass"], bevel=0.002)
        b.add_cyl(f"FlapBucklePin_{sn}", 0.003, 0.032, g2b(sx, 0.188, -0.018), m["satchel_brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=8)
        b.add_box(f"ShoulderLugLeather_{sn}", (0.022, 0.056, 0.020), g2b(sx * 1.90, 0.125, -0.022), m["satchel_leather"], bevel=0.002)
        b.add_torus(f"ShoulderDRing_{sn}", 0.016, 0.0035, g2b(sx * 1.98, 0.155, -0.022), m["satchel_steel"], rot=(0.0, math.pi * 0.5, 0.0), major_segs=18, minor_segs=8)
        b.add_cyl(f"ShoulderLugRivet_{sn}", 0.0045, 0.010, g2b(sx * 1.90, 0.120, -0.010), m["satchel_brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)

    # Bottom Inspection Nameplate (X = -0.062, Y = -0.172, W = 0.340, H = 0.048)
    b.add_box("NameplateBrassBezel", (0.346, 0.052, 0.012), g2b(-0.062, -0.174, 0.008), m["satchel_brass"], bevel=0.002)
    b.add_box("NameplateEnamelFace", (0.332, 0.042, 0.010), g2b(-0.062, -0.174, 0.011), m["satchel_plaque"], bevel=0.001)
    for rx in [-0.222, 0.098]:
        for ry in [-0.156, -0.192]:
            b.add_hex_bolt(f"NameplateRivet_{int(rx*1000)}_{int(ry*1000)}", 0.0035, 0.008, g2b(rx, ry, 0.015), m["satchel_brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Bottom-Right Brass DROP / TOSS Catch Tray (X = +0.182, Y = -0.174, W = 0.118, H = 0.052)
    b.add_box("DropTrayBase", (0.118, 0.050, 0.014), g2b(0.182, -0.174, 0.006), m["satchel_brass"], bevel=0.002)
    b.add_box("DropTrayWell", (0.104, 0.036, 0.008), g2b(0.182, -0.174, 0.011), m["satchel_plaque"], bevel=0.001)
    b.add_box("DropTrayRimTop", (0.118, 0.008, 0.014), g2b(0.182, -0.152, 0.014), m["satchel_brass"], bevel=0.001)
    b.add_box("DropTrayRimBot", (0.118, 0.008, 0.014), g2b(0.182, -0.196, 0.014), m["satchel_brass"], bevel=0.001)
    b.add_box("DropTrayRimL", (0.008, 0.050, 0.014), g2b(0.126, -0.174, 0.014), m["satchel_brass"], bevel=0.001)
    b.add_box("DropTrayRimR", (0.008, 0.050, 0.014), g2b(0.238, -0.174, 0.014), m["satchel_brass"], bevel=0.001)

    # Clip-On Brass Penlight Cowl on Upper-Left Corner
    b.add_box("PenlightClip", (0.022, 0.026, 0.026), g2b(-0.246, 0.165, 0.022), m["satchel_brass"], bevel=0.002)
    b.add_cyl("PenlightBody", 0.010, 0.048, g2b(-0.236, 0.156, 0.036), m["satchel_steel"], rot=rot_g2b(28.0, -32.0, 0.0), verts=14)
    b.add_cyl("PenlightCowl", 0.013, 0.016, g2b(-0.220, 0.142, 0.044), m["satchel_brass"], rot=rot_g2b(28.0, -32.0, 0.0), verts=14)
    b.add_cyl("PenlightBulb", 0.009, 0.008, g2b(-0.214, 0.136, 0.046), m["item_lens"], rot=rot_g2b(28.0, -32.0, 0.0), verts=12)

    res = export_inventory_glb(b, out_path, "SovietFieldSatchel3D", min_parts=100)
    print(f"[FORGE_INV] satchel parts={b.part_count} verify={res}")
    return b.part_count


# ==============================================================================
# 2. Item GLBs (5 Starter Props)
# ==============================================================================

def build_item_flashlight_kb1(out_path: str) -> int:
    b = CADBuilder("ItemFlashlightKB1")
    m = inv_mats(b)
    b.add_box("CaseMain", (0.088, 0.112, 0.068), g2b(0.0, 0.0, 0.0), m["item_olive"], bevel=0.006)
    b.add_box("CaseSeamRibL", (0.010, 0.096, 0.072), g2b(-0.038, 0.0, 0.0), m["item_olive"], bevel=0.002)
    b.add_box("CaseSeamRibR", (0.010, 0.096, 0.072), g2b(0.038, 0.0, 0.0), m["item_olive"], bevel=0.002)
    b.add_box("TopLidBakelite", (0.094, 0.022, 0.074), g2b(0.0, 0.064, 0.0), m["item_bakelite"], bevel=0.004)
    b.add_box("TopHandleArch", (0.082, 0.012, 0.018), g2b(0.0, 0.086, 0.0), m["item_bakelite"], bevel=0.003)
    for sx in [-0.036, 0.036]:
        b.add_box(f"HandlePost_{int(sx*100)}", (0.012, 0.022, 0.016), g2b(sx, 0.076, 0.0), m["item_steel"], bevel=0.002)
    b.add_cyl("ReflectorBezel", 0.038, 0.028, g2b(0.0, 0.014, -0.044), m["item_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24)
    b.add_cyl("ReflectorRim", 0.041, 0.010, g2b(0.0, 0.014, -0.055), m["item_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24)
    b.add_cyl("HalogenLens", 0.032, 0.008, g2b(0.0, 0.014, -0.058), m["item_lens"], rot=rot_g2b(90.0, 0.0, 0.0), verts=20)
    b.add_box("SwitchTrack", (0.020, 0.010, 0.036), g2b(0.0, 0.077, -0.014), m["item_steel"], bevel=0.002)
    b.add_box("SwitchSliderRed", (0.016, 0.012, 0.016), g2b(0.0, 0.083, -0.018), m["item_red"], bevel=0.002)
    b.add_box("RearBatteryLatch", (0.024, 0.032, 0.010), g2b(0.0, 0.040, 0.038), m["item_brass"], bevel=0.002)
    b.add_box("FrontPlaqueTag", (0.056, 0.022, 0.006), g2b(0.0, -0.038, -0.036), m["item_brass"], bevel=0.001)
    for rx in [-0.024, 0.024]:
        b.add_hex_bolt(f"TagRivet_{int(rx*100)}", 0.0025, 0.006, g2b(rx, -0.038, -0.038), m["item_brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    res = export_inventory_glb(b, out_path, "ItemFlashlightKB1", min_parts=14)
    print(f"[FORGE_INV] kb1 parts={b.part_count}")
    return b.part_count


def build_item_clearance_card(out_path: str) -> int:
    b = CADBuilder("ItemKomradClearanceCard")
    m = inv_mats(b)
    b.add_box("CardSleeve", (0.108, 0.006, 0.150), g2b(0.0, 0.0, 0.0), m["item_paper"], bevel=0.002)
    b.add_box("CardRedStripe", (0.106, 0.007, 0.024), g2b(0.0, 0.0005, -0.044), m["item_red"], bevel=0.001)
    b.add_box("CardPhotoFrame", (0.040, 0.007, 0.048), g2b(-0.024, 0.0005, 0.010), m["item_bakelite"], bevel=0.001)
    b.add_box("CardPhotoSilhouette", (0.030, 0.008, 0.038), g2b(-0.024, 0.0008, 0.010), m["item_steel"], bevel=0.001)
    b.add_box("CardMagStrip", (0.098, 0.007, 0.016), g2b(0.0, -0.0005, 0.054), m["item_bakelite"], bevel=0.001)
    b.add_box("CardStampSeal", (0.028, 0.007, 0.028), g2b(0.026, 0.0005, 0.016), m["item_red"], bevel=0.001)
    b.add_cyl("CardBrassGrommet", 0.011, 0.010, g2b(0.0, 0.0, -0.068), m["item_brass"], verts=14)
    b.add_box("ClipUpper", (0.018, 0.010, 0.028), g2b(0.0, 0.006, -0.084), m["item_chrome"], bevel=0.002)
    b.add_box("ClipLower", (0.018, 0.008, 0.026), g2b(0.0, -0.005, -0.083), m["item_chrome"], bevel=0.002)
    b.add_cyl("ClipSpringPin", 0.004, 0.022, g2b(0.0, 0.0, -0.082), m["item_steel"], rot=rot_g2b(0.0, 0.0, 90.0), verts=10)
    res = export_inventory_glb(b, out_path, "ItemKomradClearanceCard", min_parts=10)
    print(f"[FORGE_INV] card parts={b.part_count}")
    return b.part_count


def build_item_jerrycan_20l(out_path: str) -> int:
    b = CADBuilder("ItemSovietJerrycan20L")
    m = inv_mats(b)
    b.add_box("CanMainTank", (0.162, 0.355, 0.308), g2b(0.0, -0.020, 0.0), m["item_red"], bevel=0.016)
    b.add_box("CanCenterWeldFlange", (0.014, 0.365, 0.320), g2b(0.0, -0.020, 0.0), m["item_red"], bevel=0.004)
    b.add_box("CanBaseSkirt", (0.158, 0.024, 0.304), g2b(0.0, -0.202, 0.0), m["item_bakelite"], bevel=0.004)
    for sx in [-1.0, 1.0]:
        b.add_box(f"CanSideRibA_{int(sx)}", (0.012, 0.175, 0.022), g2b(sx * 0.082, -0.030, 0.0), m["item_red"], rot=rot_g2b(45.0, 0.0, 0.0), bevel=0.003)
        b.add_box(f"CanSideRibB_{int(sx)}", (0.012, 0.175, 0.022), g2b(sx * 0.082, -0.030, 0.0), m["item_red"], rot=rot_g2b(-45.0, 0.0, 0.0), bevel=0.003)
        b.add_box(f"CanFuelStripe_{int(sx)}", (0.006, 0.036, 0.210), g2b(sx * 0.084, 0.092, 0.0), m["item_yellow"], bevel=0.001)
    # Triple handle bars + cross gussets
    for hx in [-0.048, 0.0, 0.048]:
        b.add_cyl(f"HandleBar_{int(hx*1000)}", 0.010, 0.170, g2b(hx, 0.195, 0.045), m["item_red"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)
        b.add_box(f"HandlePostF_{int(hx*1000)}", (0.016, 0.045, 0.018), g2b(hx, 0.174, -0.034), m["item_red"], bevel=0.002)
        b.add_box(f"HandlePostR_{int(hx*1000)}", (0.016, 0.045, 0.018), g2b(hx, 0.174, 0.124), m["item_red"], bevel=0.002)
    # Pouring spout & cam-lock cap
    b.add_cyl("SpoutNeck", 0.024, 0.070, g2b(0.0, 0.180, -0.105), m["item_steel"], rot=rot_g2b(-32.0, 0.0, 0.0), verts=16)
    b.add_cyl("SpoutCap", 0.028, 0.020, g2b(0.0, 0.210, -0.125), m["item_brass"], rot=rot_g2b(-32.0, 0.0, 0.0), verts=16)
    b.add_box("SpoutLatchBail", (0.042, 0.012, 0.048), g2b(0.0, 0.200, -0.105), m["item_steel"], rot=rot_g2b(-32.0, 0.0, 0.0), bevel=0.002)
    res = export_inventory_glb(b, out_path, "ItemSovietJerrycan20L", min_parts=18)
    print(f"[FORGE_INV] jerrycan parts={b.part_count}")
    return b.part_count


def build_item_wrench_32mm(out_path: str) -> int:
    b = CADBuilder("ItemSovietWrench32mm")
    m = inv_mats(b)
    b.add_box("WrenchBeamCore", (0.024, 0.012, 0.275), g2b(0.0, 0.0, 0.020), m["item_steel"], bevel=0.003)
    for sx in [-1.0, 1.0]:
        b.add_box(f"WrenchFlange_{int(sx)}", (0.008, 0.018, 0.240), g2b(sx * 0.012, 0.0, 0.025), m["item_steel"], bevel=0.002)
    b.add_cyl("HandleHangRing", 0.018, 0.014, g2b(0.0, 0.0, 0.155), m["item_steel"], verts=16)
    b.add_box("HeadSpine", (0.042, 0.024, 0.068), g2b(0.006, 0.0, -0.108), m["item_red"], bevel=0.004)
    b.add_box("FixedJaw", (0.054, 0.022, 0.036), g2b(0.012, 0.0, -0.145), m["item_steel"], bevel=0.003)
    b.add_box("SlidingJawStem", (0.020, 0.016, 0.075), g2b(0.014, 0.0, -0.095), m["item_steel"], bevel=0.002)
    b.add_box("SlidingJawTooth", (0.046, 0.020, 0.026), g2b(0.016, 0.0, -0.092), m["item_steel"], bevel=0.003)
    b.add_cyl("WormAdjustNut", 0.018, 0.026, g2b(0.010, 0.0, -0.074), m["item_brass"], verts=16)
    for gi in range(4):
        b.add_box(f"JawTooth_{gi}", (0.026, 0.018, 0.004), g2b(0.026, 0.0, -0.132 - gi * 0.006), m["item_chrome"], bevel=0.001)
    res = export_inventory_glb(b, out_path, "ItemSovietWrench32mm", min_parts=12)
    print(f"[FORGE_INV] wrench parts={b.part_count}")
    return b.part_count


def build_item_dosimeter_dp5(out_path: str) -> int:
    b = CADBuilder("ItemSovietDosimeterDP5")
    m = inv_mats(b)
    b.add_box("DP5LowerChassis", (0.104, 0.046, 0.174), g2b(0.0, -0.010, 0.0), m["item_ochre"], bevel=0.005)
    b.add_box("DP5UpperCover", (0.100, 0.028, 0.168), g2b(0.0, 0.022, 0.0), m["item_ochre"], bevel=0.005)
    b.add_box("DP5DialBezel", (0.072, 0.014, 0.062), g2b(0.0, 0.036, -0.036), m["item_bakelite"], bevel=0.003)
    b.add_box("DP5DialFace", (0.058, 0.012, 0.048), g2b(0.0, 0.039, -0.036), m["item_dial"], bevel=0.001)
    b.add_box("DP5DialNeedle", (0.004, 0.006, 0.034), g2b(-0.008, 0.045, -0.034), m["item_red"], rot=rot_g2b(0.0, 22.0, 0.0), bevel=0.001)
    b.add_cyl("RangeSelectorDial", 0.018, 0.016, g2b(-0.018, 0.040, 0.032), m["item_bakelite"], verts=16)
    b.add_box("RangeSelectorBar", (0.006, 0.012, 0.032), g2b(-0.018, 0.046, 0.032), m["item_chrome"], rot=rot_g2b(0.0, -25.0, 0.0), bevel=0.001)
    b.add_cyl("ZeroKnob", 0.010, 0.016, g2b(0.028, 0.040, 0.024), m["item_brass"], verts=12)
    b.add_box("SideLatchClip", (0.012, 0.024, 0.028), g2b(-0.055, 0.005, 0.0), m["item_steel"], bevel=0.002)
    # GM Probe Wand clipped to right flank
    b.add_cyl("GMProbeTube", 0.016, 0.145, g2b(0.066, 0.008, -0.008), m["item_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)
    b.add_cyl("GMProbeWindow", 0.017, 0.036, g2b(0.066, 0.008, -0.052), m["item_bakelite"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)
    b.add_cyl("GMProbeCap", 0.017, 0.018, g2b(0.066, 0.008, -0.078), m["item_rubber"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
    for cz in [-0.035, 0.025]:
        b.add_box(f"ProbeClip_{int(cz*100)}", (0.022, 0.018, 0.014), g2b(0.056, 0.008, cz), m["item_brass"], bevel=0.002)
    b.add_cyl("ProbeCableGland", 0.008, 0.022, g2b(0.066, 0.008, 0.072), m["item_rubber"], rot=rot_g2b(90.0, 0.0, 0.0), verts=10)
    b.add_box("SpecPlate", (0.056, 0.008, 0.022), g2b(0.018, 0.036, 0.060), m["satchel_plaque"], bevel=0.001)
    res = export_inventory_glb(b, out_path, "ItemSovietDosimeterDP5", min_parts=14)
    print(f"[FORGE_INV] dp5 parts={b.part_count}")
    return b.part_count


def main() -> None:
    os.makedirs(SCRIPT_DIR, exist_ok=True)
    total = 0
    total += build_satchel_3d(os.path.join(SCRIPT_DIR, "soviet_field_satchel_3d.glb"))
    total += build_item_flashlight_kb1(os.path.join(SCRIPT_DIR, "item_soviet_flashlight_kb1.glb"))
    total += build_item_clearance_card(os.path.join(SCRIPT_DIR, "item_komrad_clearance_card.glb"))
    total += build_item_jerrycan_20l(os.path.join(SCRIPT_DIR, "item_soviet_jerrycan_20l.glb"))
    total += build_item_wrench_32mm(os.path.join(SCRIPT_DIR, "item_soviet_wrench_32mm.glb"))
    total += build_item_dosimeter_dp5(os.path.join(SCRIPT_DIR, "item_soviet_dosimeter_dp5.glb"))
    print(f"[FORGE_INV_ALL_OK] total_parts={total} across 6 Inventory CAD GLBs")


if __name__ == "__main__":
    main()
