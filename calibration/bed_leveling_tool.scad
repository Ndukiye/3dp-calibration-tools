// ============================================================
// bed_leveling_tool.scad — Parametric Bed Leveling / Tramming Aid
// 3D Printer Tooling & Calibration System
// ============================================================
// Prints a precision feeler block used to set nozzle-to-bed gap.
// The stepped profile gives multiple reference heights in one tool.
// Bottom face is flat reference; each step is one layer height.
//
// Usage:
//   Place flat-side down on the bed.
//   Jog nozzle to each step to verify consistent Z offset across corners.
//
// Parameters (all in mm):
//   BASE_W      — width of base platform
//   BASE_D      — depth of base platform
//   HANDLE_H    — height of grip handle
//   STEP_COUNT  — number of feeler steps (1–8)
//   STEP_RISE   — height increment per step (e.g. 0.1 = 0.1mm steps)
//   STEP_RUN    — horizontal depth of each step
//   REFERENCE_H — nominal paper thickness reference step height
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
BASE_W      = 60;     // mm
BASE_D      = 30;     // mm
BASE_H      = 4;      // mm  (solid base for rigidity)
HANDLE_H    = 22;     // mm
HANDLE_W    = 18;     // mm
HANDLE_T    = 5;      // mm
STEP_COUNT  = 5;
STEP_RISE   = 0.1;    // mm per step (0.1mm resolution)
STEP_RUN    = 8;      // mm per step horizontal
REFERENCE_H = 0.2;    // nominal paper thickness (marked step)
CORNER_R    = 3;      // corner radius of base

// Computed
TOTAL_STEP_W = STEP_COUNT * STEP_RUN;

// ============================================================
module base_body() {
    // Rounded rectangular base
    hull() {
        for (x = [CORNER_R, BASE_W-CORNER_R])
            for (y = [CORNER_R, BASE_D-CORNER_R])
                translate([x, y, 0])
                    cylinder(r=CORNER_R, h=BASE_H);
    }
}

module step_profile() {
    // Steps rise from the base surface
    for (i = [0:STEP_COUNT-1]) {
        step_h = BASE_H + (i+1) * STEP_RISE;
        translate([i * STEP_RUN, 0, 0])
            cube([STEP_RUN, BASE_D, step_h]);
    }
}

module handle() {
    translate([BASE_W/2 - HANDLE_W/2, BASE_D/2 - HANDLE_T/2, BASE_H])
        difference() {
            // Main handle block
            hull() {
                cube([HANDLE_W, HANDLE_T, HANDLE_H - FILLET_LG]);
                translate([FILLET_MD, FILLET_MD, HANDLE_H - FILLET_LG])
                    sphere(r=FILLET_MD);
                translate([HANDLE_W-FILLET_MD, FILLET_MD, HANDLE_H - FILLET_LG])
                    sphere(r=FILLET_MD);
                translate([FILLET_MD, HANDLE_T-FILLET_MD, HANDLE_H - FILLET_LG])
                    sphere(r=FILLET_MD);
                translate([HANDLE_W-FILLET_MD, HANDLE_T-FILLET_MD, HANDLE_H - FILLET_LG])
                    sphere(r=FILLET_MD);
            }
            // Thumb groove cutout
            translate([HANDLE_W/2, -1, HANDLE_H * 0.45])
                rotate([-90, 0, 0])
                    cylinder(d=10, h=HANDLE_T + 2);
        }
}

module reference_marker() {
    // Engraved arrow + "0.2" label on the reference step
    ref_step = round(REFERENCE_H / STEP_RISE) - 1;
    x_pos = ref_step * STEP_RUN + STEP_RUN / 2;
    step_top = BASE_H + (ref_step + 1) * STEP_RISE;
    translate([x_pos, BASE_D / 2, step_top - 0.3])
        label("▲", size=3.5, depth=0.35);
}

module height_labels() {
    for (i = [0:STEP_COUNT-1]) {
        h_val = (i+1) * STEP_RISE;
        x_pos = i * STEP_RUN + STEP_RUN / 2;
        step_top = BASE_H + (i+1) * STEP_RISE;
        translate([x_pos, BASE_D / 2, step_top - 0.3])
            rotate([0, 0, 0])
                label(str(h_val), size=3, depth=0.3);
    }
}

module bed_leveling_tool() {
    difference() {
        union() {
            base_body();
            step_profile();
            handle();
        }
        // Engrave step heights on top of each step
        height_labels();
        reference_marker();
        // Bottom face registration dimples (feel for orientation)
        for (x = [10, BASE_W - 10])
            translate([x, BASE_D/2, -0.01])
                cylinder(d=4, h=1.2);
    }
}

// --- Render ---
bed_leveling_tool();
