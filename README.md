# Parametric Ammunition Storage Box & Ammo Can Fitment System

A fully parametric, high-density ammunition box generator built in OpenSCAD. Features sliding rail lids, captive sliding dovetail latch mechanisms, flex-fit tensioning, printable conical interlocks, custom watermarking/labeling with auto-scaling text, stripper clip integration, and an automated **Ammo Can Fitment Engine** with multi-orientation previews and **Ideal Ammo Can Fill** for military steel and plastic storage cans.

---

## 📁 Repository Structure

- **`ammo_box.scad`**: Primary OpenSCAD parametric design script.
- **`export_ammoboxes.py`**: Python batch-export utility supporting multi-core parallel rendering via Wine + OpenSCAD Nightly (`--backend Manifold`) or native OpenSCAD.
- **`export-ammoboxes.ps1`**: PowerShell batch-export utility for Windows environments.
- **`ammo_box.json`**: OpenSCAD Customizer presets library covering 21 ready-to-use configurations across popular cartridges, containers, and print modes.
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

### 2. Stripper Clip Spacing & Multi-Column Modes
- **Room Before First Column**: Automatic clearance (`_clip_wall_gap_x = stripper_clip_col_gap`) is added before the first column and after the last column to clear clip end tabs from the sidewalls.
- **Single Column Access Mode (`single_column_access`)**: Clearance between columns is equal to clearance between first column and wall (`stripper_clip_col_gap`). Preview renders a clip holding cartridges on the *second* column (`col = 1`) to leave the first column visible for reference.
- **Stored Clips Mode (`stored_clips`)**: Clearance between columns is double the clearance between first column and wall (`2 * stripper_clip_col_gap`), allowing two clip bodies/flanges to sit back-to-back between adjacent columns. Overhead space (`_clip_overhead = clip_thickness + 1.2 mm`) is added to ceiling height so the lid slides closed over all stored clips.
- **First-Row Clearance**: First row includes automatic gap (`_clip_first_row_gap = max(3.5, stripper_clip_row_clearance + 3.5)`) ensuring clip guide tabs clear the rear box wall.
- **Standard Presets (`stripper_clip_preset`)**:
  - `5.56mm NATO (10-rd)` (USGI 10-round stamped steel clip: 12.0 x 2.8 mm)
  - `7.62x39mm (10-rd)` (SKS / AK steel clip: 14.2 x 3.2 mm)
  - `7.62x51mm / .308 (5-rd)` (M14 / FAL / Mauser 5-round clip: 14.5 x 3.0 mm)
  - `.30-06 (5-rd)` (M1903 Springfield 5-round clip: 14.5 x 3.0 mm)
  - `7.62x54mmR (5-rd)` (Mosin-Nagant 5-round clip: 17.5 x 3.5 mm)
  - `Custom` (User-configurable clip width and thickness)

### 3. Captive Sliding Dovetail Latch & Print-In-Place System
- **Captive Stop Ledge Near Top Edge**: Stop shoulder on the latch is designed thin (`_latch_sh_h = min(1.6, max(1.0, _latch_h * 0.15))`) near the top edge, maximizing the length of main dovetail engagement and vertical travel.
- **Customizable Dimensions**: Adjustable latch width (`locking_latch_width`, default 10 mm) and detent bead/dimple size (`locking_latch_detent_diameter = 0.9 mm`).
- **PiP Plating Alignment**: Print-in-place (PiP) lid parts are plated with the latch in full locked position (`z_off = _seam_z + box_lid_clearance - locking_latch_travel + c`), ensuring detent beads and dimples align during printing.
- **Clean Part Selection (`render_part`)**:
  - `lid`: Includes print-in-place latches by default (when `locking_latch_enable = true`).
  - `lid_only`: Latchless lid model.
  - `lid_backed`: Lid with print-in-place latches and opaque text backing plaque.
  - `lid_only_backed`: Latchless lid with opaque text backing plaque.
  - `latches_only`: Standalone latches printed flat on the build plate at $Z = 0$.
  - `latches_in_lid_position`: Latches aligned to lid coordinate origin for multi-material printing.
  - `box`, `box_backed`, `box_labels`, `box_backing`, `lip`, `plated_all`, `tri_can_preview`, `lapping_cartridge`.

