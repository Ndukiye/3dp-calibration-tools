// ============================================================
// filament_dryer_insert.scad — Parametric Spool Insert for Filament Dryers
// 3D Printer Tooling & Calibration System
// ============================================================
// Fits inside common food dehydrators / filament dryer boxes to:
//   - Hold spool off the tray floor for full airflow
//   - Support multiple spool widths via adjustable arms
//   - Reduce spool contact points to minimize heat transfer loss
//
// Compatible with: Sunlu S1/S2, EIBOS Cyclopes, generic trays 240-300mm ID
//
// Parameters:
//   SPOOL_ID       — spool inner hub diameter (standard = 52mm)
//   SPOOL_W_MAX    — widest spool to support (mm)
//   ARM_COUNT      — number of support arms (3 = stable + light)
//   TRAY_CLEARANCE — gap below spool to tray floor (for airflow)
//   HUB_WALL       — wall thickness of central hub
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
SPOOL_ID        = 52.0;     // Spool inner hub diameter (mm)
SPOOL_W_MAX     = 90.0;     // Max spool width to support
ARM_COUNT       = 3;        // Support arms
TRAY_CLEARANCE  = 12.0;     // Airflow gap below spool
HUB_WALL        = 3.5;      // Hub wall thickness
ARM_W           = 14.0;     // Arm width
ARM_T           = 4.0;      // Arm thickness
ARM_LENGTH      = 40.0;     // Arm reach from hub center
FINGER_H        = 8.0;      // Spool retention finger height
FINGER_T        = 3.0;      // Finger thickness
VENT_D          = 6.0;      // Ventilation hole diameter
VENT_RINGS      = 2;        // Rings of vent holes in hub
$fn             = 60;

// Computed
HUB_OD  = SPOOL_ID - TOLERANCE * 2;   // Fits inside spool hub
HUB_H   = SPOOL_W_MAX + FINGER_H * 2; // Total hub height
ARM_Z   = (HUB_H - ARM_T) / 2;        // Arm Z at mid height

// ============================================================
module central_hub() {
    difference() {
        // Hub cylinder
        cylinder(d=HUB_OD, h=HUB_H);

        // Hollow core
        translate([0, 0, -0.5])
            cylinder(d=HUB_OD - HUB_WALL * 2, h=HUB_H + 1);

        // Ventilation holes — two rings
        for (ring = [0:VENT_RINGS-1]) {
            ring_r = (HUB_OD/2 - HUB_WALL/2);
            hole_count = 6 + ring * 6;
            z_positions = [HUB_H * 0.25 + ring * (HUB_H * 0.5 / VENT_RINGS),
                           HUB_H * 0.75 - ring * (HUB_H * 0.5 / VENT_RINGS)];
            for (z = z_positions)
                for (a = [0:360/hole_count:359])
                    rotate([0, 0, a])
                        translate([ring_r, 0, z])
                            rotate([0, 90, 0])
                                cylinder(d=VENT_D, h=HUB_WALL + 1, center=true);
        }
    }
}

module support_arm() {
    // Tapered arm with spool-lip retention finger
    difference() {
        union() {
            // Main arm — tapers from hub to tip
            hull() {
                translate([HUB_OD/2 - 2, -ARM_W/2, 0])
                    cube([2, ARM_W, ARM_T]);
                translate([ARM_LENGTH, -ARM_W/3, 0])
                    cube([2, ARM_W*2/3, ARM_T]);
            }
            // Retention finger (hooks over spool lip)
            translate([ARM_LENGTH, -ARM_W/3, ARM_T])
                cube([ARM_W*2/3, ARM_W*2/3, FINGER_H]);
            translate([ARM_LENGTH + ARM_W/6, 0, ARM_T + FINGER_H])
                rotate([0, 90, 0])
                    cylinder(d=FINGER_T * 2, h=ARM_W/3, center=true);
        }
        // Lightweight cutout in arm body
        translate([HUB_OD/2 + 8, -ARM_W/4, -0.5])
            cube([ARM_LENGTH - HUB_OD/2 - 12, ARM_W/2, ARM_T + 1]);
    }
}

module tray_feet() {
    // Three feet to raise the insert off the dryer tray
    foot_r = 6;
    for (a = [0:120:359]) {
        rotate([0, 0, a])
            translate([ARM_LENGTH * 0.7, 0, -TRAY_CLEARANCE])
                difference() {
                    chamfered_cylinder(d=foot_r*2, h=TRAY_CLEARANCE, ch=1);
                    // Hollow foot to save material
                    translate([0, 0, -0.5])
                        cylinder(d=foot_r*2 - MIN_WALL*2, h=TRAY_CLEARANCE - WALL);
                }
    }
}

module filament_dryer_insert() {
    union() {
        central_hub();

        // Arms at ARM_Z height
        for (a = [0:360/ARM_COUNT:359])
            rotate([0, 0, a])
                translate([0, 0, ARM_Z])
                    support_arm();

        tray_feet();
    }
}

// --- Render ---
filament_dryer_insert();
