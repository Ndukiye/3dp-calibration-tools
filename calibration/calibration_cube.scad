// ============================================================
// calibration_cube.scad — Parametric XYZ Calibration Cube
// 3D Printer Tooling & Calibration System
// ============================================================
// Features:
//   - Labeled X / Y / Z faces (embossed)
//   - Precision bore for diameter calibration
//   - Precision pin for outer-diameter check
//   - Corner cutout to expose layer lines for visual inspection
//   - Wall-thickness test tower on top face
//   - Bridge test span across cutout
//
// Measure the printed part and adjust printer steps/mm accordingly.
//
// Parameters:
//   CUBE_SIZE   — nominal outer dimension (default 20mm)
//   BORE_D      — nominal bore diameter for inner measurement
//   PIN_D       — nominal pin diameter for outer measurement
//   WALL_STEPS  — number of wall-thickness test columns
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
CUBE_SIZE   = 20.0;     // Nominal cube dimension (mm)
BORE_D      = 10.0;     // Nominal bore (should measure 10.0mm)
PIN_D       = 5.0;      // Nominal pin  (should measure 5.0mm)
WALL_STEPS  = 4;        // Wall test columns (0.4, 0.8, 1.2, 1.6mm)
BRIDGE_SPAN = 12.0;     // Bridge test width
LABEL_DEPTH = 0.5;      // Emboss depth
CORNER_CUT  = 7.0;      // Size of corner inspection cutout
$fn         = 72;

// ============================================================
module cube_body() {
    difference() {
        // Outer cube
        cube([CUBE_SIZE, CUBE_SIZE, CUBE_SIZE]);

        // --- Precision bore (vertical, center) ---
        translate([CUBE_SIZE/2, CUBE_SIZE/2, -0.5])
            cylinder(d=BORE_D + TOLERANCE, h=CUBE_SIZE + 1);

        // --- Corner inspection cutout (shows layer lines) ---
        translate([CUBE_SIZE - CORNER_CUT, CUBE_SIZE - CORNER_CUT, -0.5])
            cube([CORNER_CUT + 0.5, CORNER_CUT + 0.5, CUBE_SIZE * 0.6 + 0.5]);

        // --- Bridge test gap (inside corner cutout) ---
        translate([CUBE_SIZE - CORNER_CUT - 0.5,
                   CUBE_SIZE - CORNER_CUT + (CORNER_CUT - BRIDGE_SPAN)/2,
                   CUBE_SIZE * 0.6])
            cube([CORNER_CUT + 1, BRIDGE_SPAN, 2.0]);

        // --- Face labels ---
        // +X face
        translate([CUBE_SIZE - LABEL_DEPTH, CUBE_SIZE/2, CUBE_SIZE/2])
            rotate([90, 0, 90])
                linear_extrude(LABEL_DEPTH + 0.1)
                    text("X", size=6, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");

        // +Y face
        translate([CUBE_SIZE/2, CUBE_SIZE - LABEL_DEPTH, CUBE_SIZE/2])
            rotate([90, 0, 0])
                linear_extrude(LABEL_DEPTH + 0.1)
                    text("Y", size=6, halign="center", valign="center",
                         font="Liberation Sans:style=Bold");

        // +Z face (top)
        translate([CUBE_SIZE/2, CUBE_SIZE/2, CUBE_SIZE - LABEL_DEPTH])
            linear_extrude(LABEL_DEPTH + 0.1)
                text("Z", size=6, halign="center", valign="center",
                     font="Liberation Sans:style=Bold");

        // Bore label on top face
        translate([CUBE_SIZE/2 + 1, CUBE_SIZE * 0.15, CUBE_SIZE - LABEL_DEPTH])
            linear_extrude(LABEL_DEPTH + 0.1)
                text(str("Ø", BORE_D), size=2.5, halign="center", valign="center",
                     font="Liberation Sans");
    }
}

module pin_feature() {
    // Precision pin rising from top face — measure outer diameter
    translate([CUBE_SIZE * 0.2, CUBE_SIZE * 0.5, CUBE_SIZE])
        chamfered_cylinder(d=PIN_D, h=5, ch=0.4);
}

module wall_test_columns() {
    // Progressive wall thickness columns: 1×nozzle, 2×, 3×, 4×
    base_x = CUBE_SIZE * 0.05;
    base_y = CUBE_SIZE * 0.05;
    col_h   = 6;
    for (i = [0:WALL_STEPS-1]) {
        w = NOZZLE * (i + 1);
        translate([base_x + i * (NOZZLE * 6), base_y, CUBE_SIZE])
            cube([w, CUBE_SIZE * 0.25, col_h]);
    }
}

module calibration_cube() {
    union() {
        cube_body();
        pin_feature();
        wall_test_columns();
    }
}

// --- Render ---
calibration_cube();
