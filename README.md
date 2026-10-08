# Parametric Ammunition Storage Box & Ammo Can Fitment System

A fully parametric, high-density ammunition box generator built in OpenSCAD. Features sliding rail lids, captive sliding dovetail latch mechanisms, flex-fit tensioning, printable conical interlocks, custom watermarking/labeling with auto-scaling text, stripper clip integration, and an automated **Ammo Can Fitment Engine** with multi-orientation previews for military steel and plastic storage cans.

---

## 📁 Repository Structure

- **`ammo_box.scad`**: Primary OpenSCAD parametric design script.
- **`export_ammoboxes.py`**: Python batch-export utility supporting multi-core parallel rendering via Wine + OpenSCAD Nightly (`--backend Manifold`) or native OpenSCAD.
- **`export-ammoboxes.ps1`**: PowerShell batch-export utility for Windows environments.
- **`ammo_box.json`**: OpenSCAD Customizer presets library covering 13 ready-to-use configurations across popular cartridges, containers, and print modes.
- **`cartridge_db.scad`**: Database of 110+ cartridge & shotshell specifications (ANSI/SAAMI standards).
- **`ammocan_db.scad`**: Database of military steel cans (.30 Cal M19A1, .50 Cal M2A1/M2A2, Fat 50, 40mm, 20mm, Mortar cans) and plastic storage boxes (trapezoidal draft support).
- **`qr.scad`**: Pure OpenSCAD QR code renderer for bottom-facing watermark art.
- **`README.md`**: Project documentation and usage guide.

---

## ✨ Features & Architecture

### 1. Advanced Cartridge Support & Guaranteed Wall Spacing
- **110+ Pre-configured Chamberings**: Rimfire (.22 LR, .17 HMR), Handgun (9x19mm, .45 ACP, .357 Mag, 10mm), Rifle (.223/5.56, .308 Win, 6.5 Creedmoor, .30-06, .50 BMG), and Shotshells (10ga, 12ga, 16ga, 20ga, 28ga, .410 bore).
- **Guaranteed Wall Spacing for Shotshells & Rimmed Rounds**: Pocket cell radius calculation enforces `_cell_insc_r = _governing_r + box_inner_wall_thickness / 2`, ensuring solid printed inner wall material exists between adjacent rims even under maximum SAAMI rim tolerances (e.g. 22.73 mm on 12 Gauge).
- **Bottleneck & Straight-Wall Cavities**: Pocket geometry scales neck and body radial clearances independently with step-free transitions to prevent cartridge binding.

### 2. Stripper Clip Modes & Overhead Clearance
- **Column-Axis Spacing**: Extra spacing (`stripper_clip_col_gap`, default 6.0 mm) is applied across columns (X axis), allowing clips to be slid on and off the rims without interference from box walls or adjacent clips.
- **First-Row Clearance**: First row includes automatic gap (`_clip_first_row_gap = 3.5 mm`) ensuring clip guide tabs clear the rear box wall.
- **Modes (`stripper_clip_mode`)**:
  - `none`: Standard ammunition box.
  - `single_column_access`: Optimized for sliding single clips on and off; `assembly_preview` draws exactly 1 clip on the first column for clear visualization.
  - `stored_clips`: Optimized for storing loaded clips inside the closed box; automatically adds overhead height (`_clip_overhead = clip_thickness + 1.2 mm`) to `_ceiling_z` so the lid slides closed over all clips, and preview renders clips across all columns.
- **Standard Presets (`stripper_clip_preset`)**:
  - `5.56mm NATO (10-rd)` (USGI 10-round stamped steel clip: 12.0 x 2.8 mm)
  - `7.62x39mm (10-rd)` (SKS / AK steel clip: 14.2 x 3.2 mm)
  - `7.62x51mm / .308 (5-rd)` (M14 / FAL / Mauser 5-round clip: 14.5 x 3.0 mm)
  - `.30-06 (5-rd)` (M1903 Springfield 5-round clip: 14.5 x 3.0 mm)
  - `7.62x54mmR (5-rd)` (Mosin-Nagant 5-round clip: 17.5 x 3.5 mm)
  - `Custom` (User-configurable clip width and thickness)

### 3. Captive Sliding Dovetail Latch & Print-In-Place System
- **Sidewall Placement**: Located on both outer lid sidewalls ($Y = 0$ and $Y = \text{box\_depth}$).
- **Depth Margin**: Latch dovetail thickness is dynamically constrained to the outer wall skin (`_latch_t = min(1.0, _skin_lid - 0.35)`), guaranteeing it never breaches the rail tongue groove.
- **Positioned Behind Detents**: Position `_latch_x` sits safely behind the first rail detent stud with clear buffer.
- **100% Fully Captive Design**:
  - **Top stop**: Solid ceiling ledge prevents upward travel past the top of the lid.
  - **Bottom stop**: Internal side shoulder tabs (`_latch_sh_w = 1.0 mm`) engage internal stops in the lid track, preventing the latch from falling out when open.
  - **Dovetail engagement**: $15^\circ$ dovetails prevent outward bowing or separation from the lid.
