# Calibration Guide

Complete step-by-step workflow for calibrating an FDM 3D printer using the tools in this library. Follow in order — each step builds on the previous.

---

## Step 1: Bed Tramming (Bed Leveling Tool)

**Goal:** Ensure the bed is flat and parallel to the XY gantry plane.

**Tools needed:** `bed_leveling_tool.scad`, paper (for comparison)

1. Heat bed and nozzle to normal operating temperatures
2. Home all axes
3. Disable steppers: `M84`
4. Place the Bed Leveling Tool on a bed corner, flat side down
5. Manually move the printhead over that corner
6. Lower the nozzle until it *just* touches the **0.2 mm step** (reference step)
7. Lock that Z position in your slicer's Z-offset
8. Move to each remaining corner and center — adjust leveling screws until the nozzle touches the same step consistently
9. Repeat until all 5 positions are within ±0.05 mm of each other

**Tips:**
- The tactile "drag" feel at 0.2 mm (paper thickness) should match across all positions
- Use the higher steps (0.3–0.5 mm) first to rough-in, then fine-tune at 0.2 mm
- Mesh bed leveling (ABL) still benefits from good manual tramming as a starting point

---

## Step 2: Extruder E-Steps Calibration

**Goal:** Ensure the extruder feeds exactly the commanded length of filament.

**Tools needed:** `extruder_mark_jig.scad`, digital calipers

1. Print the Extruder Mark Jig in the correct filament diameter (1.75 or 2.85 mm)
2. Load filament and heat hotend to normal temperature
3. Clip jig to filament, align **"0" mark** flush with the extruder intake port
4. Send: `G92 E0` (zero extruder position)
5. Send: `G1 E100 F100` (extrude 100 mm slowly)
6. Measure from intake port to the "0" mark — this is the actual extrusion distance
7. Calculate new E-steps:

```
new_E_steps = (current_E_steps × 100) / measured_distance
```

8. Apply: `M92 E[new_value]`
9. Save: `M500`
10. Repeat steps 4–9 until measured distance = 100 mm ± 0.5 mm

**Example:**
- Current E-steps: 93
- Commanded: 100 mm
- Measured: 95.4 mm
- New E-steps: (93 × 100) / 95.4 = **97.5**

---

## Step 3: XYZ Dimensional Accuracy

**Goal:** Ensure printed dimensions match designed dimensions.

**Tools needed:** `calibration_cube.scad`, digital calipers (0.01 mm resolution)

1. Print the calibration cube with these settings:
   - Layer height: 0.2 mm
   - 4 perimeters, 40% infill
   - No supports
2. Let cool completely (at least 30 minutes)
3. Measure X, Y, Z outer dimensions at three positions each
4. Measure bore inner diameter (should = `BORE_D`, default 10.0 mm)
5. Measure pin outer diameter (should = `PIN_D`, default 5.0 mm)

**Adjusting steps/mm for X, Y, Z:**

```
new_steps = (current_steps × nominal_size) / measured_size
```

Apply via `M92 X[x] Y[y] Z[z]`, then `M500`.

**Tolerance targets:**

| Feature | Target |
|---|---|
| Outer X/Y/Z | ± 0.2 mm |
| Bore ID | ± 0.1 mm |
| Pin OD | ± 0.05 mm |
| Wall columns | Exactly 1×, 2×, 3×, 4× nozzle width |

**Note:** If bore and outer dimensions are both off in the same direction, adjust steps/mm. If bore is correct but outer is wrong (or vice versa), the issue is likely extrusion width / flow rate calibration — see Step 5.

---

## Step 4: Temperature Optimization

**Goal:** Find the optimal print temperature for a specific filament spool.

**Tools needed:** `temperature_tower.scad`

1. Set `START_TEMP` and `END_TEMP` for your filament type:
   - PLA: 220 → 190 °C
   - PETG: 245 → 220 °C
   - ABS: 255 → 230 °C
   - ASA: 260 → 235 °C
2. Print the temperature tower
3. Configure slicer to change temperature at each section break:
   - **PrusaSlicer:** Custom G-code → "After layer change G-code": `{if layer_z==10}M104 S225{endif}`
   - **OrcaSlicer:** Built-in temperature tower wizard
   - **Cura:** "ChangeAtZ" plugin
4. Evaluate each section:
   - **Bridging:** Clean underside without drooping = good
   - **Overhangs:** Steepest angle without curling = good
   - **Stringing:** Fewest wisps between pillars = good
   - **Surface:** Smoothest top surface = good
5. Pick the temperature where bridging, overhangs, and stringing are all acceptable
6. Update your filament profile

---

## Step 5: Flow Rate / Extrusion Multiplier

**Goal:** Fine-tune the actual plastic volume extruded per unit.

**No special tool needed** — use the wall thickness test columns on the Calibration Cube.

1. Print the calibration cube
2. Measure the wall thickness of the single-perimeter column (should = `NOZZLE` width, default 0.4 mm)
3. Calculate flow multiplier:

```
new_flow = (current_flow × target_width) / measured_width
```

4. Apply in slicer as "Extrusion Multiplier" or "Flow Rate"

**Targets by feature:**
- Single wall: 0.38–0.42 mm
- Solid top surface: smooth, no gaps, no ridges
- Bridge: no sagging at 12 mm span

---

## Maintenance Workflow

**Weekly:**
- Clean nozzle exterior with brass brush (Nozzle Cleaner — Brush Holder)
- Check for filament debris in PTFE tube entrance

**Monthly:**
- Cold-pull nozzle using acupuncture needles (Nozzle Cleaner — Needle Guide)
- Dry filament if printing hygroscopic materials (Filament Dryer Insert)
- Re-run Steps 1–3 if print quality has drifted

**Per new filament spool:**
- Run Step 4 (Temperature Tower) for each new filament brand/color
- Verify E-steps haven't drifted (Step 2)

---

## Quick Reference: G-Code Commands

| Command | Purpose |
|---|---|
| `G28` | Home all axes |
| `G92 E0` | Zero extruder position |
| `G1 E100 F100` | Extrude 100 mm at 100 mm/min |
| `M92 X Y Z E` | Set steps/mm |
| `M503` | Report current settings |
| `M500` | Save settings to EEPROM |
| `M84` | Disable steppers |
| `M104 S[temp]` | Set hotend temperature (no wait) |
| `M190 S[temp]` | Set bed temperature (wait) |
