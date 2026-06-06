#!/usr/bin/env bash
# =============================================================
# export_stl.sh — Batch export all tools to STL
# 3D Printer Tooling & Calibration System
# =============================================================
# Requires OpenSCAD to be installed and available on PATH.
#
# Usage:
#   chmod +x export_stl.sh
#   ./export_stl.sh
#
# Output: exports/ directory with one STL per tool
# =============================================================

set -e

OPENSCAD="openscad"
EXPORT_DIR="exports"

# Check OpenSCAD is available
if ! command -v "$OPENSCAD" &>/dev/null; then
    echo "ERROR: openscad not found on PATH."
    echo "Install from https://openscad.org/downloads.html"
    exit 1
fi

mkdir -p "$EXPORT_DIR"

echo "=================================================="
echo "  3D Printer Tooling — STL Export"
echo "=================================================="

declare -A PARTS=(
    ["calibration/bed_leveling_tool.scad"]="bed_leveling_tool"
    ["calibration/calibration_cube.scad"]="calibration_cube"
    ["calibration/extruder_mark_jig.scad"]="extruder_mark_jig"
    ["calibration/temperature_tower.scad"]="temperature_tower"
    ["maintenance/filament_dryer_insert.scad"]="filament_dryer_insert"
    ["maintenance/nozzle_cleaner_tool.scad"]="nozzle_needle_guide"
    ["tools/fan_duct.scad"]="fan_duct"
)

SUCCESS=0
FAIL=0

for SCAD_FILE in "${!PARTS[@]}"; do
    NAME="${PARTS[$SCAD_FILE]}"
    OUT="$EXPORT_DIR/${NAME}.stl"
    echo -n "  Exporting $NAME ... "
    if $OPENSCAD -o "$OUT" "$SCAD_FILE" 2>/dev/null; then
        echo "OK → $OUT"
        ((SUCCESS++))
    else
        echo "FAILED (check $SCAD_FILE for errors)"
        ((FAIL++))
    fi
done

echo "--------------------------------------------------"
echo "  Done: $SUCCESS exported, $FAIL failed"
echo "  Output directory: $EXPORT_DIR/"
echo "=================================================="
