"""Shared Blender 5.3 CAD Forge Library for Meltdown is Propaganda v2 (Sector 84).

Provides standardized 1984 Soviet GOST hardware builders, assembly-wide
FLOAT_COLOR (COLOR_0) edge/AO/drip vertex-wear baking, headless Cycles
bright-clay QC contact-sheet rendering, and GLB contract verification.
"""

from . import clay_qc_gate, gost_hardware, vertex_wear_baker
from .clay_qc_gate import render_headless_clay_qc
from .gost_hardware import (
    GOST_HEX_DIMS,
    add_accordion_dust_boot,
    add_bakelite_toggle_switch,
    add_bolt_ring,
    add_cable_gland,
    add_captive_slotted_screw,
    add_flange_collar,
    add_gost_hex_bolt,
    add_lathe_profile,
    add_recessed_gauge_bezel,
    add_riveted_plaque,
    ensure_box_uvs,
    verify_glb_contract,
)
from .vertex_wear_baker import bake_assembly_wear_colors

__all__ = [
    "GOST_HEX_DIMS",
    "add_accordion_dust_boot",
    "add_bakelite_toggle_switch",
    "add_bolt_ring",
    "add_cable_gland",
    "add_captive_slotted_screw",
    "add_flange_collar",
    "add_gost_hex_bolt",
    "add_lathe_profile",
    "add_recessed_gauge_bezel",
    "add_riveted_plaque",
    "bake_assembly_wear_colors",
    "clay_qc_gate",
    "ensure_box_uvs",
    "gost_hardware",
    "render_headless_clay_qc",
    "verify_glb_contract",
    "vertex_wear_baker",
]
