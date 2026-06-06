// ============================================================
// main.scad — 3D Printer Tooling & Calibration System
// Master render file
// ============================================================
// Include this file to render all tools laid out on a build plate,
// or open individual files for single-part export.
//
// Usage:
//   - Render this file to see all parts arranged for printing
//   - Open individual .scad files in /calibration or /tools
//     to customize, export STL, or modify parameters
//
// Part layout (X/Y arranged for 250mm+ build plate):
//   [0,0]     — Bed Leveling Tool
//   [80,0]    — Calibration Cube
//   [120,0]   — Extruder Mark Jig
//   [0,70]    — Temperature Tower
//   [70,70]   — Filament Dryer Insert
//   [0,150]   — Nozzle Cleaner (Needle Guide)
//   [80,150]  — Fan Duct
// ============================================================

include <lib/constants.scad>
use <calibration/bed_leveling_tool.scad>
use <calibration/calibration_cube.scad>
use <calibration/extruder_mark_jig.scad>
use <calibration/temperature_tower.scad>
use <maintenance/filament_dryer_insert.scad>
use <maintenance/nozzle_cleaner_tool.scad>
use <tools/fan_duct.scad>

// --- Render all parts ---
translate([  0,   0, 0]) bed_leveling_tool();
translate([ 80,   0, 0]) calibration_cube();
translate([120,   0, 0]) extruder_mark_jig();
translate([  0,  70, 0]) temperature_tower();
translate([ 70,  70, 0]) filament_dryer_insert();
translate([  0, 150, 0]) needle_guide_block();
translate([ 80, 150, 0]) fan_duct();
