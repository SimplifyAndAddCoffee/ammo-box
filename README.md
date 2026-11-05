# Parametric Ammunition Storage Box & Ammo Can Fitment System

A fully parametric, high-density ammunition storage box system designed in OpenSCAD for FDM 3D printing. Built from the ground up to require **zero external hardware**—no screws, metal pins, or springs. Features captive print-in-place sliding dovetail latches, positive flex-retention sliding lids, conical anti-lift interlocks, guaranteed rim/wall clearance for over 110 cartridges and shotshells, stripper clip integration, multi-color inlay labeling, and an automated **Ammo Can Fitment Engine** with multi-orientation previews and dynamic trapezoidal tier scaling.

---

## Table of Contents

1. [Quick Start Guide](#quick-start-guide)
2. [Core Design & Mechanical Details](#core-design--mechanical-details)
   - [Sliding Rail Lid & Flex Pre-Tension](#sliding-rail-lid--flex-pre-tension)
   - [Captive Print-In-Place Dovetail Latches](#captive-print-in-place-dovetail-latches)
   - [Conical Anti-Lift Interlocks & Snap Detents](#conical-anti-lift-interlocks--snap-detents)
   - [Guaranteed Wall Spacing & Rim Handling](#guaranteed-wall-spacing--rim-handling)
   - [Bottleneck Cartridge Profiling & Bullet Relief](#bottleneck-cartridge-profiling--bullet-relief)
   - [Stripper Clip Modes & Presets](#stripper-clip-modes--presets)
   - [Dual-Color Lettering & Enclosed Backing Plaques](#dual-color-lettering--enclosed-backing-plaques)
   - [Modular Stacking Rings](#modular-stacking-rings)
   - [Bore Lapping Tool](#bore-lapping-tool)
   - [Desiccant Canister & Filling Funnel System](#desiccant-canister--filling-funnel-system)
   - [Skeletonized Modular Loading Tray System](#skeletonized-modular-loading-tray-system)
   - [Ammo Can Fitment Engine, Dynamic Orientation & Tri-Can Preview](#ammo-can-fitment-engine-dynamic-orientation--tri-can-preview)
3. [Complete Parameter Reference](#complete-parameter-reference)
   - [Basic Parameters](#basic-parameters)
   - [Advanced Parameters](#advanced-parameters)
4. [Batch Export CLI Tools](#batch-export-cli-tools)
   - [Available Part Keys](#available-part-keys---only---only)
   - [Python Batch Exporter (`export_ammoboxes.py`)](#python-batch-exporter-export_ammoboxespy)
   - [PowerShell Batch Exporter (`export-ammoboxes.ps1`)](#powershell-batch-exporter-export-ammoboxesps1)
   - [Automated Retries & Failure Recovery (`.last_failed.json`)](#automated-retries--failure-recovery-last_failedjson)
   - [Configuration Files & Batch Workflows (`--config` / `-Config`)](#configuration-files--batch-workflows---config---config)
   - [Manifest Tracking (`manifest.csv`)](#manifest-tracking-manifestcsv)
   - [Creating Custom Presets in `ammo_box.json`](#creating-custom-presets-in-ammo_boxjson)
5. [3D Printing, Slicing & Calibration Guide](#3d-printing-slicing--calibration-guide)
6. [Comprehensive Troubleshooting Guide](#comprehensive-troubleshooting-guide)
7. [Supported Cartridges & Ammo Can Presets](#supported-cartridges--ammo-can-presets)

---

## Quick Start Guide

### 1. Requirements
- **OpenSCAD**: Version 2021.01 or newer (OpenSCAD Nightly with **Manifold** backend is strongly recommended for 10x-50x faster CSG evaluation).
- **Core Library Files**: Ensure `ammo_box.scad`, `cartridge_db.scad`, `ammocan_db.scad`, `honeycomb.scad`, and `qr.scad` reside in the same project directory.
- **Thingiverse Edition**: For online Thingiverse Customizer use or single-file deployment, use [`ammo_box_thingiverse.scad`](ammo_box_thingiverse.scad), which rolls all dependencies directly into a self-contained script.

### 2. Generating a Box via GUI
1. Open `ammo_box.scad` in OpenSCAD.
2. In the menu bar, enable **Window -> Customizer** and uncheck **Design -> Hide Customizer**.
3. Under `[Basic: Part & Cartridge]`:
   - Set `selected_cartridge_name` to your desired caliber (e.g. `9x19mm`, `.45 ACP`, `.223 Remington`, `.308 Winchester`, `12 Gauge 2.75in`).
   - Choose `packing_pattern`: `hex` (staggered for highest packing density) or `square` (aligned grid).
   - Set `box_rows` and `box_columns` to reach your target round capacity (e.g. 7rx10c = 70 rounds).
4. Review the real-time 3D assembly in `render_part = "assembly_preview"`.
5. Check the **OpenSCAD Console** window: the fitment engine automatically prints the exact exterior box dimensions, print bed footprint required, and a ranked leaderboard of how many boxes and rounds fit into military ammo cans.
6. When ready to print:
   - Set `render_part = "box"` -> press **F6** (Render) -> press **F7** (Export as STL).
   - Set `render_part = "lid"` -> press **F6** (Render) -> press **F7** (Export as STL).
   - Alternatively, choose `render_part = "plated_all"` to render the entire kit ready for the build plate in a single file.

---

## Core Design & Mechanical Details

### Sliding Rail Lid & Flex Pre-Tension
The lid slides onto the box body using 45° overhang guide rails that print without support material:
- **Half-Wrap vs. Full Dovetail**: Default `lid_rail_style = "half"` wraps an exterior base tongue along each side wall, preserving maximum internal cavity width and wall strength.
- **Flex Pre-Tension Camber (`lid_flex_pretension`)**: The lid side walls are molded with a deliberate inward camber (default 0.10 mm). When slid onto the box, the lid walls flex slightly outward, applying smooth, continuous friction across the rails to prevent loose rattling without increasing sliding friction beyond human thumb pressure.

### Captive Print-In-Place Dovetail Latches
Active sliding latches on both sides lock the lid to the box body:
- **Locking Mechanism & Rail Bypass Interlock**: Dovetail sliders are permanently captive within vertical track channels in the lid sidewalls. To achieve a rigid, durable slider thickness (default 2.0 mm, ≥ 1.2 mm minimum), latch thickness can expand through the lid skin directly into the rail zone:
  - **Open (UP) Position**: The rail tongue profile (plus clearance) is subtracted from the inside wall of the latch slider. When pulled up, the latch rides smoothly along the rail together with the lid.
  - **Locked (DOWN) Position**: A matching dovetail socket is cut directly through the box body sidewall and rail tongue. When the lid is slid shut and the latch is pushed down, the slider drops into the box socket, rigidly locking the lid against slide-off.
- **Lead-In Guide Chamfer**: A subtle lead-in chamfer is added to the bottom corners of the sliding latches to guide them cleanly into the box channel when closing, sized conservatively so it never acts as a ramp that could push the latches back out under shear pressure.
- **Assembly Insertion Notch (Plated Latches)**: To allow installing separately printed latches (`latches_plated`), a precision notch is cut through the outer retaining dovetail wall near the top of travel. The narrow slider stem enters through the wider section, and pressing the wide shoulder through the notch requires a slight, positive snap-flex that permanently captures the slider within the track.
- **Centered Dovetail Flank Detent Engagement**: Detent retention beads on the latch flanks and corresponding track dimples are precisely centered on their respective angled dovetail faces based on the latch thickness and angle, bounded strictly within the slider thickness. They positively engage the side channel flanks without protruding through the flat inner or outer faces of the lid, preventing sliding friction or inner wall binding.
- **Print-In-Place Separability**: Plated directly in the locked position with built-in air gaps:
  - **Independent X & Y Clearances (`locking_latch_clearance_x = 0.14 mm`, `locking_latch_clearance_y = 0.20 mm`)**: Ensures a tight, wobble-free dovetail fit along the X axis while providing generous clearance across the sidewall thickness (Y axis) to prevent layer fusing during print-in-place bridging.
  - **Vertical Shoulder Air Gap (`locking_latch_vert_clearance = 0.25 mm`)**: Separates horizontal downward-facing latch surfaces from upward-facing lid stop ledges by a full layer height plus clearance, preventing print fusing.
- **Hexagonal Honeycomb Grip Texture**: Sliders and lid outer sidewalls feature a debossed hexagonal honeycomb grip pattern (`grip_pattern_enable`, `grip_pattern_size = 1.6 mm`, `grip_pattern_depth = 0.40 mm`, `grip_pattern_line_width = 0.45 mm`) providing positive tactile traction for thumb operation.
- **Manufacturing Modes**: Supports `print_in_place` (integrated into the lid), `separate` (latches printed flat at Z = 0 for high-tolerance tuning), or `multimaterial` (latches aligned to lid coordinates for dual-extruder colors).

### Conical Anti-Lift Interlocks, Snap Detents & Inner Closure Chamfer
- **Rear Box Wall Anti-Lift Pins (`rear_interlock_enable`)**: Conical horizontal pins protrude from the rear box wall centered in the lid sidewall footprint (`box_outer_side_wall_thickness / 2`). When the lid is closed, matching conical sockets in the lid slip over these pins, locking the lid against upward peeling or lift-off forces if the box is dropped.
- **Back Wall Scalloped Inner Chamfer**: A multi-step lead-in ramp chamfer is applied along the entire inner scalloped pocket contour of the rear box wall. When side rail spread forces the lid to bow slightly inward during closure, the lid's leading edge smoothly rides up the ramp instead of catching on the back wall rim.
- **Forward Rail End Interlocks (`rail_end_interlock_enable`)**: Conical pins at the front of each side rail tongue are centered directly on the incenter of the triangular rail tongue profile (equidistant from all three sides). The pin geometry is formed by intersecting the cone with the rail profile so the entire interlock slides cleanly through the rail channel during closure before seating into forward lid guide sockets.
- **Chamfered Snap Detents (`closure_detent_enable`, `lid_detent_enable`)**: Spherical detents engage matching detent dimples along the rails and rear wall, providing an audible, tactile snap when the lid reaches full closure. Intermediate rail detents automatically position themselves outside the latch slider footprint to guarantee zero interference.

### Independent Side vs. End Wall Thicknesses
- **`box_outer_side_wall_thickness`**: Governs exterior side walls carrying the sliding rails and dovetail latches (default 3.2 mm). Provides generous material thickness to fully enclose 2.0 mm sliding latches while preserving a solid structural web behind the dovetail tracks.
- **`box_outer_end_wall_thickness`**: Governs the scalloped front and rear nesting walls. Can be kept thin (default 1.6 mm, 1.6–2.0 mm recommended) for ultra-compact end-to-end nesting in ammo cans without wasting longitudinal space.

### Guaranteed Wall Spacing & Rim Handling
- **Optimal Packing for Shotshells & Rimmed Rounds**: Cartridges sit nose-down in the box with their case heads and rims resting at the top inside the hollow lid cavity. The cell inscriber equation governs spacing:
  ```text
  _cell_insc_r = max(_governing_r, _hole_r + box_inner_wall_thickness / 2)
  ```
  $$\text{pitch}_{\text{cell}} = 2 \cdot \max\left(r_{\text{governing}}, r_{\text{hole}} + \frac{t_{\text{inner wall}}}{2}\right)$$
  - **Inter-Bore Webbing**: The physical plastic webbing between pocket bores inside the box is determined by the main cartridge body radius (`_hole_r`). Because cartridge rims are already wider than the body (e.g. 12 Gauge rims at $22.73\,\text{mm}$ are $1.14\,\text{mm}$ wider than the $21.59\,\text{mm}$ base), spacing by the rim boundary naturally yields a solid $>1.1\,\text{mm}$ structural plastic web between bores without charging for inner wall thickness on top of the rim.
  - **Outer Rim Clearance (`cavity_side_clearance`)**: The outer box and lid sidewalls clear the outermost rim edges by `cavity_side_clearance` (applied outside `_governing_r`), guaranteeing the tightest possible packing while ensuring rims never rub against interior walls.
- **Rim Counterbores**: Rimmed rounds sit recessed into counterbored pockets so cartridge rims rest flush with the pocket deck, keeping overall box height compact and headspace uniform.

### Bottleneck Cartridge Profiling & Bullet Relief
- **Profiled Cavity Geometry (`pocket_case_profile = "profiled"`)**: Rather than a simple cylindrical bore, bottleneck rifle cartridges (e.g. 5.56 NATO, .308 Win, 6.5 Creedmoor, .300 Win Mag) feature stepped, conical cavity bores that trace the case body, shoulder angle, and neck with independent clearances.
- **Bullet Tip Relief Pockets**: A centered conical relief well (`bullet_tip_relief_dia`, `bullet_tip_relief_depth`) at the bottom of each pocket prevents delicate polymer bullet tips, hollow points, or soft lead noses from deforming against the floor of the box.

### Stripper Clip Modes & Presets
For rapid range loading, the box can be configured to hold cartridges organized on military stripper clips:
- **Single Column Access Mode (`stripper_clip_mode = "single_column_access"`)**: Cartridges are spaced so a stripper clip can be slid onto one column at a time without interference from adjacent columns or outer walls. Clearance before the first column and after the last column matches inter-column spacing (`stripper_clip_col_gap`).
- **Stored Clips Mode (`stripper_clip_mode = "stored_clips"`)**: Sized for long-term storage of loaded clips. Spacing between columns is doubled (`2 * stripper_clip_col_gap`) to accommodate two clip bodies back-to-back, and ceiling headroom is automatically expanded by `clip_thickness + 1.2 mm` so the lid slides closed smoothly over loaded clips.
- **Standard Presets (`stripper_clip_preset`)**:
  - `5.56mm NATO (10-rd)`: USGI 10-round stamped steel clips (12.0 x 2.8 mm).
  - `7.62x39mm (10-rd)`: SKS / AK steel clips (14.2 x 3.2 mm).
  - `7.62x51mm / .308 (5-rd)`: M14 / FAL / Mauser 5-round clips (14.5 x 3.0 mm).
  - `.30-06 (5-rd)`: M1903 Springfield 5-round clips (14.5 x 3.0 mm).
  - `7.62x54mmR (5-rd)`: Mosin-Nagant 5-round clips (17.5 x 3.5 mm).
  - `Custom`: User-defined clip width and thickness.

### Dual-Color Lettering, Enclosed Backing Plaques & Digital Front Vector Watermark
- **Automatic Text Scaling (`label_auto_fit`)**: Cartridge name and round count lines automatically scale their font size to fit within the box face geometry without clipping or overflow, with an enforced minimum readable size (2.8 mm).
- **Multi-Color Inlay Solids (`box_labels`, `lid_labels`)**: Standalone glyph meshes that can be imported into slicers (Bambu Studio, PrusaSlicer, OrcaSlicer) as multi-material parts for crisp multi-color printing.
- **Enclosed High-Contrast Backing Plaques (`box_backing`, `lid_backing`)**: Fully internal contrast plaques molded completely encased beneath the outer shell wall. These are not snap-in or surface-recessed; they are designed for multi-material printing (Bambu AMS, Prusa MMU, IDEX) when printing the outer shell in natural or translucent filament. Encasing an opaque backing plaque inside transparent shell material gives sharp, readable contrast behind debossed caliber and round count lettering.
- **Built-in Digital Front Vector Watermark**: Pure OpenSCAD vector rendering of the Digital Front PCB logo (`watermark_art = "logo"`), featuring high-detail traces and via pads. Automatically activates as fallback when QR code module scaling drops below reliable 3D-printing resolution (< 16 mm).

### Modular Stacking Rings
- **Stacking Lip Insert (`render_part = "lip"`)**: A separate printable perimeter ring that glues into a top or bottom recess. Allows stacked boxes to securely interlock on range benches or inside ammo cans without shifting or sliding.

### Bore Lapping Tool
- **`render_part = "lapping_cartridge"`**: Generates a 3D-printable dummy cartridge mandrel matching your selected chambering with a standard 1/4" hex shank for drill chucks and an axial kerf slot. Wrap a strip of 400–800 grit wet/dry sandpaper around the mandrel to quickly burnish and smooth cartridge pocket bores for frictionless drop-in and drop-out action.

### Desiccant Canister & Filling Funnel System
- **Automated Space & Placement Optimization**: When container packing is enabled, the fitment engine calculates exact leftover volume inside the ammo can across three potential candidate zones:
  1. **Side X (End Space)**: Lengthwise space between the box array ends and the can wall.
  2. **Side Y (Side Space)**: Widthwise space between the box array sides and the can wall.
  3. **Top (Above Boxes)**: Vertical headroom between upper ammo box lids and the can ceiling.
  The engine compares internal usable volume (accounting for 1.6 mm walls and 1.0 mm boundary safety clearance on all sides) and automatically directs `render_part = "dessicant_can"` (or `dessicant_holder`) to size itself to the winning location.
- **Top Lid Stacking Lip Boundary Compliance**: When top placement wins, canisters sit directly on upper ammo box lids. The system automatically sizes and subdivides canisters so each one nests strictly within the perimeter of the box lid's outer stacking lip, preventing overhangs or interference with the can lid.
- **Print Bed Segmentation (`dessicant_max_size`)**: If available space exceeds typical medium FDM print volumes, large canisters are automatically partitioned into multiple equal-sized smaller units (default max dimension: 180 mm).
- **Honeycomb Airflow & Bead Retention**: All sidewalls feature a high-strength hexagonal honeycomb vent mesh (`dessicant_vent_slot_width = 1.2 mm`). The 1.2 mm aperture reliably retains standard 2–4 mm silica gel desiccant beads while maximizing airflow exposure and maintaining high vertical crush strength.
- **Captive Dovetail Sliding Lid**: Slides smoothly into an open-ended dovetail track across the top narrow face, featuring positive snap-fit detents that lock the lid shut and an ergonomic thumb-traction grip for effortless opening.
- **Dedicated Filling Funnel (`render_part = "dessicant_funnel"`)**: Parametrically generated alongside the canister with a small rectangular spout that keys directly into the open canister track, flaring out to a generous >2-inch (>50 mm) wide hopper for quick, spill-free filling.

### Skeletonized Modular Loading Tray System
- **Upright Ammo Can Loading (`loading_tray_enable = true`)**: For upright ammo can packing configurations, boxes can be placed into a lightweight, high-strength drop-in loading tray with integrated vertical lift handles, allowing the entire stack of ammo boxes to be smoothly lifted out of the can simultaneously.
- **Embossed Base Plate with X-Brace Trusses**: Features a thin 1.6 mm base floor embossed with the ammo box stacking lip registration footprint, securely interlocking the bottom layer of boxes against shifting. Base pockets incorporate 4.5 mm diagonal X-brace trusses beneath each box footprint for lightweight rigidity.
- **Skeletonized Side Handles**: Full-width ergonomic handles feature rounded top grip bars and skeletonized weight-relief bays reinforced with 4.5 mm diagonal truss struts, resisting bending and shear forces when hoisting heavy lead ammo loads.
- **Ultra-Thin 1.6mm Mortise-and-Tenon Assembly**: The bottom perimeter wall below the handle mortise slots is restricted to 1.6 mm (no more than 4 perimeters) and mates with tenon tabs on the base plate for glue assembly, minimizing the vertical clearance required under the boxes to fit inside tight military cans.

### Ammo Can Fitment Engine, Dynamic Orientation & Tri-Can Preview
- **Automatic 3-Way Orientation Optimization**: The fitment engine calculates box fitments across all 3 spatial orientations:
  1. **Upright**: Can resting on its base (L × W × H).
  2. **On Side**: Can on its side (L × H × W).
  3. **On End**: Can standing on its end (W × H × L).
  Instead of defaulting strictly to upright stacking, the engine evaluates total round capacity across all 3 orientations and automatically selects the most space-efficient orientation as the active "As-Built" configuration. If multiple orientations tie in capacity, all winning methods are reported in the console.
- **Console Fitment Leaderboard & Desiccant Report**: Outputs a ranked leaderboard of up to 20 top packing configurations, exact clearance gaps, loading tray compatibility, and a full desiccant container volume analysis showing candidate volumes and the winning placement.
- **Tri-Can Preview (`render_part = "tri_can_preview"`)**: Renders 3D mockups of ammo cans in all 3 orientations simultaneously with packed box arrays, rendering the desiccant canister specifically inside the winning can.
- **Ideal Ammo Can Fill (`container_ideal_fill_enable`)**: In tapered/trapezoidal cans, the engine automatically scales upper tier box capacities outward to exploit widening top envelopes while preserving stacking lip alignment.

---

## Complete Parameter Reference

All parameters in `ammo_box.scad` are exposed in the OpenSCAD Customizer GUI and organized into intuitive tabs.

### Basic Parameters

#### `[Basic: Part & Cartridge]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `render_part` | `"assembly_preview"` | Choice | Part to render: `assembly_preview`, `tri_can_preview`, `lid_pip`, `lid_with_backing`, `lid_no_backing`, `lid_labels`, `lid_backing`, `latches_multimaterial`, `latches_plated`, `box_with_backing`, `box_no_backing`, `box_labels`, `box_backing`, `stacking_lip`, `lapping_cartridge`, `dessicant_can`, `dessicant_funnel`, `loading_tray`, `nest_check`, `detent_check`, `cartridge_list`. (Aliases: `dessicant_holder`, `funnel`, `tray`). |
| `selected_cartridge_name` | `"9x19mm"` | Choice | Cartridge chambering name matching `cartridge_db.scad` (110+ calibers available). |
| `packing_pattern` | `"hex"` | Choice | Pocket array grid pattern: `hex` (staggered rows, highest density) or `square` (aligned grid). |
| `box_rows` | `7` | Integer [1..40] | Number of cartridge pocket rows along the Y axis. |
| `box_columns` | `10` | Integer [1..40] | Number of cartridge pocket columns along the X axis. |
| `percent_cartridge_exposed` | `33` | Integer [5..95]% | Percentage of cartridge overall length exposed above the pocket deck when lid is open. |

#### `[Basic: Ammo Can Fitment]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `container_check` | `true` | Boolean | Enables ammo can envelope calculations and console fitment reports. |
| `container_preset` | `"HF Plastic 30 Cal"` | Choice | Ammo can model: `.30 Cal (M19A1)`, `.50 Cal (M2A1)`, `.50 Cal Tall (M2A2)`, `Fat 50 (PA-108)`, `40mm (M116A2)`, `20mm (M548)`, `81mm Mortar (PA-156)`, `120mm Mortar (PA-154)`, `Plastic 50 Cal`, `Sportsman Dry Box`, `HF Plastic 30 Cal`, `HF Plastic 50 Cal`, `Custom`. |
| `container_orientation` | `0` | Choice | Can orientation: `0` = Upright, `1` = On Side, `2` = On End. (Note: The fitment engine auto-selects the most efficient orientation by default for as-built reports and preview). |
| `container_preview` | `true` | Boolean | Renders transparent/wireframe ammo can mockup behind the box in preview. |
| `container_show_tri_preview`| `true` | Boolean | Displays all 3 can orientations side-by-side in preview mode. |

#### `[Basic: Desiccant Canister & Funnel]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `dessicant_wall_thickness` | `1.6` | Float [1.0..3.0] mm | Canister body, floor, and sliding lid solid wall thickness. |
| `dessicant_vent_slot_width` | `1.2` | Float [0.8..2.0] mm | Honeycomb vent aperture width (< 2.0 mm retains standard silica gel beads). |
| `dessicant_max_size` | `180` | Integer [60..300] mm | Maximum canister dimension before dividing space into multiple equal-sized units. |
| `dessicant_lid_clearance` | `0.20` | Float [0.10..0.40] mm | Sliding dovetail lid track clearance per side. |
| `dessicant_custom_dims` | `[0, 0, 0]` | Vector [W, D, H] mm | Manual override dimensions (0 = auto-derive from can leftover space). |

#### `[Basic: Loading Tray (Upright Ammo Cans)]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `loading_tray_enable` | `false` | Boolean | Enables drop-in loading tray with skeletonized handles for upright ammo cans. |
| `tray_bottom_thickness` | `1.6` | Float [1.0..4.0] mm | Thickness of bottom tray base plate. |
| `tray_handle_thickness` | `1.6` | Float [1.0..4.0] mm | Thickness of vertical skeletonized handle straps. |
| `tray_clearance` | `1.0` | Float [0.5..3.0] mm | Clearance gap between handles and can wall / boxes. |

#### `[Basic: Stripper Clips]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `stripper_clip_mode` | `"none"` | Choice | Stripper clip mode: `none`, `single_column_access` (open access), `stored_clips` (storage with overhead clearance). |
| `stripper_clip_preset` | `"auto"` | Choice | Clip profile preset: `auto`, `5.56mm NATO (10-rd)`, `7.62x39mm (10-rd)`, `7.62x51mm / .308 (5-rd)`, `.30-06 (5-rd)`, `7.62x54mmR (5-rd)`, `Custom`. |
| `stripper_clip_col_gap` | `3.0` | Float [0..30] mm | Clearance gap between columns and between first column and wall. |
| `stripper_clip_row_clearance`| `0.0` | Float [0..5] mm | Extra clearance at row ends (Y axis) for stripper clip retention tabs. |
| `preview_show_stripper_clip`| `true` | Boolean | Renders 3D stripper clip model holding rounds in preview mode. |

#### `[Basic: Locking Latch]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `locking_latch_enable` | `true` | Boolean | Enables active sliding dovetail latch panels on lid sidewalls. |

#### `[Basic: Text & Labels]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `label_show_count` | `true` | Boolean | Debosses a second line indicating total round capacity (e.g. "50 RDS"). |
| `label_size_lid` | `6.0` | Float [2..20] mm | Target cap height for lid lettering. |
| `label_rotation_lid` | `90` | Choice [0, 90, 180, 270]° | Text orientation angle on lid face. |
| `text_backing_lid` | `true` | Boolean | Encloses internal contrast plaque in lid (requires multi-material; for transparent shells). |
| `text_backing_box` | `false` | Boolean | Encloses internal contrast plaque in box front wall (requires multi-material; for transparent shells). |
| `label_font` | `"Overpass:style=Bold"` | String | Installed system font for text debossing. |
| `label_size_side` | `5.0` | Float [2..20] mm | Target cap height for side wall lettering. |
| `label_auto_fit` | `true` | Boolean | Automatically scales font size down if text exceeds available face area. |

#### `[Basic: 3D Printing Setup]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `layer_height` | `0.20` | Float [0..0.4] mm | Slicer primary layer height; seam and ceiling heights snap to integer multiples. |
| `first_layer_height` | `0.20` | Float [0..0.5] mm | First layer height for exact dimensional snap. |

---

### Advanced Parameters

#### `[Advanced: Locking Latch Tolerances & Geometry]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `locking_latch_width` | `15.0` | Float [6..20] mm | Width of the sliding latch panel along the X axis. |
| `locking_latch_travel` | `3.0` | Float [2..6] mm | Vertical sliding travel distance between locked and unlocked positions. |
| `locking_latch_angle` | `45` | Integer [10..55]° | Dovetail flank angle measured from vertical. |
| `locking_latch_thickness` | `2.0` | Float [0..4.0] mm | Slider body thickness (0 = auto-maximize into rail interface up to web limit). |
| `locking_latch_web_thickness`| `0.8` | Float [0.4..2.0] mm | Minimum remaining web thickness behind latch track in lid sidewall/rail (0.76mm strength limit). |
| `locking_latch_clearance_x` | `0.14` | Float [0.02..0.4] mm | Sliding fit clearance on latch dovetail flanks along X axis. |
| `locking_latch_clearance_y` | `0.20` | Float [0.05..0.5] mm | Sliding fit clearance across sidewall track thickness along Y axis. |
| `locking_latch_vert_clearance`| `0.25` | Float [0.1..0.6] mm | Vertical air gap between latch stop shoulder and lid stop ledge in locked position. Prevents print-in-place horizontal fusing. |
| `locking_latch_detent_diameter`| `1.2` | Float [0.4..1.6] mm | Diameter of latch detent beads and mating dimples (centered on dovetail faces). |
| `latch_plate_face_down` | `"inner"` | Choice [`outer`, `inner`] | Build plate orientation when exporting standalone latches (`latches_plated`). |

#### `[Advanced: Stripper Clip Custom Dimensions]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `stripper_clip_custom_width` | `12.0` | Float [8..25] mm | Custom clip channel width when preset is `Custom`. |
| `stripper_clip_custom_thickness`| `2.8` | Float [1..6] mm | Custom clip sheet thickness when preset is `Custom`. |

#### `[Advanced: Walls & Cavity Clearance]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `box_outer_side_wall_thickness` | `3.2` | Float [1.0..6.0] mm | Outer side wall thickness along sliding rails and latch dovetails. |
| `box_outer_end_wall_thickness` | `1.6` | Float [1.0..6.0] mm | Outer end wall thickness along scalloped nesting front and rear walls. |
| `box_bottom_thickness` | `2.0` | Float [0.8..6] mm | Floor thickness underneath cartridge pocket bores. |
| `lid_panel_thickness` | `1.6` | Float [0.8..6] mm | Thickness of the lid top panel. |
| `box_inner_wall_thickness` | `0.1` | Float [0..5] mm | Minimum material thickness between adjacent pocket bores. |
| `cavity_side_clearance` | `0.3` | Float [0..2] mm | Gap between outer pocket bores and interior box wall. |
| `box_corner_radius` | `2.0` | Float [0..10] mm | Exterior corner fillet radius (square packing only). |
| `nest_clearance` | `0.3` | Float [0..2] mm | Clearance gap between end-to-end nested boxes (hex packing). |

#### `[Advanced: Cartridge Fits & Profiles]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `cartridge_hole_clearance` | `0.14` | Float [0..0.5] mm | Radial clearance added to cartridge body pocket diameter. |
| `rim_counterbore_clearance` | `0.14` | Float [0..0.5] mm | Radial clearance added to rim counterbore diameter. |
| `global_print_clearance` | `0.0` | Float [0..0.5] mm | Global dimensional compensation applied across all cartridge dimensions. |
| `cartridge_headroom` | `0.5` | Float [0..5] mm | Vertical clearance above cartridge rim/case head below lid ceiling. |
| `box_cavity_overhead_clearance`| `0.5` | Float [0..5] mm | Overhead clearance ensuring sliding lid clears rim tops during motion. |
| `box_lid_clearance` | `0.06` | Float [0..0.5] mm | Vertical running clearance at the box/lid mating seam. |
| `pocket_case_profile` | `"profiled"`| Choice [`profiled`, `straight`] | Whether pocket bores follow true cartridge neck/shoulder profiles or straight cylinders. |
| `neck_extra_clearance` | `0.10` | Float [0..1] mm | Extra radial clearance around cartridge case neck and shoulder. |
| `bullet_tip_relief_dia` | `2.4` | Float [0..6] mm | Diameter of the centered bullet tip relief well at the bore bottom. |
| `bullet_tip_relief_depth` | `2.0` | Float [0..8] mm | Depth of the bullet tip relief well. |
| `bullet_profile` | `"auto"` | Choice | Bullet nose shape: `auto`, `rn_pistol`, `rn_rifle`, `fn`, `wc`, `swc`, `hp_pistol`, `hp_rifle`, `spire_point`. |

#### `[Advanced: Lid Rails & Retention]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `lid_rail_style` | `"half"` | Choice [`half`, `full`] | Rail geometry: `half` (lid wraps base tongue) or `full` (symmetric dovetail). |
| `lid_rail_width` | `0.2` | Float [0.1..4] mm | Tongue root thickness (`half`) or dovetail root width (`full`). |
| `lid_rail_flare` | `1.4` | Float [0.1..3] mm | Outboard flare width at the top of the rail tongue. |
| `lid_rail_height` | `3.0` | Float [0.4..4] mm | Height of the rail tongue above the box seam. |
| `lid_rail_clearance` | `0.0` | Float [0..0.4] mm | Running sliding fit clearance between rail tongue and lid groove. |
| `lid_detent_clearance` | `0.22` | Float [0..0.5] mm | Snap detent clearance on lid side rail sockets. |
| `lid_rail_skin` | `0.8` | Float [0.2..5] mm | Minimum outer wall skin thickness maintained around the joint. |
| `lid_detent_diameter` | `1.6` | Float [0.4..3] mm | Diameter of snap detent studs along side rails. |
| `lid_detent_engagement` | `0.8` | Float [0..1] mm | Interference depth that lid skin splays over to snap shut. |
| `lid_detent_count` | `2` | Integer [1, 2] | Number of detent studs along each side rail. |
| `lid_open_fraction` | `0.40` | Float [0.1..0.9] | Lid open distance as fraction of box length in preview mode. |
| `lid_flex_pretension` | `0.10` | Float [0..1.0] mm | Inward pre-tension bow of lid sidewalls creating spring retention. |
| `lid_end_cap` | `true` | Boolean | Closes the front end of the lid groove to tie the end wall into side walls. |
| `lid_end_cap_gap` | `0.3` | Float [0.1..2] mm | Running clearance between tongue tip and end cap face. |
| `rail_shore_enable` | `true` | Boolean | Adds a concave radius cove buttressing the base tongue to prevent shear. |
| `rail_shore_radius` | `3.0` | Float [0..8] mm | Inboard radius of the rail buttress cove. |
| `rail_shore_land` | `0.0` | Float [0..2] mm | Vertical land below tongue face before the cove curve starts. |

#### `[Advanced: Anti-Lift Interlocks & Closure]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `rail_end_interlock_enable` | `true` | Boolean | Forward (+X) horizontal conical anti-lift pins at rail ends. |
| `rail_end_interlock_diameter`| `2.0` | Float [1..4] mm | Base diameter of forward conical pins. |
| `rail_end_interlock_length` | `2.0` | Float [0.5..5] mm | Length of forward conical pins into lid sockets. |
| `rail_end_interlock_clearance`| `0.22`| Float [0..0.5] mm | Forward conical anti-lift pin clearance in lid socket. |
| `rear_interlock_enable` | `true` | Boolean | Rear (-X) horizontal conical anti-lift pins on fixed rear box wall. |
| `rear_interlock_diameter` | `2.0` | Float [1..4] mm | Base diameter of rear conical pins. |
| `rear_interlock_length` | `1.5` | Float [0.5..5] mm | Length of rear conical pins into lid sockets. |
| `rear_interlock_clearance` | `0.25` | Float [0..0.5] mm | Rear conical anti-lift pin clearance in lid socket. |
| `closure_chamfer` | `0.8` | Float [0..2] mm | Lead-in chamfer on sliding edges. |
| `closure_chamfer_steps` | `3` | Integer [1..12] | Number of facet slices in the closure chamfer. |
| `closure_detent_enable` | `false` | Boolean | Snaps closed lid down onto fixed rear wall. |
| `closure_detent_diameter` | `1.2` | Float [1..8] mm | Stud diameter on rear closure wall. |
| `closure_detent_engagement`| `0.8` | Float [0..1] mm | Detent interference on rear closure wall. |
| `closure_detent_setback` | `1.4` | Float [0.4..4] mm | Detent stud center setback from rear face. |
| `closure_detent_clearance` | `0.18` | Float [0..0.5] mm | Rear wall snap detent clearance in lid socket. |
| `closure_detent_count` | `2` | Integer [1, 2] | Number of snap studs across the rear closure wall. |

#### `[Advanced: Grip Texture & Sidewall Aesthetics]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `grip_pattern_enable` | `true` | Boolean | Debosses an ergonomic hexagonal honeycomb grip pattern into latch faces and lid outer sidewalls. |
| `grip_pattern_size` | `1.6` | Float [1.5..10] mm | Hexagonal cell point-to-point diameter. |
| `grip_pattern_depth` | `0.40` | Float [0.1..1.5] mm | Deboss groove depth into plastic face. |
| `grip_pattern_line_width` | `0.45` | Float [0.2..1.5] mm | Honeycomb wall / trench stroke line width. |

#### `[Advanced: Stacking Rings]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `stacking_lip_side` | `"top"` | Choice [`top`, `bottom`] | Face to which the glue-in stacking lip insert is bonded. |
| `stacking_lip_width` | `1.2` | Float [0.4..5] mm | Wall thickness of the stacking lip ring. |
| `stacking_lip_height` | `1.0` | Float [0.4..3] mm | Recess depth on mating box faces. |
| `stacking_lip_clearance` | `0.3` | Float [0..0.6] mm | Stacking sliding fit play per side on the unbonded face. |
| `stacking_lip_glue_clearance`| `0.10` | Float [0..0.4] mm | Adhesive gap per side on the bonded face. |
| `stacking_lip_lead_in` | `0.4` | Float [0..1.5] mm | Lead-in taper depth at recess mouth for easy stacking alignment. |
| `stacking_lip_lead_steps` | `4` | Integer [1..12] | Slices in stacking lead-in taper. |
| `stacking_lip_outer_min` | `0.8` | Float [0.4..3] mm | Minimum solid exterior rib thickness outside the stacking recess. |

#### `[Advanced: Ammo Can Search Constraints]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `container_top_results_count`| `20` | Integer [1..30] | Number of ranked arrangements displayed in console leaderboard. |
| `container_max_columns` | `30` | Integer [2..40] | Maximum columns per box evaluated in search. |
| `container_max_rows` | `20` | Integer [2..40] | Maximum rows per box evaluated in search. |
| `container_max_rounds_per_box`| `250`| Integer [0..500] | Maximum round capacity per box recommended (0 = unlimited). |
| `container_ideal_fill_enable`| `false`| Boolean | Dynamically scales upper tier box sizes in trapezoidal upright cans. |
| `ideal_fill_tier` | `0` | Choice [0..4] | Tier index to inspect/render when `container_ideal_fill_enable` is true. |
| `container_gap` | `1.0` | Float [0..10] mm | Slack clearance against can walls and between adjacent boxes. |
| `container_preview_mode` | `"as_built"`| Choice [`as_built`, `ideal`] | Preview mode: `as_built` packs current box; `ideal` packs top search result. |
| `container_center_pack` | `true` | Boolean | Centers the packed box array inside the ammo can interior. |
| `container_pack_remainder` | `true` | Boolean | Evaluates cross-turned boxes to fill leftover strips along can length. |
| `container_preview_gap` | `50` | Integer [0..200] mm | Visual spacing gap between the real box and the can mockup in preview. |

#### `[Advanced: Custom Ammo Can Dimensions]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `container_x` | `0` | Float [0..2000] mm | Custom ammo can interior length along X. |
| `container_y` | `0` | Float [0..2000] mm | Custom ammo can interior width along Y. |
| `container_z` | `0` | Float [0..2000] mm | Custom ammo can interior height along Z (0 = single layer). |
| `container_trap_x` | `0` | Float [0..2000] mm | Top interior length along X for trapezoidal cans (0 = rectangular). |
| `container_trap_y` | `0` | Float [0..2000] mm | Top interior width along Y for trapezoidal cans (0 = rectangular). |
| `container_wall` | `2.0` | Float [0.5..5] mm | Wall thickness for the ammo can 3D preview mockup. |

#### `[Advanced: Lapping Cartridge Bench]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `sandpaper_thickness` | `0.30` | Float [0.2..2] mm | Assumed thickness of wrapped sandpaper strip. |
| `sandpaper_fit_clearance` | `0.05` | Float [0..1] mm | Radial clearance under wrapped sandpaper. |
| `lapping_slot_width` | `1.0` | Float [1..8] mm | Width of paper-holding kerf slot. |
| `lapping_slot_depth` | `5.0` | Float [2..10] mm | Depth of paper-holding kerf slot. |
| `hex_shank_af` | `6.35` | Float [4..12] mm | Across-flats dimension of drive shank (standard 1/4" hex = 6.35 mm). |
| `hex_shank_clearance` | `0.20` | Float [0..0.4] mm | Running fit clearance for steel hex driver shank. |
| `hex_socket_depth` | `16` | Float [4..60] mm | Depth of hex driver socket from mandrel base. |

#### `[Advanced: Text & Plaque Insets]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `label_depth` | `0.84` | Float [0.2..3] mm | Deboss depth for text glyphs into the plastic face. |
| `label_count_suffix` | `" RDS"` | String | Suffix appended after the total round count integer. |
| `label_count_scale` | `0.75` | Float [0.4..1] | Font height ratio of round count line relative to caliber name. |
| `text_backing_inset` | `0.20` | Float [0..3] mm | Depth of backing plaque top face below the outer box surface. |
| `text_backing_thickness` | `0.60` | Float [0.2..3] mm | Solid thickness of the opaque backing plaque insert. |
| `text_backing_margin` | `1.6` | Float [0..8] mm | Surrounding vertical halo margin of plaque around text lettering. |
| `text_backing_margin_x` | `2.4` | Float [0..10] mm | Extra horizontal margin padding on backing plaque. |
| `text_backing_width_scale` | `1.35` | Float [1.0..2.0] | Horizontal scaling factor providing generous width coverage for long caliber names. |
| `text_backing_punch` | `true` | Boolean | Punches letter cutouts completely through plaque so box base color forms letters. |

#### `[Advanced: Plating & Print Bed Layout]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `plate_gap` | `5.0` | Float [0..30] mm | Spacing distance between parts on plated build plate layouts. |
| `plate_layout` | `"auto"` | Choice [`auto`, `rows_y`, `rows_x`] | Plating arrangement: `auto` selects the tighter bounding box. |
| `preview_cartridge_count` | `3` | Integer [0..20] | Number of dummy cartridges drawn per axis in assembly preview. |
| `preview_cartridge_detail` | `true` | Boolean | Renders realistic dummy cartridges with primer pockets and extractor grooves. |

#### `[Advanced: Checks & Verification]`
| Parameter | Default | Type / Range | Description |
| :--- | :--- | :--- | :--- |
| `strict_checks` | `false` | Boolean | Turns all geometry advisories into fatal OpenSCAD assertions. Recommended for CI and batch pipelines. |

---

## Batch Export CLI Tools

For batch exporting hundreds of ammo box variations across multiple calibers and arrangements, two automated scripts are provided. Both tools support parallel rendering, auto-detection of the OpenSCAD Manifold engine, and export of all 17 distinct part types.

### Available Part Keys (`--only` / `-Only`)
Both CLI tools export 15 printable parts by default, supporting single-material, multi-material, desiccant containment, and tooling workflows:

#### Default Printable Part Suite (15 Parts)
- `box_no_backing`: Base shell without backing cavity (single-filament or plain prints).
- `box_with_backing`: Base shell with internal cavity for enclosed contrast plaque in transparent prints (requires `text_backing_box = true`).
- `box_labels`: Front/rear embossed text glyph solids and watermark for multi-material color assignment.
- `box_backing`: Enclosed opaque text backing plaques for transparent shell prints (requires `text_backing_box = true`).
- `lid_pip`: Sliding rail lid with integrated print-in-place captive sliding latches.
- `lid_no_backing`: Sliding rail lid without text backing cavity (for separate latch assembly).
- `lid_with_backing`: Sliding rail lid with internal cavity for enclosed contrast plaque in transparent prints (requires `text_backing_lid = true`).
- `lid_labels`: Lid top embossed text glyph solids for multi-material color assignment.
- `lid_backing`: Enclosed opaque text backing plaque for transparent shell prints (requires `text_backing_lid = true`).
- `latches_plated`: Dual locking latch sliders arranged flat on the build plate for standalone printing.
- `latches_multimaterial`: Dual locking latch sliders positioned in 3D lid location for multi-material slicer grouping.
- `stacking_lip`: Modular glue-in stacking rim insert.
- `lapping_cartridge`: Dummy cartridge pocket bore lapping tool with 1/4" hex shank and sandpaper kerf slots.
- `dessicant_can`: Custom-fit airflow-optimized desiccant container body and sliding dovetail lid sized to fill leftover can volume.
- `dessicant_funnel`: Filling funnel keyed to mate with the rectangular desiccant canister opening for spill-free bead loading.

#### Additional Diagnostic, Fitment & Preview Targets
- `loading_tray`: Drop-in skeletonized loading tray base and handle straps for upright ammo can packing configurations.
- `tri_can_preview`: 3D multi-orientation ammo can mockup preview.
- `nest_check`: 2D multi-box nesting footprint visualizer.
- `detent_check`: Localized cross-section of rear closure detent engagement.
- `cartridge_list`: Console report of all supported cartridges.

*Convenience & Legacy Aliases (Preserved for backwards compatibility)*:
- `dessicant_holder`, `funnel`, `tray`, `box`, `box_backed`, `box_body`, `lid`, `lid_backed`, `lid_only`, `lid_only_backed`, `lid_with_latches`, `lid_without_latches`, `latches_only`, `latches_in_lid_position`, `lip`, `plated_main`, `plated_all`.

---

### Python Batch Exporter (`export_ammoboxes.py`)

The Python CLI supports native Linux/macOS OpenSCAD as well as Wine-bridged Windows OpenSCAD nightlies for fast multi-threaded Manifold rendering.

```bash
# Basic export (9x19mm 6x7 hex and square, default printable parts)
python3 export_ammoboxes.py -c "9x19mm" -a 6x7

# Export multiple cartridges and arrangements across 8 worker threads
python3 export_ammoboxes.py \
  -c "9x19mm" ".45 ACP" ".308 Winchester" "5.56x45mm" \
  -a 5x10 6x10 8x12 \
  -p hex \
  -j 8

# Export specific parts only
python3 export_ammoboxes.py -c "9x19mm" -a 5x10 --only box lid lip

# Export from an ammo_box.json preset
python3 export_ammoboxes.py --preset "9mm Luger 50rd Hex (.50 Cal M2A1)"

# Dry-run mode: prints exact OpenSCAD command lines without rendering
python3 export_ammoboxes.py --preset "5.56 NATO 100rd Stripper Clip Single Column (.30 Cal M19A1)" --dry-run

# Override specific OpenSCAD parameters on the command line
python3 export_ammoboxes.py -c "9x19mm" -a 5x10 -D layer_height=0.16 locking_latch_enable=false

# Re-try only the exports that failed from the last batch
python3 export_ammoboxes.py --retry

# Export with automatic in-batch retries and pure-Python 2-manifold validation
python3 export_ammoboxes.py --preset "9mm ideal hf30" --max-retries 2 --check-manifold
```

#### Python CLI Flags Reference
- `-config`, `--config`: Path to iterative export configuration text file (e.g. `export_config.txt`). Supports multi-valued combination blocks, scalar overrides, and strict precedence.
- `-c`, `--cartridge`, `--cartridges`, `--shell-type`: One or more cartridge names matching `cartridge_db.scad`.
- `-a`, `--arrangement`, `--arrangements`, `--layout`: One or more `ROWSxCOLS` strings (e.g. `5x10`, `8x12`).
- `-p`, `--pattern`: Packing pattern (`hex`, `square`, or `both`). Default: `both`.
- `--preset`: One or more preset names from `ammo_box.json`. Permutes across combinations defined in `-config`.
- `--preset-file`: Path to presets JSON file (default: `./ammo_box.json`).
- `--only`, `--output`: Export only specific part keys from the part table.
- `--all-parts`: Export all part keys including standalone latches, previews, desiccant cans, and lapping tools.
- `--preview`: Render 1080p 3D assembly preview image (`<config_stem>.png`) placed alongside the `.zip` archive in the parent directory.
- `--no-preview`: Explicitly disable preview image generation.
- `--crop-preview`: Automatically crop excess background whitespace around 1080p preview PNG renders, framing the model tightly with clean margins (default: enabled). Use `--no-crop-preview` to disable.
- `--crop-padding`: Margin padding in pixels around the model bounding box during auto-cropping (default: `30`).
- `--zip`: Bundle each exported configuration into a standalone `<config_stem>.zip` archive. For ideal packing form boxes, all tier layers (`layer0_7rx10c/`, `layers1-3_8rx10c/`) are packaged into a single unified archive per configuration, with corresponding tier preview PNGs placed outside the archive.
- `-overwrite`, `--overwrite`, `-f`, `--force`: Overwrite existing files on disk instead of skipping them.
- `-retry`, `--retry`: Re-try only the exports that failed from the last batch. Can run standalone (reloading failed jobs from `.last_failed.json` or `manifest.csv`) or filtered against specified targets.
- `--max-retries`: Number of times to retry failed exports within a batch before giving up (default: `2`).
- `--check-manifold`: Perform pure-Python 2-manifold topology verification on exported STL files, calculating face count, boundary edges (holes), non-manifold edges, inverted winding, and genus (default: enabled). Use `--no-check-manifold` to disable.
- `-delete-after-zip`, `--delete-after-zip`: In zip mode, delete uncompressed output folder and STL files after verifying archive integrity with `testzip()`. Leaves only `<config_stem>.zip` and `<config_stem>*.png` previews.
- `-j`, `--jobs`: Concurrent worker processes (default: `4`).
- `-D`, `--define`: Key-value OpenSCAD variable overrides (e.g. `-D wall_thickness=3.0`).
- `-o`, `--output-dir`: Output directory root (default: `./stl`).
- `--backend`: OpenSCAD backend (`auto`, `Manifold`, `enable`, `none`). Default: `auto`.
- `--format`: Mesh format (`binstl`, `asciistl`, `stl`, `3mf`, `off`, `amf`). Default: `binstl`.
- `--manifold-only`, `--require-manifold`: Abort immediately with an error exit code if the detected OpenSCAD binary lacks Manifold engine support (prevents accidental fallback to slow legacy CGAL rendering). Can also be enabled via `manifold_only = true` in config files.
- `--repair`, `--repair-mesh`: Automatically repair and seal non-manifold or defective meshes using `pymeshfix` (`MeshFix` / `PyTMesh`). Can also be toggled via `repair = true` in config files.
- `--clean-manifest`: Prune records from `manifest.csv` whose corresponding `.stl` files or `.zip` packages no longer exist on disk.
- `--dry-run`: Display commands without executing renders.

---

### PowerShell Batch Exporter (`export-ammoboxes.ps1`)

The PowerShell script provides complete feature parity on Windows with asynchronous streaming of `echo()` output to prevent pipe deadlocks, throttled background process pooling, and automatic Manifold backend detection.

```powershell
# Basic export (9x19mm 6x7 hex and square)
.\export-ammoboxes.ps1 -ShellType "9x19mm" -Arrangement 6x7

# Export multiple cartridges and layouts with 6 worker jobs
.\export-ammoboxes.ps1 -ShellType "9x19mm", ".45 ACP" -Arrangement 5x10, 6x10 -Pattern hex -Jobs 6

# Export specific parts only
.\export-ammoboxes.ps1 -ShellType "5.56x45mm" -Arrangement 10x10 -Only box, lid, lip

# Export directly from an ammo_box.json preset
.\export-ammoboxes.ps1 -Preset "9mm Luger 50rd Hex (.50 Cal M2A1)"

# Dry-run: view generated command strings
.\export-ammoboxes.ps1 -Preset "12 Gauge 25rd Square (Sportsman Dry Box)" -DryRun

# Export using a multi-combinational config file with archive cleanup
.\export-ammoboxes.ps1 -Preset "9mm 30 cal ideal pack" -Config "expconfig_latches.txt" -Force -DeleteAfterZip

# Pass custom parameters via hashtable
.\export-ammoboxes.ps1 -ShellType "9x19mm" -Arrangement 5x10 -Define @{ layer_height = 0.16; box_outer_side_wall_thickness = 3.2; box_outer_end_wall_thickness = 1.6 }

# Re-try only the exports that failed from the last batch
.\export-ammoboxes.ps1 -Retry

# Export with automatic in-batch retries and pure C# 2-manifold validation
.\export-ammoboxes.ps1 -Preset "9mm ideal hf30" -MaxRetries 2 -CheckManifold
```

#### PowerShell CLI Parameters Reference
- `-Config` (Aliases: `-ConfigFile`, `-c`): Path to multi-combinational export configuration text file (e.g. `export_config.txt`). Supports multi-valued combination blocks, scalar overrides, and strict precedence.
- `-ShellType` (Aliases: `-Cartridge`, `-cartridges`, `-shelltype`): Array of cartridge names.
- `-Arrangement` (Aliases: `-Layout`, `-RowsByCols`, `-arrangement`): Array of `ROWSxCOLS` strings (e.g. `10x10`, `6x7`).
- `-Pattern` (Alias: `-patterns`): `hex`, `square`, or `both` (default: `both`).
- `-Preset` (Aliases: `-p`, `-presets`): Array of preset names from `ammo_box.json`. Permutes across combinations defined in `-Config`.
- `-PresetFile`: Path to presets JSON file (default: `.\ammo_box.json`).
- `-Only` (Aliases: `-output`, `-parts`): Array of specific part keys to export.
- `-AllParts`: Export all distinct part types including diagnostic previews, latches, desiccant cans, and trays.
- `-Preview`: Render 1080p 3D assembly preview image (`<config_stem>.png`) placed alongside the `.zip` archive in the parent directory.
- `-NoPreview`: Disable preview image generation.
- `-CropPreview` (Alias: `-croppreview`): Automatically crop excess background whitespace around 1080p preview PNG renders, framing the model tightly with clean margins (default: enabled).
- `-NoCropPreview`: Disable automatic cropping of preview PNG renders.
- `-CropPadding` (Aliases: `-croppadding`, `-PreviewPadding`): Margin padding in pixels around the model bounding box during auto-cropping (default: `30`).
- `-Zip`: Bundle each exported configuration into a standalone `<config_stem>.zip` archive. For ideal packing form boxes, all tier layers (`layer0_7rx10c/`, `layers1-3_8rx10c/`) are packaged into a single unified archive per configuration, with corresponding tier preview PNGs placed outside the archive.
- `-Force` (Aliases: `-Overwrite`, `-f`): Overwrite existing files on disk instead of skipping them.
- `-Retry` (Aliases: `-retry`, `-retry_failed`): Re-try only the exports that failed from the last batch. Can run standalone (reloading failed jobs from `.last_failed.json` or `manifest.csv`) or filtered against specified targets.
- `-MaxRetries` (Aliases: `-max_retries`, `-retries`): Number of times to retry failed exports within a batch before giving up (default: `2`).
- `-CheckManifold`: Perform pure C# 2-manifold topology verification on exported STL files, calculating face count, boundary edges (holes), non-manifold edges, and genus (default: enabled).
- `-NoCheckManifold`: Disable manifold topology verification.
- `-Repair` (Alias: `-repair_mesh`): Attempt automated mesh repair when non-manifold geometry is detected.
- `-DeleteAfterZip` (Alias: `-delete_after_zip`): In zip mode, delete uncompressed output folder and STL files after verifying archive integrity. Leaves only `<config_stem>.zip` and `<config_stem>*.png` previews.
- `-Jobs` (Alias: `-j`): Number of concurrent OpenSCAD processes (1 to 64, default: `4`).
- `-Define` (Alias: `-D`): Hashtable of extra OpenSCAD variable overrides (`@{ layer_height = 0.20 }`).
- `-OutputDir` (Aliases: `-Output`, `-o`): Root directory for STL output and logs (default: `.\stl`).
- `-OpenScadPath`: Path to `openscad.exe` or `openscad.com` (default: nightly path).
- `-Format`: Export mesh format (default: `binstl`).
- `-Backend`: Backend selection (`auto`, `backend`, `enable`, `none`). Default: `auto` (probes for Manifold).
- `-ManifoldOnly` (Alias: `-RequireManifold`): Abort execution immediately if Manifold backend is missing. Can also be set via `manifold_only = true` in config file.
- `-CleanManifest`: Prune records from `manifest.csv` if their corresponding `.stl` or `.zip` files no longer exist.
- `-Strict`: Enable strict assertion checks (`strict_checks = true`).
- `-HardWarnings`: Pass `--hardwarnings` to OpenSCAD so built-in warnings abort the render.
- `-DryRun`: Print command lines without running renders.

---

### Automated Retries & Failure Recovery (`.last_failed.json`)

Both the Python and PowerShell exporters feature an integrated resilience engine designed for long-running batch exports:
- **In-Batch Automatic Retries (`--max-retries` / `-MaxRetries`)**: If an export fails due to a transient process error, OpenSCAD timeout, or missing font glyph lock, the exporter automatically retries the failed job up to 2 times (configurable via `--max-retries N` or `max_retries = N` in config) before moving on.
- **Persistent Failure State (`.last_failed.json`)**: If any jobs still fail after all retry attempts, their complete invocation command lines, output paths, and packaging metadata are serialized into a `.last_failed.json` file in the output root (`stl/.last_failed.json`).
- **Standalone Failure Re-Run (`--retry` / `-Retry`)**: To re-run only the failed exports without re-rendering the hundreds of successful STLs, simply execute:
  ```bash
  python3 export_ammoboxes.py --retry
  # or in PowerShell:
  .\export-ammoboxes.ps1 -Retry
  ```
- **Automatic State Cleanup**: Once all previously failed exports render successfully, the exporter automatically clears `.last_failed.json`.
- **Target-Filtered Retries**: You can also supply target flags alongside `--retry` (e.g. `python3 export_ammoboxes.py --preset "9mm ideal hf30" --retry`); the exporter filters the planned job list down to only the jobs that failed in the last batch.

---

### Configuration Files & Batch Workflows (`--config` / `-Config`)

Both the Python and PowerShell batch exporters support human-readable configuration files. Instead of passing long strings of arguments on the command line every time, you can define cartridges, arrangements, latch variations, and output parts inside a `.txt` config file to run complex combinatorial export matrixes in a single command.

A fully documented template is included in the repository at [`export_config.example.txt`](file:///media/e/4d76de15-c883-421e-9720-5d0a849d45d3/projects/Slop/export_config.example.txt).

```bash
# Run a full multi-combinational batch run from a config file
python3 export_ammoboxes.py -config export_config.txt

# Windows PowerShell equivalent
.\export-ammoboxes.ps1 -Config export_config.txt
```

#### Config File Syntax & Formatting

The parser is forgiving and supports two clean structures:
1. **Multi-Valued Combination Blocks (`key = { ... }`)**: Used for variables that should expand into a combinatorial matrix (Cartesian product). Items inside the braces are listed one per line. Whitespace, indentation, and trailing commas/newlines are handled automatically.
2. **Scalar Key-Value Overrides (`key = value`)**: Used for single-value switches, global settings, or specific OpenSCAD parameter overrides.
3. **Comments**: Lines starting with `#` or `//` are ignored, allowing you to annotate or temporarily disable settings.

```ini
# Target cartridge chamberings (must match cartridge_db.scad)
shelltype = {
    9x19mm
    .357 Magnum
}

# Grid layouts (Rows along Y x Columns along X)
arrangement = {
    10x7
    10x8
}

# Latch variations (generates both with_latches/ and no_latches/ builds)
locking_latch_enable = {
    true
    false
}

# Specific part targets to render for every combination
output = {
    box_no_backing
    lid_pip
    stacking_lip
}

# Global export settings
pattern = hex
preview = true
zip = true
# delete_after_zip = true
# overwrite = true
# retry = true
# max_retries = 2
# check_manifold = true

# Direct OpenSCAD parameter overrides
layer_height = 0.20
container_preset = HF Plastic 30 Cal
```

#### Parameter Priority Hierarchy

Settings are resolved using a strict three-tier precedence hierarchy:

```
[ Tier 1: Command-Line Flags ]  (Highest Priority: -shelltype, -arrangement, -overwrite, etc.)
              ↓ overrides
[ Tier 2: Configuration File ]  (Settings defined in -config file or preset permutation blocks)
              ↓ overrides
[ Tier 3: OpenSCAD Script ]     (Base preset definitions in ammo_box.json & script defaults)
```

1. **Tier 1 — CLI Arguments (Highest)**: Any flag passed directly on the command line immediately overrides both the config file and preset values.
   - Example: Running `python3 export_ammoboxes.py -config expconfig.txt -c "9x19mm"` will use all layouts, latch permutations, and part lists defined in `expconfig.txt`, but will restrict the export strictly to `9x19mm`.
   - Example: Passing `-overwrite` (or `-Force`) forces fresh renders even if `overwrite = false` in the config file.
2. **Tier 2 — Configuration File**: Config file blocks override preset defaults.
   - Example: Running `python3 export_ammoboxes.py --preset "9mm 30 cal ideal pack" -config expconfig_latches.txt` where the config defines `locking_latch_enable = { true, false }` will generate **both** latch-enabled and latch-disabled variants of that preset in separate folders.
3. **Tier 3 — OpenSCAD Script Defaults & Presets (Lowest)**: Base parameters defined in `ammo_box.scad` and preset JSON records serve as fallbacks when not explicitly overridden above.

#### Nested Output Directory Structure

The exporter organizes exports into a clean, predictable hierarchy designed for easy browsing, slicer loading, and direct distribution:

##### Standard Box Directory Layout
Standard configurations are grouped by cartridge and grid footprint, with latch/custom variations isolated into dedicated subdirectories:

```text
stl/
└── 9x19mm/
    ├── 9x19mm_hex_10rx7c_with_latches.zip       <-- Archive containing all parts for this config
    ├── 9x19mm_hex_10rx7c_with_latches.png       <-- 1080p preview placed outside archive
    ├── 9x19mm_hex_10rx7c_no_latches.zip
    ├── 9x19mm_hex_10rx7c_no_latches.png
    └── hex_10rx7c/
        ├── with_latches/
        │   ├── 9x19mm_hex_10rx7c_box_no_backing.stl
        │   ├── 9x19mm_hex_10rx7c_lid_pip.stl
        │   └── 9x19mm_hex_10rx7c_stacking_lip.stl
        └── no_latches/
            ├── 9x19mm_hex_10rx7c_box_no_backing.stl
            ├── 9x19mm_hex_10rx7c_lid_pip.stl
            └── 9x19mm_hex_10rx7c_stacking_lip.stl
```

##### Ideal Packing Form Directory Layout (Unified Single Archive)
Ideal packing boxes contain multiple inter-stackable tiers (such as a 70-round `layer0` bottom box and an 80-round `layers1-3` upper box). Because these tiers are engineered to fit together inside a specific ammo can, the exporter bundles all layers into a **single unified `.zip` archive per configuration**:

```text
stl/
└── 9x19mm/
    ├── 9x19mm_hex_ideal_pack_9mm_30_cal_with_latches.zip   <-- Unified archive with all tiers
    ├── 9x19mm_hex_ideal_pack_9mm_30_cal_with_latches_layer0_7rx10c.png
    ├── 9x19mm_hex_ideal_pack_9mm_30_cal_with_latches_layers1-3_8rx10c.png
    └── with_latches/
        └── ideal_pack_9mm_30_cal/
            ├── layer0_7rx10c/
            │   ├── 9x19mm_hex_layer0_7rx10c_box_no_backing.stl
            │   └── ...
            └── layers1-3_8rx10c/
                ├── 9x19mm_hex_layers1-3_8rx10c_box_no_backing.stl
                └── ...
```

- **Preview File Placement & Automated Cropping**: Previews (`.png`) are automatically saved into the parent directory alongside the `.zip` archive rather than buried inside subfolders. Both exporters automatically detect canvas background color and crop away excess whitespace/borders, framing the 3D model tightly with clean 30px padding so thumbnails and full-size images focus on the box geometry.
- **`-delete-after-zip` / `-DeleteAfterZip` Clean Distribution Mode**: When this flag is enabled, the exporter verifies the integrity of each created `.zip` file using internal CRC checksum checks (`testzip()`). Once verified, it removes the uncompressed intermediate `.stl` files and subdirectories, leaving only the clean `<config_stem>.zip` package and `<config_stem>*.png` previews.

#### Manifest Tracking (`manifest.csv`)

Every batch export run produces and maintains an updated master catalog spreadsheet in the output root (`stl/manifest.csv`), alongside a package-local `manifest.json` inside each exported configuration folder:

| Column | Description | Example |
| :--- | :--- | :--- |
| `Name` | Unique job identifier matching the output file stem | `9x19mm_hex_10rx7c_box_no_backing` |
| `Cartridge` | Chambering name matching `cartridge_db.scad` | `9x19mm` |
| `Pattern` | Pocket packing grid pattern | `hex` or `square` |
| `Layout` | Grid dimensions (Rows x Columns) | `10rx7c` |
| `Part` | Target part key | `box_no_backing`, `lid_pip` |
| `Rounds` | Total ammunition capacity | `70` |
| `Status` | Generation outcome (`OK`, `SKIPPED`, `EMPTY`, `FAILED`) | `OK` |
| `ExitCode` | OpenSCAD process exit status code | `0` |
| `Bytes` | Final file size on disk in bytes | `8016984` |
| `Seconds` | Render execution duration in seconds | `4.21` |
| `File` | Full absolute or relative path to the exported STL | `/stl/9x19mm/.../box.stl` |
| `Fit` | Ammo can fitment assertion result | `PASS (70 rds)` or `FAIL (Too wide)` |
| `Watertight` | 2-manifold closed surface verification | `true` or `false` |
| `Triangles` | Raw facet/triangle count in exported mesh | `124580` |
| `Timestamp` | ISO 8601 UTC timestamp of export | `2026-10-15T05:04:49+00:00` |
| `Source` | Attribution source (`CLI`, config file name, or preset name) | `expconfig.txt` |

##### Master Catalog Upsert & Clean Pruning
- **Cumulative Upsert Mode**: `manifest.csv` acts as a cumulative master catalog across multiple export sessions. Re-running the exporter on different calibers, layouts, or presets updates existing records and appends new ones rather than overwriting previous batch entries. Existing metadata (render times, topology results, timestamps) for skipped files is preserved.
- **Manifest Pruning (`--clean-manifest` / `-CleanManifest`)**: If obsolete files or test batches were deleted from disk, running with this flag scans existing catalog entries and prunes rows whose target `.stl` files or parent `.zip` packages no longer exist.

##### Package-Local `manifest.json` Metadata
Before each package folder is compressed into its final `.zip` archive, the exporter writes a structured `manifest.json` directly into the package directory:
```json
{
  "name": "9x19mm_hex_10rx7c_with_latches",
  "type": "standard",
  "timestamp": "2026-10-15T05:04:49+00:00",
  "source": "expconfig.txt",
  "archive": "9x19mm_hex_10rx7c_with_latches.zip",
  "files": [
    "9x19mm_hex_10rx7c_box_no_backing.stl",
    "9x19mm_hex_10rx7c_lid_pip.stl",
    "9x19mm_hex_10rx7c_stacking_lip.stl"
  ]
}
```
This file is archived into the `.zip`, providing programmatic access to the package contents, build timestamp, and source configuration without having to parse file names.

### Creating Custom Presets in `ammo_box.json`

The `ammo_box.json` file uses standard OpenSCAD Customizer JSON formatting. You can save presets directly through the OpenSCAD GUI (**Customizer -> + Save Preset**) or edit `ammo_box.json` by adding a new block under `"parameterSets"`:

```json
{
    "fileFormatVersion": "1",
    "parameterSets": {
        "My Custom 9mm 100rd Box": {
            "selected_cartridge_name": "9x19mm",
            "packing_pattern": "hex",
            "box_rows": "10",
            "box_columns": "10",
            "percent_cartridge_exposed": "30",
            "locking_latch_enable": "true",
            "container_check": "true",
            "container_preset": ".50 Cal (M2A1)"
        }
    }
}
```

Once saved, export your custom preset immediately:
```bash
python3 export_ammoboxes.py --preset "My Custom 9mm 100rd Box"
```

---

## 3D Printing, Slicing & Calibration Guide

### PrusaSlicer MK4S HF Profile: High Speed Translucent AmmoBox

A specialized, importable profile package is included directly in this repository for the **Prusa MK4S with High Flow (HF) 0.4mm nozzle**, configured for **High Speed PLA+ (Natural / Translucent)** filament (rated up to 400 mm/s) with all parts plated together on the build plate.

#### Included Profile Files:
1. **`PrusaSlicer_MK4S_HF04_Translucent_AmmoBox_Bundle.ini`**: Unified Config Bundle containing both the Print Settings and Filament profiles.
   - **How to Import**: In PrusaSlicer, click **File -> Import -> Import Config Bundle...** and select this file. Both presets will appear in your dropdown menus immediately.
2. **`print_0.20mm_translucent_ammobox_mk4s_hf04.ini`**: Standalone print settings profile (`0.20mm HighSpeed Translucent AmmoBox @MK4S HF0.4`).
   - **How to Import**: Click **File -> Import -> Import Config...** and select this file.
3. **`filament_high_speed_pla_plus_natural_mk4s_hf04.ini`**: Standalone filament profile (`High Speed PLA+ Natural Translucent @MK4S HF0.4`).
   - **How to Import**: Click **File -> Import -> Import Config...** and select this file.

#### Design Priorities & Technical Breakdown:

| Priority | Objective | Slicer Configuration in Profile | Engineering Rationale |
| :--- | :--- | :--- | :--- |
| **1. Speed** | Maximize speed-to-defect ratio | • Infill: 280 mm/s<br>• Perimeters: 240 mm/s (ext: 180 mm/s)<br>• Solid infill: 250 mm/s (top: 160 mm/s)<br>• Max flow: 26 mm³/s<br>• Accel: 3500–4000 mm/s²<br>• Dynamic overhang speeds enabled | Exploits the MK4S CHT-style High Flow nozzle and 360° turbine cooling to maintain near-maximum speeds without exceeding volumetric melt limits or causing corner ringing. |
| **2. Minimal Stringing** | Zero cobwebs in pocket bores or rails | • Avoid crossing perimeters: Enabled (detour: 0/unlimited)<br>• Retraction: 0.8 mm at 40 mm/s (deretract: 30 mm/s)<br>• Wipe while retracting: Enabled (70% retract before wipe)<br>• Retract on layer change: Enabled<br>• Z-hop: 0.2 mm<br>• Temp: 220°C (100% fan) | Direct-drive Nextruder tuning combined with combing (travel moves routed strictly within printed walls) prevents the nozzle from traversing open pocket bores, eliminating post-processing cleanup. |
| **3. Dimensional Accuracy** | Exact rail fits, PiP latch clearances & cartridge holes | • Wall ordering: Inner perimeters first (`external_perimeters_first = 0`)<br>• Elephant's foot compensation: 0.20 mm<br>• Seam position: `rear`<br>• Perimeter generator: Arachne<br>• Extrusion multiplier: 1.00 | Inner perimeters freeze first to lock in internal pocket bore diameters and rail tongue geometry. Elephant's foot compensation prevents the inverted lid mouth and latch track from mushrooming. Rear seam placement isolates start zits away from sliding rail faces. |
| **4. Structural Strength** | Drop resistance under heavy cartridge loads | • Perimeters: 4 walls (1.8 mm solid shell)<br>• Top / Bottom solid layers: 5 layers (1.0 mm)<br>• Infill: 20% Gyroid<br>• Infill overlap: 25% | 4 perimeters ensure side rail tongues and sliding dovetail tracks are 100% solid plastic. Gyroid infill provides isotropic 3D shear strength against dropping or shifting. |
| **5. Optical Clarity** | Maximized translucence & minimal milky hazing | • Material: Natural (unpigmented) PLA+<br>• Solid infill line width: 0.48 mm<br>• Infill line width: 0.48 mm<br>• Temp: 220°C (225°C first layer)<br>• Infill angle: 45° uniform rectilinear/monotonic | Wider extrusion beads and 220°C melt temperature fuse layer lines with fewer refractive boundary crevices, allowing unpigmented polymer to transmit light cleanly so primer and cartridge brass are clearly visible. |
| **6. All Other Concerns** | Seamless plated printing | • Complete objects: 0 (layer-by-layer across all plated parts)<br>• Support material: Disabled (0)<br>• Brim: Disabled (0)<br>• Bed temp: 60°C (PEI sheet) | Prints the entire kit (box, lid with print-in-place latches, stacking lip) in a single run with zero deburring and zero post-print support removal. |

---

### General Slicer Guidelines & Setup
- **Layer Height**: `0.20 mm` (optimal balance of speed and 45° rail overhang quality). For high-precision fit, `0.16 mm` is excellent. Seam and ceiling heights snap automatically to multiples of your configured layer height.
- **Wall Loops / Perimeters**: **3 or 4 walls** (minimum 1.6 mm solid perimeter). Strong walls are essential for rail rigidity, dovetail strength, and drop resistance.
- **Top / Bottom Solid Layers**: **4 or 5 layers** (minimum 0.8–1.0 mm).
- **Infill**: **15% to 25%** Gyroid, Grid, or Honeycomb. Avoid low-density infill to prevent sagging beneath the pocket floor.
- **Material Selection**:
  - **High Speed PLA+ (Natural / Translucent)**: Recommended. Maximum print speed, crystal-clear translucency, rigid detents, and rapid printing with the included MK4S HF profile.
  - **PETG**: Superior drop impact resistance and temperature tolerance (e.g. hot vehicles). Ensure cooling is sufficient to prevent stringing in bores.
  - **ABS / ASA**: Excellent UV/outdoor durability and temperature resistance. An enclosure is recommended to prevent corner lifting on large boxes.

### Critical Slicer Settings
1. **Bed Adhesion & Outer Brim (Especially Multi-Material Prints)**:
   - Enable an **Outer Brim (5–8 mm width)** on both box body and lid to eliminate corner peeling and warping, particularly when executing multi-material prints with multiple bed temperature cycles.
   - **Ideal Packing Stacking Recess Caveat**: On ideal packing form boxes featuring intersecting multi-tier stacking lip channels carved into the box bottom, be aware that slicers may interpret internal channel boundaries as "outer" perimeters. Always set your slicer's brim type strictly to **"Outer brim only"** (not "Auto" or "Outer and inner brim") to avoid generating unwanted brim plastic deep inside the recessed stacking channels.
2. **Wall Thickness vs. Latch Compatibility Matrix**:
   - Match your outer side wall thickness (`box_outer_side_wall_thickness`) to your desired latch configuration:
     - **Ultra-Thin Walls (< 1.6 mm)**: No latches (`locking_latch_enable = false`). The wall envelope cannot accommodate sliding dovetail tracks without breaching pocket bores.
     - **Thin Walls (1.6 mm – 2.4 mm)**: Plated standalone latches (`latches_plated`) or no latches. Too thin for print-in-place track retention shoulders, but accepts snap-in plated sliders.
     - **Medium Walls (2.4 mm – 3.2 mm)**: Plated latches, Print-in-Place (PiP) latches (`lid_pip`), or no latches. Optimal for general-purpose high-capacity boxes.
     - **Thick Walls (> 3.2 mm)**: Print-in-Place (PiP) latches (`lid_pip`) or no latches. Heavy-duty builds with maximum drop-impact resistance.
3. **Support Enforcers for Print-in-Place (PiP) Latches**:
   - **No Automatic / Global Supports**: The box body, rails, detents, and latchless lids are 100% support-free.
   - For `lid_pip` (print-in-place latch lids), use **paint-on Support Enforcers strictly on the bottom edge overhang surfaces of the PiP latches**.
   - Configure **Supports on build plate only**. Do not enable tree or everywhere supports, as support material inside the dovetail travel tracks will permanently lock the sliders.
4. **Seam Placement -> Rear / Manual**:
   - **Crucial Rule**: Never allow layer start seams on the sliding rail surfaces (along the Y rails or box depth) or on detent studs.
   - Set **Seam Position to "Rear"** or manually paint the seam along the fixed rear wall or outer back corners. Seam zits on rails will bind the sliding lid.
5. **Retraction & Wipe Tuning (Eliminate Pocket Bore Stringing)**:
   - Direct Drive: 0.6–0.8 mm retraction length at 35–45 mm/s.
   - Bowden: 3.0–5.0 mm retraction length at 40–50 mm/s.
   - Enable **Wipe while retracting** (OrcaSlicer / Bambu Studio) or **Wipe on loops** (PrusaSlicer) with a wipe distance of 1.5–2.0 mm. This wipes the nozzle inside the wall before traversing open pockets, completely eliminating stringing between pocket bores.
   - Enable **Avoid crossing perimeters / Combing** set to "Within infill".
6. **Wall Ordering**:
   - Set Wall Ordering to **"Inner / Outer / Inner"** or **"Inner walls first"**. This ensures pocket bore diameters and rail tongue dimensions are printed with exact dimensional fidelity without outer wall push-out.
7. **First Layer Elephant's Foot Compensation**:
   - Set Elephant's Foot Compensation to `0.15–0.20 mm`. On the lid (printed upside down with top face on the bed), elephant's foot can mushroom the lower edge of the dovetail latch track if uncompensated.

---

## Comprehensive Troubleshooting Guide

### 1. Print-In-Place Latch is Fused or Hard to Free
- **Symptom**: The sliding latch panel cannot be pushed free from the lid after printing.
- **Cause & Fix**:
  - **Horizontal Clearances**: Tune `locking_latch_clearance_x = 0.14 mm` (dovetail flank sliding fit) and `locking_latch_clearance_y = 0.20 mm` (depth into sidewall). If your printer over-extrudes, calibrate your slicer's **Flow Rate / Extrusion Multiplier** or set **X-Y Contour Compensation** to `-0.05 mm`.
  - **Vertical Air Gap**: Ensure `locking_latch_vert_clearance = 0.25 mm`. This maintains an open layer air gap between the latch shoulder and the lid stop ledge in the printed locked position.
  - **Initial Break-In**: Insert a small flathead screwdriver or plastic pry tool under the top edge of the latch slider and apply gentle, firm downward pressure along the slider axis. You should hear a clean snap as any microscopic bridging strands separate.

### 2. Latch Slides Too Freely or Won't Stay in Position
- **Symptom**: The latch falls down by gravity or won't snap into open/closed positions.
- **Cause & Fix**:
  - Check the latch detent bead size: increase `locking_latch_detent_diameter` from `1.0 mm` to `1.2 mm` or `1.4 mm`.
  - Ensure the print was sliced with perimeters first so the small spherical beads are fully formed.

### 3. Lid Binds or Slides Too Stiffly on Rails
- **Symptom**: Sliding the lid requires excessive force or jams halfway.
- **Cause & Fix**:
  - **Seam Zits**: Inspect the rails for zits or blobs. Move slicer seam placement to **Rear**.
  - **Pre-Tension Camber**: Reduce `lid_flex_pretension` from `0.10 mm` to `0.05 mm` or `0.0 mm`.
  - **Rail Clearance**: Increase `lid_rail_clearance` from `0.0 mm` to `0.10 mm` or `0.15 mm`.
  - **Bed-In Lapping**: Rub a paraffin wax candle, dry silicone spray, or PTFE dry lube along the rail tongues. Slide the lid back and forth 10 times to burnish the layer lines into glass-smooth sliding tracks.

### 4. Lid is Too Loose or Slides Open Accidentally
- **Symptom**: The lid has excess play and opens without intentional force.
- **Cause & Fix**:
  - Increase `lid_flex_pretension` to `0.35 mm` or `0.45 mm` to increase the inward spring force of the lid sidewalls.
  - Increase `lid_detent_engagement` from `0.8 mm` to `1.0 mm` or `1.2 mm`.
  - Ensure `locking_latch_enable = true` and engage the side latches when closed.

### 5. Cartridges Fit Too Tightly in Pocket Bores
- **Symptom**: Cartridges do not drop freely into pockets or require force to remove.
- **Cause & Fix**:
  - **Clearance Parameter**: Increase `cartridge_hole_clearance` from `0.14 mm` to `0.20 mm` or `0.25 mm`.
  - **Slicer Hole Compensation**: Set slicer **X-Y Hole Compensation** to `+0.05 mm` to `+0.10 mm`.
  - **Bore Lapping Tool**: Print `render_part = "lapping_cartridge"`, wrap with 600-grit wet/dry sandpaper, chuck into a cordless drill at low RPM, and lap the pocket bores for 3–5 seconds per pocket.

### 6. Lettering or Labels Overlap the Box Edges
- **Symptom**: Long caliber names (e.g. `7.62x54mmR`, `.300 Winchester Magnum`) spill over the lid boundaries.
- **Cause & Fix**:
  - Leave `label_auto_fit = true`. The generator measures the bounding box of the printable area and automatically downscales the font point size until the full string fits comfortably.
  - If desired, rotate lid text by changing `label_rotation_lid` between `0°`, `90°`, `180°`, or `270°`.

### 7. Backing Plaque Export is Empty (0 Bytes)
- **Symptom**: Rendering `box_backing` or `lid_backing` produces an empty STL.
- **Cause & Fix**:
  - When rendering backing plaque parts, the corresponding backing flag **must be enabled**: set `text_backing_box = true` when rendering `box_backing`, and set `text_backing_lid = true` when rendering `lid_backing`. Both CLI batch export scripts handle this automatically.

### 8. OpenSCAD Takes Long to Render or Freezes
- **Symptom**: OpenSCAD CSG evaluation is slow on large boxes (e.g. 10x10 arrays with 100 profiled cavities).
- **Cause & Fix**:
  - Install the latest **OpenSCAD Nightly Build** and enable the **Manifold** backend via **Edit -> Preferences -> Advanced -> Turn on Manifold** or pass `--backend=Manifold` on the CLI. The Manifold engine evaluates CSG operations up to 50 times faster than the legacy CGAL engine.

### 9. Mesh Topology & 2-Manifold Slicer Validation
- **Guaranteed Manifold Geometry**: All exported parts from `ammo_box.scad` feature precision CSG epsilon overlap offsets across bullet ogives, case necks, pocket blocks, seam cutouts, and shored lid rails.
- **Watertight Slicer Compatibility**: Geometry exported with OpenSCAD Nightly (`--backend=Manifold`) produces mathematically closed, 100% 2-manifold watertight meshes with zero open boundary holes and zero non-manifold edges. Slicers (PrusaSlicer, Bambu Studio, OrcaSlicer, Cura) load all exported `.stl` files directly without repair prompts or inverted normals.
- **Automated Mesh Repair Integration**: If rendering on older OpenSCAD versions or non-standard configurations, the Python batch export script provides optional automated mesh repair via `--repair` (leveraging `pymeshfix`).

---

## Supported Cartridges & Ammo Can Presets

### Cartridge Database (`cartridge_db.scad`)
The database includes over 110 factory-standard ANSI/SAAMI and CIP specifications organized into four main categories:
- **Rimfire**: `.17 HM2`, `.17 HMR`, `.22 Short`, `.22 LR`, `.22 WMR`, `.22 WRF`.
- **Handgun**: `4.6x30mm`, `5.7x28mm`, `7.62x25 Tokarev`, `9x18 Makarov`, `9x19mm Parabellum`, `.380 ACP`, `.38 Special`, `.357 Magnum`, `.357 SIG`, `.40 S&W`, `10mm Auto`, `.45 ACP`, `.45 Colt`, `.44 Special`, `.44 Magnum`, `.50 AE`, `.500 S&W Magnum`, and many more.
- **Rifle**: `.204 Ruger`, `.222 Rem`, `.223 Rem / 5.56x45mm`, `.224 Valkyrie`, `.243 Win`, `6mm ARC`, `6mm Creedmoor`, `6.5 Grendel`, `6.5 Creedmoor`, `6.5 PRC`, `6.8 SPC`, `7.62x39mm`, `.300 Blackout`, `.308 Win / 7.62x51mm`, `.30-06 Springfield`, `.300 Win Mag`, `.300 PRC`, `.303 British`, `7.62x54mmR`, `8x57mm IS`, `.338 Lapua Mag`, `.375 H&H Mag`, `.45-70 Govt`, `.450 Bushmaster`, `.458 SOCOM`, `.50 BMG (12.7x99mm)`.
- **Shotshells**: `10 Gauge (3.5")`, `12 Gauge (2.75", 3", 3.5")`, `16 Gauge (2.75")`, `20 Gauge (2.75", 3")`, `28 Gauge (2.75")`, `.410 Bore (2.75", 3")`.

### Ammo Can Presets Database (`ammocan_db.scad`)
- **Military Steel Cans**:
  - `.30 Cal (M19A1)`: 255.5 × 89.0 × 170.0 mm
  - `.50 Cal (M2A1)`: 279.0 × 140.0 × 178.0 mm
  - `.50 Cal Tall (M2A2)`: 280.0 × 142.0 × 254.0 mm
  - `Fat 50 (PA-108)`: 305.0 × 172.0 × 216.0 mm
  - `40mm (M116A2)`: 444.5 × 140.0 × 254.0 mm
  - `20mm (M548)`: 450.0 × 205.0 × 355.0 mm
  - `81mm Mortar (PA-156)`: 330.0 × 135.0 × 850.0 mm
  - `120mm Mortar (PA-154)`: 790.0 × 285.0 × 145.0 mm
- **Civilian & Plastic Dry Boxes**:
  - `Plastic 50 Cal`: 290.0 × 150.0 × 180.0 mm
  - `Sportsman Dry Box`: 320.0 × 170.0 × 125.0 mm (with trapezoidal draft)
  - `HF Plastic 30 Cal`: 240.0 × 105.0 × 125.0 mm (with trapezoidal draft)
  - `HF Plastic 50 Cal`: 290.0 × 140.0 × 170.0 mm (with trapezoidal draft)
  - `Custom`: Fully customizable length, width, height, and trapezoidal top dimensions.

---

## License

Designed and maintained for open-source 3D printing and shooting sports enthusiasts. Free for personal modification, remixing, and private non-commercial manufacture.
