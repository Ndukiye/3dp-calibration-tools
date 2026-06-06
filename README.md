# 3D Printer Tooling & Calibration System

A comprehensive set of parametric OpenSCAD tools for 3D printer maintenance, calibration, and optimization. Every component is fully variable-driven — change one parameter and the entire model updates accordingly.

---

## Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Tools Reference](#tools-reference)
  - [Bed Leveling Tool](#1-bed-leveling-tool)
  - [XYZ Calibration Cube](#2-xyz-calibration-cube)
  - [Extruder Mark Jig](#3-extruder-mark-jig)
  - [Temperature Tower](#4-temperature-tower)
  - [Filament Dryer Insert](#5-filament-dryer-insert)
  - [Nozzle Cleaner Tool](#6-nozzle-cleaner-tool)
  - [Fan Duct](#7-fan-duct)
- [Library: constants.scad](#library-constantsscad)
- [Print Settings](#print-settings)
- [Calibration Procedures](#calibration-procedures)
- [Requirements](#requirements)
- [License](#license)

---

## Overview

This project addresses the full maintenance loop of FDM 3D printing:

| Category | Tools |
|---|---|
| **Bed Calibration** | Stepped feeler gauge, Z-offset reference |
| **Dimensional Accuracy** | XYZ calibration cube with bore + pin features |
| **Extrusion** | E-steps calibration marking jig |
| **Temperature Tuning** | Parametric temperature tower (bridging, overhangs, stringing) |
| **Filament Care** | Dryer spool insert with airflow optimization |
| **Nozzle Maintenance** | Needle guide block, brass brush holder |
| **Airflow** | Parametric part-cooling fan duct |

All tools use a shared `lib/constants.scad` with global tolerances, hardware dimensions, and utility modules so every part is consistent.

---

## Project Structure

```
3dp-calibration-tools/
├── main.scad                        # Renders all parts on one build plate
├── lib/
│   └── constants.scad               # Shared constants, utilities, tolerances
├── calibration/
│   ├── bed_leveling_tool.scad       # Stepped feeler gauge
│   ├── calibration_cube.scad        # XYZ accuracy cube
│   ├── extruder_mark_jig.scad       # E-steps measurement jig
│   └── temperature_tower.scad       # Multi-section temp test tower
├── maintenance/
│   ├── filament_dryer_insert.scad   # Spool holder for dryer boxes
│   └── nozzle_cleaner_tool.scad     # Needle guide + brush holder
├── tools/
│   └── fan_duct.scad                # Parametric part-cooling duct
├── docs/
│   └── calibration_guide.md         # Step-by-step calibration workflow
└── README.md
```

---

## Tools Reference

### 1. Bed Leveling Tool

**File:** `calibration/bed_leveling_tool.scad`

A precision stepped feeler gauge for manual bed tramming (leveling). Unlike paper, this gives you a repeatable, physically calibrated reference.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `STEP_COUNT` | 5 | Number of height steps |
| `STEP_RISE` | 0.1 mm | Height increment per step |
| `REFERENCE_H` | 0.2 mm | Marked reference step (standard paper thickness) |
| `BASE_W` | 60 mm | Base platform width |
| `HANDLE_H` | 22 mm | Handle height |

**Features:**
- 5 steps in 0.1 mm increments (0.1 → 0.5 mm)
- Engraved height labels on each step face
- Reference arrow marks the paper-thickness equivalent step
- Thumb groove in handle for ergonomic grip
- Bottom registration dimples for tactile orientation

**Usage:**
1. Heat bed and nozzle to normal operating temperature
2. Place tool on bed corner, flat side down
3. Jog nozzle down until it just touches the reference step
4. Note Z offset — repeat at all four corners and center
5. Adjust tramming screws until consistent across all positions

---

### 2. XYZ Calibration Cube

**File:** `calibration/calibration_cube.scad`

A multi-feature test cube for dialing in dimensional accuracy. Goes beyond simple cubes by including a precision bore and pin for measuring both inner and outer diameter accuracy.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `CUBE_SIZE` | 20.0 mm | Nominal outer dimension |
| `BORE_D` | 10.0 mm | Nominal bore diameter |
| `PIN_D` | 5.0 mm | Nominal pin outer diameter |
| `WALL_STEPS` | 4 | Wall thickness test columns |
| `BRIDGE_SPAN` | 12.0 mm | Bridge test width |

**Features:**
- X / Y / Z face labels (embossed)
- Precision vertical bore — measure with calipers, should read `BORE_D`
- Precision pin rising from top face — measure outer diameter
- Corner inspection cutout to examine layer adhesion
- Bridge test spans the corner cutout
- Wall thickness test columns (1×, 2×, 3×, 4× nozzle width)

**Measurement procedure:**
1. Print and let cool completely
2. Measure X, Y, Z dimensions — compare to `CUBE_SIZE`
3. Measure bore ID with calipers — should equal `BORE_D ± 0.1`
4. Measure pin OD — should equal `PIN_D ± 0.05`
5. Adjust steps/mm in firmware: `new_steps = (current_steps × nominal) / measured`

---

### 3. Extruder Mark Jig

**File:** `calibration/extruder_mark_jig.scad`

A clip-on filament marking jig for precise E-steps (extruder steps-per-mm) calibration. Eliminates the imprecision of eyeballing marks on filament.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `FILAMENT_D` | 1.75 mm | Filament diameter (also 2.85) |
| `MARK_SPACING` | [10,20...100] mm | Reference mark positions |
| `JIG_WALL` | 2.5 mm | Wall around filament bore |

**Features:**
- Clip-on design, no tools needed to attach
- Precision reference marks at 10, 20, 30, 40, 50, 75, and 100 mm
- Engraved labels at each mark position
- "0" zero reference mark (wider/deeper for easy identification)
- Available for 1.75 mm and 2.85 mm filament (change `FILAMENT_D`)
- Lightweight cutouts to reduce material use

**E-steps calibration procedure:**
1. Heat hotend to normal print temperature
2. Clip jig to filament, align "0" mark with the extruder intake port
3. In your slicer or terminal: send `G1 E100 F100` (extrude 100 mm at 100 mm/min)
4. Measure the distance from extruder intake to the "0" mark
5. Calculate: `new_E_steps = (current_E_steps × 100) / distance_moved`
6. Update: `M92 E[new_value]` then `M500` to save

---

### 4. Temperature Tower

**File:** `calibration/temperature_tower.scad`

A parametric temperature test tower. Each section is printed at a different temperature to visually identify optimal print temperature for a specific filament.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `START_TEMP` | 230 °C | Hottest section (printed first, at bottom) |
| `END_TEMP` | 190 °C | Coolest section (top) |
| `TEMP_STEP` | 5 °C | Temperature change per section |
| `SECTION_H` | 10 mm | Height of each test section |
| `TOWER_W` | 30 mm | Tower width |

**Features per section:**
- Bridging test (full width span)
- Overhang steps at 15°, 30°, 45°, 60°, 75°
- Stringing test pillars with gap
- Embossed temperature label

**Slicer setup:**
- Enable "Change filament" or "Pause at layer" at each section break
- Insert `M104 S[temp]` G-code at each section start Z
- Most slicers (PrusaSlicer, Cura, OrcaSlicer) support this with custom G-code per layer

---

### 5. Filament Dryer Insert

**File:** `maintenance/filament_dryer_insert.scad`

A parametric spool support insert for food dehydrators and filament dryer boxes. Lifts the spool off the tray floor to maximize airflow around all surfaces.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `SPOOL_ID` | 52.0 mm | Spool inner hub diameter |
| `SPOOL_W_MAX` | 90.0 mm | Widest spool to support |
| `ARM_COUNT` | 3 | Number of support arms |
| `TRAY_CLEARANCE` | 12.0 mm | Gap below spool to tray floor |
| `HUB_WALL` | 3.5 mm | Hub wall thickness |

**Compatible with:**
- Sunlu S1 / S2 filament dryers
- EIBOS Cyclopes
- Generic food dehydrators 240–300 mm interior diameter

**Features:**
- Central hub fits inside spool's inner hub for stable centering
- Three support arms with retention fingers hook over spool lips
- Hollow feet raise the entire assembly off the tray
- Two rings of ventilation holes in the hub body
- Lightweight arm construction reduces print time

---

### 6. Nozzle Cleaner Tool

**File:** `maintenance/nozzle_cleaner_tool.scad`

A two-part tool set for nozzle maintenance:

**Part 1 — Needle Guide Block:** Stores acupuncture needles for cold-pull clog clearing. Each slot has a funnel that tapers to the exact nozzle orifice size, preventing the wrong needle from being inserted.

| Parameter | Default | Description |
|---|---|---|
| `NEEDLE_SIZES` | [0.25,0.3,0.35,0.4,0.6] | Nozzle diameters in mm |
| `NEEDLE_STORE_H` | 40 mm | Storage pocket depth |
| `GUIDE_H` | 12 mm | Funnel guide height |

**Part 2 — Brass Brush Handle:** Ergonomic handle for brass wire brushes used to clean the outside of nozzles and heater blocks.

| Parameter | Default | Description |
|---|---|---|
| `BRUSH_D` | 10 mm | Brush head OD |
| `HANDLE_L` | 90 mm | Handle length |
| `KNURL_RINGS` | 12 | Grip knurl count |

**To print both parts:** In the file, uncomment `brush_holder()` and comment out (or keep) `needle_guide_block()`. Print separately.

---

### 7. Fan Duct

**File:** `tools/fan_duct.scad`

A parametric part-cooling fan duct with smooth hull-based internal geometry. Customize the outlet position to point exactly at your nozzle tip.

**Key parameters:**

| Parameter | Default | Description |
|---|---|---|
| `FAN_SIZE` | 40 mm | Fan square dimension (30 or 40) |
| `NOZZLE_OFFSET` | [20, 0] mm | X/Y offset from fan to nozzle |
| `EXIT_W` | 16 mm | Exit slot width |
| `EXIT_H` | 2.5 mm | Exit slot height |
| `DIVERGE_ANGLE` | 40° | Downward angle of exit nozzle |
| `WALL_T` | 1.6 mm | Duct wall thickness |

**Features:**
- Bolt-on fan flange with standard hole patterns
- Hull-based smooth internal transition (minimal flow turbulence)
- 3 flow-straightening vanes at exit
- M3 set-screw mounting for brush holder (Part 2)
- Compatible with 30 mm and 40 mm axial fans

---

## Library: constants.scad

**File:** `lib/constants.scad`

Shared constants and utility modules used by all tools. Modify here to globally adjust tolerances, wall thicknesses, and hardware fits.

### Global constants

| Constant | Value | Purpose |
|---|---|---|
| `TOLERANCE` | 0.2 mm | Standard fit tolerance |
| `TIGHT_TOL` | 0.1 mm | Precision / press fit |
| `LOOSE_TOL` | 0.35 mm | Sliding fit |
| `WALL` | 2.4 mm | Standard wall thickness |
| `LAYER_H` | 0.2 mm | Layer height reference |
| `NOZZLE` | 0.4 mm | Nozzle diameter |
| `FILLET_SM/MD/LG` | 0.8/1.5/3.0 mm | Fillet radii |

### Utility modules

| Module | Description |
|---|---|
| `rounded_box(size, r)` | Minkowski-rounded box |
| `chamfered_cylinder(d, h, ch)` | Chamfered cylinder for bed adhesion |
| `screw_hole(shaft_d, head_d, head_h, depth)` | Countersunk through-hole |
| `nut_trap(w, h)` | Blind hex nut trap |
| `label(text, size, depth)` | Embossed text label |
| `slot(w, l, h)` | Elongated slot (hull of two cylinders) |
| `dovetail_2d(w, h, angle)` | 2D dovetail profile |
| `hole_grid(cols, rows, spacing, d, h)` | Regular grid of holes |

---

## Print Settings

Recommended settings for all tools in this library:

| Setting | Value | Notes |
|---|---|---|
| **Layer height** | 0.2 mm | Required for accurate step features |
| **Perimeters** | 3–4 | Structural integrity for calibration tools |
| **Infill** | 30–40% | Grid or gyroid |
| **Material** | PETG or ASA | Heat-resistant for near-hotend tools |
| **Supports** | Per part — see below | Fan duct may need minimal supports |
| **First layer** | 105% width | Elephant foot compensation |

**Per-part support notes:**

| Part | Supports needed |
|---|---|
| Bed Leveling Tool | None |
| Calibration Cube | None |
| Extruder Mark Jig | None |
| Temperature Tower | None (self-testing) |
| Filament Dryer Insert | Light supports under arm fingers |
| Needle Guide Block | None |
| Brass Brush Handle | None |
| Fan Duct | Minimal — only if exit angle > 45° |

---

## Calibration Procedures

See [`docs/calibration_guide.md`](docs/calibration_guide.md) for the complete step-by-step calibration workflow in recommended order:

1. Mechanical bed tramming (Bed Leveling Tool)
2. Z-offset fine tuning
3. E-steps calibration (Extruder Mark Jig)
4. XYZ dimensional accuracy (Calibration Cube)
5. Temperature optimization (Temperature Tower)
6. Flow rate / extrusion multiplier

---

## Requirements

- **OpenSCAD** 2021.01 or later — [openscad.org](https://openscad.org)
- **Font:** Liberation Sans / Liberation Mono (included with most Linux distributions; on Windows/macOS install from the Liberation Fonts package)
- **Build plate:** Minimum 200 × 200 mm for individual parts; 250 × 250 mm for `main.scad` full layout
- **Calipers:** Digital calipers to 0.01 mm resolution recommended for measurement steps

---

## License

MIT License — free to use, modify, and distribute. Attribution appreciated but not required.
