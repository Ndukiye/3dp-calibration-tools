// ============================================================
// constants.scad — Shared constants and utility modules
// 3D Printer Tooling & Calibration System
// ============================================================

// --- Global Tolerances & Print Settings ---
$fn          = 64;        // Default circle resolution
TOLERANCE    = 0.2;       // Standard fit tolerance (mm)
TIGHT_TOL    = 0.1;       // Tight tolerance for precision fits
LOOSE_TOL    = 0.35;      // Loose tolerance for sliding fits
WALL         = 2.4;       // Standard wall thickness (mm)
LAYER_H      = 0.2;       // Layer height for print-aware features
NOZZLE       = 0.4;       // Nozzle diameter
MIN_WALL     = NOZZLE * 2; // Minimum printable wall

// --- Material / Structural Constants ---
FILLET_SM    = 0.8;       // Small fillet radius
FILLET_MD    = 1.5;       // Medium fillet radius
FILLET_LG    = 3.0;       // Large fillet radius
CHAMFER      = 0.4;       // Standard chamfer size
BRIM_H       = 0.6;       // Brim / first-layer elephant foot comp

// --- Common Hardware Dimensions (mm) ---
M2_SHAFT     = 2.0;
M2_HEAD      = 3.8;
M3_SHAFT     = 3.0;
M3_HEAD      = 5.5;
M3_NUT_W     = 5.5;       // M3 hex nut width across flats
M3_NUT_H     = 2.4;
M4_SHAFT     = 4.0;
M4_HEAD      = 7.0;
M4_NUT_W     = 7.0;
M4_NUT_H     = 3.2;

// ============================================================
// Utility Modules
// ============================================================

// Rounded box using minkowski
module rounded_box(size, r=FILLET_MD) {
    minkowski() {
        cube([size[0]-2*r, size[1]-2*r, size[2]-r], center=true);
        cylinder(r=r, h=r, center=false);
    }
}

// Chamfered cylinder (bottom chamfer for bed adhesion)
module chamfered_cylinder(d, h, ch=CHAMFER) {
    hull() {
        cylinder(d=d, h=0.01);
        translate([0,0,ch]) cylinder(d=d+ch*2, h=h-ch);
    }
}

// Through-hole with countersink
module screw_hole(shaft_d, head_d, head_h, depth, countersink=true) {
    union() {
        cylinder(d=shaft_d + TOLERANCE, h=depth + 1);
        if (countersink)
            cylinder(d=head_d + TOLERANCE, h=head_h);
    }
}

// Hex nut trap (blind, top-open)
module nut_trap(w, h, extra_h=0.4) {
    cylinder(d=(w / cos(30)) + TOLERANCE, h=h + extra_h, $fn=6);
}

// Text label embossed/debossed
module label(text_str, size=4, depth=0.4, halign="center", valign="center") {
    linear_extrude(depth)
        text(text_str, size=size, halign=halign, valign=valign,
             font="Liberation Sans:style=Bold");
}

// Slot (elongated hole)
module slot(w, l, h) {
    hull() {
        translate([ l/2-w/2, 0, 0]) cylinder(d=w, h=h, center=true);
        translate([-l/2+w/2, 0, 0]) cylinder(d=w, h=h, center=true);
    }
}

// Dovetail profile (2D, for linear_extrude)
module dovetail_2d(w, h, angle=10) {
    offset = h * tan(angle);
    polygon([
        [-w/2 - offset, 0],
        [ w/2 + offset, 0],
        [ w/2,          h],
        [-w/2,          h]
    ]);
}

// Grid of holes
module hole_grid(cols, rows, spacing, d, h) {
    for (x = [0:cols-1])
        for (y = [0:rows-1])
            translate([x*spacing, y*spacing, 0])
                cylinder(d=d, h=h);
}
