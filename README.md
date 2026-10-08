# Parametric Ammunition Storage Box & Ammo Can Fitment System

A fully parametric, high-density ammunition box generator built in OpenSCAD. Features sliding rail lids, captive sliding dovetail latch mechanisms, flex-fit tensioning, 100% support-free printable interlocks, custom watermarking/labeling, and an automated **Ammo Can Fitment Engine** with multi-orientation previews for military steel and plastic storage cans.

---

## 📁 Repository Structure

- **`ammo_box.scad`**: Primary OpenSCAD parametric design script.
- **`ammo_box.json`**: OpenSCAD Customizer presets library covering 8 ready-to-use configurations across popular cartridges and containers.
- **`cartridge_db.scad`**: Database of 110+ cartridge & shotshell specifications (ANSI/SAAMI standards).
- **`ammocan_db.scad`**: Database of military steel cans (.30 Cal M19A1, .50 Cal M2A1/M2A2, Fat 50, 40mm, 20mm, Mortar cans) and plastic storage boxes (trapezoidal draft support).
- **`qr.scad`**: Pure OpenSCAD QR code renderer for bottom-facing watermark art.
- **`README.md`**: Project documentation and usage guide.

---

## ✨ Features

### 1. Advanced Cartridge Support
- **110+ Pre-configured Chamberings**: Rimfire (.22 LR, .17 HMR), Handgun (9x19mm, .45 ACP, .357 Mag, 10mm), Rifle (.223/5.56, .308 Win, 6.5 Creedmoor, .30-06, .50 BMG), and Shotshells (10ga, 12ga, 16ga, 20ga, 28ga, .410 bore).
- **SAAMI Rim Spacing**: Shotshell rim diameters govern pitch to ensure proper hull clearance for rimmed rounds.
- **Bottleneck & Straight-Wall Cavities**: Pocket geometry scales neck and body radial clearances independently with step-free transitions to prevent cartridge binding.

### 2. Captive Dovetail Latch & Printable Anti-Lift Retention
- **Captive Sliding Dovetail Latch (`locking_latch`)**:
  - Located on both outer lid sidewalls ($Y = 0$ and $Y = \text{box\_depth}$) occupying the outer half of the wall thickness.
  - Dovetail trapezoidal cross-section ($15^\circ$ angle) traps each latch panel flush with the outer surface, preventing outward bowing under finger grip or heavy loads.
  - Captive ceiling stop prevents sliders from sliding up past the lid top.
  - When closed, sliding down into the matching box body recess physically locks horizontal lid travel and ties the lid sidewalls directly to the box walls.
  - Features 3 horizontal thumb grip ribs on the exterior face and detent beads on the interior face to click into open and closed positions.
- **45° Printable Anti-Lift Interlocks**:
  - Forward (+X) and rear (-X) interlock pins feature flat bases supported directly by the rail/wall shelf, a 45° gable roof, and a 45° wedge lead-in nose.
  - Zero unprintable overhangs ($\le 45^\circ$) on both the male pins and the inverted female lid sockets.
- **Pre-tension Bow**: Lid sidewalls bow inward slightly (`lid_flex_pretension`) to provide spring pre-load against the rails.
- **Spherical Rail Detents**: Smooth ball detents hold the lid securely in closed, half-open, or open positions.

### 3. Automated Ammo Can Assessment & Tri-Can Preview
- **Multi-Orientation Search Engine**: Evaluates packing efficiency across all 3 spatial orientations:
  - **Upright** ($L \times W \times H$)
  - **On Side** ($L \times H \times W$)
  - **On End** ($W \times H \times L$)
- **Dynamic Hex vs. Square Density**: Hexagonal packing dynamically calculates row pitch ($1.5 \cdot r / \cos 30^\circ$) capturing ~15% higher round capacity.
- **Leaderboard Echo**: Outputs a deduplicated, capacity-sorted leaderboard across all orientations, box grids, levels, and pocket counts.
- **Orientation-Accurate Tri-Can Preview (`tri_can_preview`)**:
  - Renders 1/5 scale (0.2x) side-by-side mockups of all 3 can orientations without clipping.
  - **Can 0 (Upright)**: Top lid hinges upward/backward at $Z = H$.
  - **Can 1 (On Side)**: Lid attaches at $Y = 0$ and swings open into $-Y$ around a vertical hinge along $Z$.
  - **Can 2 (On End)**: Lid attaches at $Y = 0$ and hinges open into $-Y$ from the $-Z / -Y$ corner along $X$.
  - **Current Box Packing**: Packs the **current as-built box** into each can, auto-rotating (0° vs 90°) to fit the maximum number of boxes and drawing only boxes that physically fit.
  - 150 mm $+Y$ shift in preview mode ensures open lids never collide with the main assembly model.

### 4. Customizer Presets (`ammo_box.json`)
Included presets in `ammo_box.json` for rapid testing and production slicing:
1. `9mm Luger 100rd Hex (.50 Cal M2A1)`
2. `.308 Win 50rd Hex (.50 Cal M2A1)`
3. `5.56 NATO 100rd Stripper Clip (.30 Cal M19A1)`
4. `12 Gauge 25rd Square (Sportsman Dry Box)`
5. `.22 LR 100rd High-Density Hex (HF Plastic 30 Cal)`
6. `.45 ACP 50rd Hex (.50 Cal Tall M2A2)`
7. `6.5 Creedmoor 50rd Hex (Fat 50 PA-108)`
8. `Tri-Can Multi-Orientation Preview Test`

---

## 🚀 Usage Guide

### 1. Rendering Render Targets (`render_part`)
Open `ammo_box.scad` in OpenSCAD (or compile via CLI) and set `render_part`:

| Part Mode | Description |
| :--- | :--- |
| `assembly_preview` | Complete preview of box body, lid, captive dovetail latches, labels, and cartridge mockups. |
| `box_body` | Standalone box body oriented flat on the build plate. |
| `lid` | Standalone lid oriented flat on the build plate. |
| `locking_latch` | Pair of printable dovetail latch slider panels laid flat with grip ribs facing up. |
| `plated_main` | Plated layout of box body and lid side-by-side. |
| `plated_all` | Plated layout of box body, lid, and dovetail latch sliders. |
| `tri_can_preview` | 1/5 scale side-by-side preview of Upright, On Side, and On End can packing. |
| `lapping_cartridge` | Custom lapping dummy round for bore cleaning. |

### 2. Command Line Compilation Examples

```bash
# Render Box Body to STL
openscad -D 'render_part="box_body"' -o box_body.stl ammo_box.scad

# Render Lid to STL
openscad -D 'render_part="lid"' -o lid.stl ammo_box.scad

# Render Captive Dovetail Latch Panels to STL
openscad -D 'render_part="locking_latch"' -o locking_latch.stl ammo_box.scad

# Render using a Preset from ammo_box.json
openscad -p ammo_box.json -P '9mm Luger 100rd Hex (.50 Cal M2A1)' -o 9mm_box.csg ammo_box.scad
```

---

## 🖨️ Recommended Print Settings

- **Layer Height**: 0.20 mm (or 0.16 mm for smoother rail slides)
- **Wall Loops / Perimeters**: 3 to 4
- **Top / Bottom Shells**: 4 layers
- **Infill**: 15% - 20% (Gyroid or Grid)
- **Material**: PETG, PLA+, or ABS/ASA
- **Supports**: None required! All interlock pins, rail angles, and dovetail channels are 100% self-supporting ($\le 45^\circ$).

---

## 📜 License
Open-source parametric design under MIT License. Free for personal and commercial modification.
