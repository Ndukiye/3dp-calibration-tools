// ============================================================
// fan_duct.scad — Parametric Part-Cooling Fan Duct
// 3D Printer Tooling & Calibration System
// ============================================================
// Universal parametric fan duct that redirects hotend cooling
// fan airflow to the print area.  Customize for your hotend
// by adjusting key offsets and mount hole positions.
//
// Architecture:
//   - Fan mount flange  (bolt-on to existing fan)
//   - Smooth transition duct body  (hull-based geometry)
//   - Nozzle exit shroud with adjustable divergence angle
//   - Supports both 30mm and 40mm axial fans
//
// Parameters:
//   FAN_SIZE      — fan square dimension (30 or 40mm)
//   FAN_DEPTH     — fan body depth to mount flush
//   NOZZLE_OFFSET — X/Y offset from fan center to nozzle (mm)
//   EXIT_W        — exit slot width (mm)
//   EXIT_H        — exit slot height (mm)
//   DIVERGE_ANGLE — downward angle of exit nozzle (degrees)
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
FAN_SIZE      = 40;     // Fan dimension (30 or 40mm)
FAN_DEPTH     = 10;     // Fan body depth
FAN_HOLE_PITCH = FAN_SIZE - 8;  // Mounting hole pitch
DUCT_LENGTH   = 35;     // Duct body length
NOZZLE_OFFSET = [20, 0]; // [X, Y] nozzle vs fan center offset
EXIT_W        = 16;     // Exit slot width
EXIT_H        = 2.5;    // Exit slot height
DIVERGE_ANGLE = 40;     // Exit downward angle
WALL_T        = 1.6;    // Duct wall (thin = light, print at 0.2mm)
INLET_ROUND   = 3;      // Fan inlet corner radius
$fn           = 48;

// ============================================================
module fan_flange() {
    flange_t = 3;
    flange_ext = 2;  // Flange extends beyond fan

    difference() {
        // Flange plate
        hull() {
            for (x = [INLET_ROUND, FAN_SIZE + flange_ext*2 - INLET_ROUND])
                for (y = [INLET_ROUND, FAN_SIZE + flange_ext*2 - INLET_ROUND])
                    translate([x, y, 0])
                        cylinder(r=INLET_ROUND, h=flange_t);
        }
        // Fan inlet opening
        translate([flange_ext + INLET_ROUND, flange_ext + INLET_ROUND, -0.5])
            hull() {
                for (x = [0, FAN_SIZE - INLET_ROUND*2])
                    for (y = [0, FAN_SIZE - INLET_ROUND*2])
                        translate([x, y, 0])
                            cylinder(r=INLET_ROUND, h=flange_t + 1);
            }
        // Mounting holes
        for (x = [flange_ext + (FAN_SIZE - FAN_HOLE_PITCH)/2,
                  flange_ext + (FAN_SIZE + FAN_HOLE_PITCH)/2])
            for (y = [flange_ext + (FAN_SIZE - FAN_HOLE_PITCH)/2,
                      flange_ext + (FAN_SIZE + FAN_HOLE_PITCH)/2])
                translate([x, y, -0.5])
                    cylinder(d=M3_SHAFT + TOLERANCE, h=flange_t + 1);
    }
}

module duct_body() {
    // Inlet cross-section at fan face
    inlet_w = FAN_SIZE;
    inlet_h = FAN_SIZE;

    // Hull transition: rectangular fan inlet → narrow exit slot
    hull() {
        // Fan face
        translate([3, 3, 3])
            cube([inlet_w - 6, inlet_h - 6, 0.1]);

        // Intermediate form — start curving toward nozzle offset
        translate([inlet_w/2 + NOZZLE_OFFSET[0]/2 - EXIT_W/2,
                   inlet_h/2 - EXIT_H * 2,
                   DUCT_LENGTH * 0.5])
            cube([EXIT_W * 1.5, EXIT_H * 4, 0.1]);

        // Exit nozzle position
        translate([inlet_w/2 + NOZZLE_OFFSET[0] - EXIT_W/2,
                   inlet_h/2 - EXIT_H/2,
                   DUCT_LENGTH])
            rotate([DIVERGE_ANGLE, 0, 0])
                cube([EXIT_W, EXIT_H, 0.1]);
    }
}

module duct_shell() {
    // Outer shell minus inner cavity
    difference() {
        duct_body();
        // Hollow interior (shell by offset)
        scale([(FAN_SIZE - WALL_T*2)/FAN_SIZE,
               (FAN_SIZE - WALL_T*2)/FAN_SIZE, 1])
            translate([WALL_T, WALL_T, 0])
                duct_body();
    }
}

module exit_vanes() {
    // 3 flow-straightening vanes in the exit nozzle
    vane_count = 3;
    for (i = [0:vane_count-1]) {
        x = FAN_SIZE/2 + NOZZLE_OFFSET[0] - EXIT_W/2 +
            (i + 1) * EXIT_W / (vane_count + 1);
        translate([x, FAN_SIZE/2, DUCT_LENGTH])
            rotate([DIVERGE_ANGLE, 0, 0])
                cube([0.6, EXIT_H, 6]);
    }
}

module fan_duct() {
    translate([0, 0, 3]) {  // Lift above fan flange
        duct_shell();
        exit_vanes();
    }
    fan_flange();
}

// --- Render ---
fan_duct();