### 4. Printable Conical Anti-Lift Interlocks & Detents
- **Rear Box Wall Anti-Lift Pins**: Horizontal conical pins on the rear box wall (-X) are positioned halfway between the top of the rail and the top of the wall (`zc = ((_seam_z + lid_rail_height) + (_ceiling_z - box_lid_clearance)) / 2`), ensuring ample solid wall material above and below the pin while eliminating rail interference.
- **Side Rail Detents**: Sited proudly along the rail flare interface (`_rail_u_face + (_detent_r - _detent_eng)`), guaranteeing full detent engagement (0.8 mm standard) into mating lid track sockets without shrinking or over-insetting.
- **Forward Rail End Interlocks**: Forward conical pins (+X) at the rail ends are intersected directly with the 2D rail profile (`_rail_bar`). This ensures the pin serves as a self-centering lead-in while never exceeding the rail boundary.
- **Deprecated `rail_lead_length`**: `rail_lead_length = 0` (deprecated); the conical rail end pin acts as the lead-in, eliminating rail shortening and lead flare.

### 5. Ideal Ammo Can Fill (Upright Trapezoidal Cans)
- **Dynamic Tier Scaling (`container_ideal_fill_enable`)**: For upright trapezoidal cans, the bottom layer (Tier 0) uses base dimensions. For each level $k > 0$, the fitment engine checks if extra columns or rows can fit in the expanding interior envelope $L_k \times W_k$ while keeping the same box count $N_x \times N_y$ and arrangement.
- **Constrained Search**: Constrained by `container_max_columns`, `container_max_rows`, and `container_max_rounds_per_box`.
- **Tier Selector (`ideal_fill_tier`)**: Selects which tier box to produce (0 = Base, 1 = Tier 1, etc.).
- **Nesting Alignment**: The bottom nesting ring of Tier $k > 0$ is sized to fit over the lid of Tier $k - 1$ (`_prev_cols`, `_prev_rows`) and offset by `dx = (W_k - W_{k-1}) / 2` and `dy = (D_k - D_{k-1}) / 2`, centering the stack as it expands outward from the can center.
- **Console Echo**: Displays complete tier breakdown with round counts and capacity gain percentage.

### 6. Multi-Orientation Tri-Can Preview
- **All 3 Spatial Orientations**: Upright ($L \times W \times H$), On Side ($L \times H \times W$), On End ($W \times H \times L$).
- **Clean Centering & Plumb Stacking**: Boxes stack vertically without tier offsets and are centered cleanly within each can shell orientation.
- **Realistic Shell Geometry**: Solid back walls, open front faces with hinged lid mockups, and front viewing window on the upright can.
- **Fitment Leaderboard**: Ranks fitments from highest to lowest round capacity across all 3 orientations and Hex/Square packing.

---

## ⚡ Batch Export Utility (`export_ammoboxes.py`)

A high-performance Python script for batch-exporting STL/3MF files with multi-core parallel processing. Auto-detects native OpenSCAD or Wine OpenSCAD Nightly with Manifold backend.

### Usage

```bash
# Basic export (9x19mm 6x7 hex and square)
./export_ammoboxes.py -c "9x19mm" -a 6x7

# Export multiple cartridges with 6 worker threads
./export_ammoboxes.py -c "9x19mm" ".45 ACP" ".308 Winchester" -a 8x10 10x12 -j 6

# Export specific parts only
./export_ammoboxes.py -c "5.56x45mm" -a 8x14 --only box lid lid_only latches_only lip

# Export from an ammo_box.json preset
./export_ammoboxes.py --preset "9mm Luger 50rd Hex (.50 Cal M2A1)"

# Dry run (print OpenSCAD command lines without rendering)
./export_ammoboxes.py -c "9x19mm" -a 6x7 --dry-run
```

---

## 🖨️ Validation Presets (`ammo_box.json`)

Clean, focused presets covering basic feature validation:
1. `9mm Luger 50rd Hex (.50 Cal M2A1)`: Standard handgun cartridge, hex packing, .50 Cal M2A1 can fitment.
2. `.308 Win 50rd Hex (.50 Cal M2A1)`: Full-power profiled bottleneck rifle cartridge with spire point bullet.
3. `5.56 NATO 100rd Stripper Clip (.30 Cal M19A1)`: Intermediate rifle cartridge in single-column stripper clip access mode.
4. `5.56 NATO 50rd Stripper Clip Stored (.30 Cal M19A1)`: Stored stripper clip mode with double column spacing and lid overhead clearance.
5. `12 Gauge 25rd Square (Sportsman Dry Box)`: Rimmed shotshell square packing with rim counterbores in plastic sportsman dry box.
6. `.22 LR 100rd High-Density Hex (HF Plastic 30 Cal)`: Rimfire cartridge in compact Harbor Freight plastic can.
7. `Standalone Locking Latches Pair`: Dovetail latch sliders plated flat on build plate for dedicated printing.
8. `Tri-Can Multi-Orientation Preview Test`: Side-by-side preview and fitment leaderboard across all 3 can orientations.
