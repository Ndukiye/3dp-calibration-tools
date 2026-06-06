// ============================================================
// extruder_mark_jig.scad — E-Steps Calibration Marking Jig
// 3D Printer Tooling & Calibration System
// ============================================================
// A clip-on jig that attaches to 1.75mm or 2.85mm filament
// and provides precision-spaced reference marks at 10, 50, and 100mm
// for extruder E-steps calibration.
//
// Procedure:
//   1. Insert filament through jig bore
//   2. Align "0" mark with the extruder entry point
//   3. Command 100mm extrusion
//   4. Measure from entry point to "0" mark position
//   5. Adjust E-steps = (current E-steps × 100) / actual_extruded
//
// Parameters:
//   FILAMENT_D  — filament diameter (1.75 or 2.85mm)
//   MARK_LENGTH — total measurement span (mm)
//   JIG_WALL    — wall thickness around filament bore
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
FILAMENT_D   = 1.75;   // Change to 2.85 for larger filament
MARK_SPACING = [10, 20, 30, 40, 50, 75, 100];  // Mark positions (mm from zero)
JIG_WALL     = 2.5;    // Wall around filament bore
BODY_W       = 12.0;   // Body width
CLIP_GAP     = 0.6;    // Clip opening gap
RULER_W      = 4.0;    // Width of ruler side fins
$fn          = 48;

// Computed
BORE_D     = FILAMENT_D + TIGHT_TOL;
BODY_D     = BORE_D + JIG_WALL * 2;
JIG_L      = MARK_SPACING[len(MARK_SPACING)-1] + 20;  // +10mm each end

// ============================================================
module jig_body() {
    difference() {
        // Rounded rectangular body
        hull() {
            for (x = [FILLET_MD, JIG_L - FILLET_MD])
                for (y = [FILLET_MD, BODY_W - FILLET_MD])
                    translate([x, y, 0])
                        cylinder(r=FILLET_MD, h=BODY_D);
        }

        // Filament bore (horizontal, center)
        translate([-0.5, BODY_W/2, BODY_D/2])
            rotate([0, 90, 0])
                cylinder(d=BORE_D, h=JIG_L + 1);

        // Top clip slot (spring clip to hold jig on filament)
        translate([-0.5, BODY_W/2 - CLIP_GAP/2, BODY_D - JIG_WALL])
            cube([JIG_L + 1, CLIP_GAP, JIG_WALL + 0.5]);

        // Marking slots — thin transverse cuts on the ruler side
        for (m = MARK_SPACING) {
            translate([m + 10, -0.5, BODY_D/2 - 0.5])
                cube([0.8, RULER_W + 1, 1.0]);
        }

        // "0" anchor mark at x=10
        translate([10, -0.5, BODY_D/2 - 0.5])
            cube([1.2, RULER_W + 1, 1.5]);  // Wider for zero reference

        // Measurement labels
        for (i = [0:len(MARK_SPACING)-1]) {
            m = MARK_SPACING[i];
            translate([m + 10, RULER_W - 0.4, BODY_D/2])
                rotate([90, 0, 0])
                    linear_extrude(0.5)
                        text(str(m), size=2, halign="center", valign="center",
                             font="Liberation Mono");
        }

        // "0" label
        translate([10, RULER_W - 0.4, BODY_D/2])
            rotate([90, 0, 0])
                linear_extrude(0.5)
                    text("0", size=2.5, halign="center", valign="center",
                         font="Liberation Mono:style=Bold");

        // Filament size label on body
        translate([JIG_L/2, BODY_W + 0.01, BODY_D/2])
            rotate([90, 0, 0])
                linear_extrude(0.5)
                    text(str("Ø", FILAMENT_D, "mm"), size=2.5,
                         halign="center", valign="center",
                         font="Liberation Sans");

        // Lightweight cutouts
        for (x = [22, 42, 62, 82])
            if (x < JIG_L - 14)
                translate([x, BODY_W * 0.2, BODY_D - JIG_WALL - 0.5])
                    cube([8, BODY_W * 0.6, JIG_WALL]);
    }
}

module ruler_fins() {
    // Side fins to hold jig stable against the extruder body
    fin_h = 6;
    fin_t = 2;
    translate([8, BODY_W, 0])
        cube([16, fin_t, fin_h]);
    translate([JIG_L - 24, BODY_W, 0])
        cube([16, fin_t, fin_h]);
}

module extruder_mark_jig() {
    jig_body();
    ruler_fins();
}

// --- Render ---
extruder_mark_jig();
