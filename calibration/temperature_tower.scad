// ============================================================
// temperature_tower.scad — Parametric Temperature Tower Generator
// 3D Printer Tooling & Calibration System
// ============================================================
// Generates a multi-section temperature test tower.
// Each section is printed at a different temperature to find
// the optimal setting for a given filament.
//
// Each section includes:
//   - Bridging test span
//   - Overhang steps (15°, 30°, 45°, 60°, 75°)
//   - Stringing test pillars
//   - Temperature label (embossed)
//
// Slice with: temperature change at each section Z break.
// Slicer plugin or manual G-code insertion required.
//
// Parameters:
//   START_TEMP   — hottest section (printed first, at bottom)
//   END_TEMP     — coolest section
//   TEMP_STEP    — degrees per section
//   SECTION_H    — height of each test section (mm)
//   TOWER_W      — tower width
//   TOWER_D      — tower depth
// ============================================================

include <../lib/constants.scad>

// --- Parameters ---
START_TEMP   = 230;     // °C (hottest, bottom)
END_TEMP     = 190;     // °C (coolest, top)
TEMP_STEP    = 5;       // °C per section
SECTION_H    = 10;      // mm per section
TOWER_W      = 30;      // mm
TOWER_D      = 20;      // mm
WALL_THK     = WALL;    // Outer wall thickness
BRIDGE_SPAN  = TOWER_W - WALL_THK * 2;  // Full internal span
OVERHANG_W   = 8;       // Overhang feature width
STRING_D     = 3;       // Stringing pillar diameter
STRING_GAP   = 8;       // Gap between string pillars
$fn          = 48;

// Computed
SECTION_COUNT = (START_TEMP - END_TEMP) / TEMP_STEP + 1;
TOTAL_H       = SECTION_COUNT * SECTION_H;

// ============================================================
module tower_shell() {
    // Outer shell, full height
    difference() {
        cube([TOWER_W, TOWER_D, TOTAL_H]);
        // Hollow interior
        translate([WALL_THK, WALL_THK, -0.5])
            cube([TOWER_W - WALL_THK*2,
                  TOWER_D - WALL_THK*2,
                  TOTAL_H + 1]);
    }
}

module bridge_test(z_base) {
    // A bridge across the full tower width, 2mm thick
    bridge_h = 2;
    translate([WALL_THK, WALL_THK, z_base + SECTION_H - bridge_h])
        cube([BRIDGE_SPAN, WALL_THK, bridge_h]);
}

module overhang_steps(z_base) {
    // Staircase overhang: 15, 30, 45, 60, 75 degrees
    angles = [15, 30, 45, 60, 75];
    step_w = OVERHANG_W / len(angles);
    for (i = [0:len(angles)-1]) {
        a  = angles[i];
        sw = step_w;
        sh = sw * tan(a);
        translate([TOWER_W, TOWER_D/2 - OVERHANG_W/2 + i*sw, z_base])
            rotate([0, -90, 0])
                linear_extrude(sh + WALL_THK)
                    polygon([[0,0],[sw,0],[sw, sw * tan(a)]]);
    }
}

module stringing_pillars(z_base) {
    // Two thin pillars to test stringing across gap
    for (side = [-1, 1]) {
        translate([TOWER_W/2 + side * STRING_GAP/2,
                   TOWER_D + STRING_GAP, z_base])
            cylinder(d=STRING_D, h=SECTION_H * 0.8);
    }
}

module temp_label(z_base, temp) {
    // Embossed temperature label on front face
    translate([TOWER_W/2, -0.1, z_base + SECTION_H * 0.45])
        rotate([90, 0, 0])
            linear_extrude(0.5)
                text(str(temp, "°"), size=4, halign="center", valign="center",
                     font="Liberation Sans:style=Bold");
}

module section_floor(z_base) {
    // Thin floor every section for bridge reference
    translate([WALL_THK, WALL_THK, z_base])
        cube([TOWER_W - WALL_THK*2, TOWER_D - WALL_THK*2, 0.6]);
}

module temperature_tower() {
    // Base reinforcement
    difference() {
        hull() {
            cube([TOWER_W, TOWER_D, 2]);
            translate([FILLET_LG, FILLET_LG, -FILLET_LG])
                sphere(r=FILLET_LG);
            translate([TOWER_W-FILLET_LG, FILLET_LG, -FILLET_LG])
                sphere(r=FILLET_LG);
        }
    }

    // Tower shell
    tower_shell();

    // Sections — bottom is hottest
    for (i = [0:SECTION_COUNT-1]) {
        temp   = START_TEMP - i * TEMP_STEP;
        z_base = i * SECTION_H;

        // Section floor
        section_floor(z_base);

        // Test features
        bridge_test(z_base);
        overhang_steps(z_base);
        stringing_pillars(z_base);
        temp_label(z_base, temp);
    }
}

// --- Render ---
temperature_tower();