- **Open & Lock Position Detents**: Dual side beads click into upper (open) and lower (lock) dimples in the lid track.
- **Inset Grip Flutes**: Ribbing grooves are cut into the outer face rather than protruding outwards, preserving external box stack clearances.
- **Plating Targets (`render_part`)**:
  - `lid_with_latches`: Print-in-place (PIP) lid with latches suspended in half-travel position with 0.22 mm clearance.
  - `lid_without_latches`: Clean lid body without latches.
  - `latches_in_lid_position`: Latches aligned to the exact coordinate origin of the plated lid for multi-material / multi-extruder slicers.
  - `locking_latch`: Plated standalone latches laid flat on the build plate ($Z = 0$), oriented with outer face down (`latch_plate_face_down = "outer"`) so dovetails slope upward self-supporting.
  - `plated_main` and `plated_all`: Automatically include print-in-place latches.

### 4. Printable Conical Anti-Lift Interlocks & Detents
- **Forward Rail End Interlocks**: Horizontal conical pins protruding from the front rail ends (+X) are strictly intersected with the 2D rail profile (`_rail_bar`). This guarantees the pins never exceed the rail tongue envelope and cannot bind during sliding.
- **Rear Box Wall Interlocks**: Horizontal conical pins on the rear box wall (-X) are positioned high above the rails (`zc = (_seam_z + lid_rail_height + _ceiling_z) / 2`), completely avoiding rail geometry and providing positive anti-lift retention.
- **Spherical Detents**: Fixed rear wall uses spherical snap studs; rail tracks use chamfered dome detents for positive tactile stops.

### 5. Multi-Orientation Tri-Can Preview
- **All 3 Spatial Orientations**:
  - **Upright**: Can sits on bottom ($L \times W \times H$).
  - **On Side**: Can laid on long side ($L \times H \times W$).
  - **On End**: Can standing on short end ($W \times H \times L$).
- **Realistic Shell Geometry**:
  - **100% Full Solid Back Walls**: All three cans render full solid back walls without cutaway holes through the rear hinge face.
  - **Open Lid Openings**: Side and end can shells feature completely open front faces ($Y = 0$) where the lid opening is, covered only by the swinging hinged lid mockups.
  - **Front Viewing Window**: Upright can features a clean viewing window on the front face above a perimeter lip so interior box arrangements are clearly visible.

---

## ⚡ Batch Export Utility (`export_ammoboxes.py`)

A high-performance Python script for batch-exporting STL/3MF files with multi-core parallel processing. Automatically detects Wine OpenSCAD Nightly with Manifold backend for ~100x faster renders compared to CGAL.

### Usage

```bash
# Basic export (9x19mm 8x10 hex and square)
./export_ammoboxes.py -c "9x19mm" -a 8x10

# Export multiple cartridges and arrangements with 6 worker threads
./export_ammoboxes.py -c "9x19mm" ".45 ACP" ".308 Winchester" -a 8x10 10x12 -j 6

# Export specific parts only (e.g. lid with latches and standalone latches)
./export_ammoboxes.py -c "5.56x45mm" -a 8x14 --only box lid_with_latches locking_latch

# Export from an ammo_box.json preset
./export_ammoboxes.py --preset "9mm Luger 100rd Hex (.50 Cal M2A1)"

# Dry run (print OpenSCAD command lines without rendering)
./export_ammoboxes.py -c "9x19mm" -a 10x10 --dry-run
```

---

## 🖨️ Customizer Presets (`ammo_box.json`)

1. `9mm Luger 100rd Hex (.50 Cal M2A1)`
2. `.308 Win 50rd Hex (.50 Cal M2A1)`
3. `5.56 NATO 100rd Stripper Clip (.30 Cal M19A1)`
4. `12 Gauge 25rd Square (Sportsman Dry Box)`
5. `.22 LR 100rd High-Density Hex (HF Plastic 30 Cal)`
6. `.45 ACP 50rd Hex (.50 Cal Tall M2A2)`
7. `6.5 Creedmoor 50rd Hex (Fat 50 PA-108)`
8. `Tri-Can Multi-Orientation Preview Test`
9. `9mm Luger Plated All Parts (Ready to Print)`
10. `12 Gauge 25rd Square Plated Main (Box & Lid)`
11. `5.56 NATO 50rd Stripper Clip (Single Column Access)`
12. `Locking Latch Dovetail Sliders (Standalone Pair)`
13. `.50 BMG 10rd Heavy Square Box (Fat 50 PA-108)`
