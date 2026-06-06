// ============================================================
// nozzle_cleaner_tool.scad — Parametric Nozzle Cleaning Station
// 3D Printer Tooling & Calibration System
// ============================================================
// A two-piece tool set:
//   1. Needle guide block  — guides acupuncture needles into nozzle orifice
//                            during cold-pull or clog clearing
//   2. Brass brush holder  — ergonomic handle for brass wire brush
//
// The needle guide stores 5 needle sizes (0.25–0.6mm) and includes
// a sized through-hole that prevents inserting the wrong needle.
//
// Parameters:
//   NEEDLE_SIZES  — diameters of needles to store (mm)
//   GUIDE_H       — height of needle guide holes (mm)
//   BRUSH_D       — brass brush head diameter (mm)
//   BRUSH_NECK_D  — brush neck / ferrule diameter (mm)
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
NEEDLE_SIZES  = [0.25, 0.3, 0.35, 0.4, 0.6];  // Standard nozzle sizes (mm)
NEEDLE_STORE_D = 1.5;   // Storage pocket diameter per needle (mm)
NEEDLE_STORE_H = 40.0;  // Storage depth
GUIDE_H        = 12.0;  // Guide funnel height
CELL_W         = 10.0;  // Width per needle cell
CELL_WALL      = 2.0;   // Wall between cells
BODY_H         = 55.0;  // Total block height

// Brush holder params
BRUSH_D        = 10.0;  // Brass brush head OD
BRUSH_NECK_D   = 5.0;   // Brush neck OD (clamped)
HANDLE_L       = 90.0;  // Handle length
HANDLE_D       = 18.0;  // Grip diameter
KNURL_RINGS    = 12;    // Number of knurl rings

// ============================================================
// === PART 1: Needle Guide Block ===
// ============================================================
module needle_guide_block() {
    n = len(NEEDLE_SIZES);
    block_w = n * CELL_W + (n + 1) * CELL_WALL;
    block_d = CELL_W + CELL_WALL * 2;

    difference() {
        // Rounded body
        hull() {
            for (x = [FILLET_LG, block_w - FILLET_LG])
                for (y = [FILLET_LG, block_d - FILLET_LG])
                    translate([x, y, 0])
                        cylinder(r=FILLET_LG, h=BODY_H);
        }

        // Storage pockets + guide funnels for each needle
        for (i = [0:n-1]) {
            nd = NEEDLE_SIZES[i];
            x  = CELL_WALL + i * (CELL_W + CELL_WALL) + CELL_W / 2;
            y  = block_d / 2;

            // Deep storage pocket (needle rests here)
            translate([x, y, 1])
                cylinder(d=NEEDLE_STORE_D + nd, h=NEEDLE_STORE_H);

            // Guide funnel — tapers down to exact nozzle size
            translate([x, y, BODY_H - GUIDE_H])
                cylinder(d1=NEEDLE_STORE_D + nd + 2, d2=nd + TIGHT_TOL,
                         h=GUIDE_H + 0.5);

            // Size label on top face
            translate([x, y, BODY_H - 0.4])
                linear_extrude(0.5)
                    text(str(nd), size=2.2, halign="center", valign="center",
                         font="Liberation Mono:style=Bold");
        }

        // Front label
        translate([block_w/2, -0.1, BODY_H * 0.4])
            rotate([90, 0, 0])
                linear_extrude(0.6)
                    text("NOZZLE", size=3.5, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");
        translate([block_w/2, -0.1, BODY_H * 0.28])
            rotate([90, 0, 0])
                linear_extrude(0.6)
                    text("NEEDLES", size=3.5, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");

        // Bottom drainage slot
        translate([block_w/2, block_d/2, -0.5])
            slot(3, block_w * 0.5, 3);
    }
}

// ============================================================
// === PART 2: Brass Brush Handle ===
// ============================================================
module knurl_pattern() {
    // Knurling via array of small V-grooves
    knurl_depth = 0.6;
    knurl_pitch = 3.0;
    for (i = [0:KNURL_RINGS-1]) {
        z = HANDLE_L * 0.3 + i * knurl_pitch;
        translate([0, 0, z])
            rotate_extrude()
                polygon([
                    [HANDLE_D/2 - knurl_depth, 0],
                    [HANDLE_D/2,               knurl_pitch/2],
                    [HANDLE_D/2 - knurl_depth, knurl_pitch]
                ]);
    }
}

module brush_holder() {
    difference() {
        union() {
            // Main handle — tapers at brush end
            hull() {
                translate([0, 0, 0])
                    cylinder(d=HANDLE_D, h=HANDLE_L * 0.85);
                translate([0, 0, HANDLE_L * 0.85])
                    cylinder(d=BRUSH_D + WALL * 2, h=HANDLE_L * 0.15);
            }
            // Collar / ferrule zone
            translate([0, 0, HANDLE_L])
                cylinder(d=BRUSH_D + WALL * 2 + 2, h=WALL);
        }

        // Brush socket
        translate([0, 0, HANDLE_L - 12])
            cylinder(d=BRUSH_NECK_D + TOLERANCE, h=14);

        // Brush head clearance
        translate([0, 0, HANDLE_L + WALL - 0.5])
            cylinder(d=BRUSH_D + TOLERANCE, h=WALL + 1);

        // M3 set-screw hole to clamp brush neck
        translate([HANDLE_D/2, 0, HANDLE_L - 6])
            rotate([0, 90, 0])
                cylinder(d=M3_SHAFT + TOLERANCE, h=HANDLE_D/2 + WALL + 1);

        // Knurl grooves
        knurl_pattern();

        // Tool label
        translate([0, 0, HANDLE_L * 0.12])
            rotate([90, 0, 0])
                linear_extrude(0.5)
                    text("BRASS BRUSH", size=3.5, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");
    }
}

// ============================================================
// Render selection
// ============================================================
// Uncomment the part you want to print:

needle_guide_block();

//translate([80, 0, 0]) brush_holder();
