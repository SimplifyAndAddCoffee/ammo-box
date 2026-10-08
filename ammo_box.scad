// ============================================================
//  ammo_box.scad — parametric ammunition box with a sliding lid
//
// Supports large library of cartridge types, arbitrary sizes, 
// square or hex (tight) packing, rimmed, rimless, belted, and 
// necked cartridges, shotshells, and stripper clips.
//
// Supports automatic text labeling for round count, text 
// background color option for printing in clear box/lid materials.
//
// Includes fitment tests, multi-orientation packing, and 
// efficiency rankings for military and civilian ammo cans 
// (including trapezoidal drafted cans).
//
// ============================================================

/*  

to do / fix

1. still need room before first column for stripper clip... also, the preview clip should probably be on the second rather than the first column of cartridges.
a. single column mode should only be wide enough to squeeze a clip on one column at a time, so same spacing between columns as between the first column and the wall. stored clips mode needs double spacing between columns as spacing between first column and wall. 

2. anti-liftoff detents still not right, interfering... the one on the box wall needs to be up higher above the rail. The one on the rail end needs to have a profile that intersects with the rail profile to prevent interference. 

3. latch stop ledge should be nearer the top edge with only a thin shoulder on the latch, allowing for longer engagement of the main dovetail section with the detents.
a. add customizable params for latch width and detent size. 
b. plate PiP lid parts with latch in full locked position so that detents align during printing.
c. part: lid with latches is redundant with lid. Lid should always have latches by default unless use latches parameter is unchecked for latchless model. use lid_only or latches_only or lid_only_with_backing

4.  rail lead length is deprecated: the anti liftoff cone on the rail end now serves that purpose. 

5. I've tweaked some default values: update the json presets to use them. 

6. special packing mode: ideal ammo can fill.
-- this is specifically for the trapezoidal ammo cans, and is only valid for the upright orientation, so we don't need to worry about the others. Calculate first for the bottom layer like normal, but then for each layer above that, try to see if you can fit one or more extra rows/columns per box (same number of boxes and arrangement as the first layer) and if so, then produce multiple different boxes, each with the bottom side nesting ring sized to fit over the lid of the one below it (aligned so they expand outward from the center of the can). Choose the most efficient packing method automatically based on the maximum box size parameters provided.

7. assess and validate all plating options and make sure we're covering all the ones we need to print boxes and parts in different arrangements and with different options (with/without text backing cavity, latches, etc). Plated all can be provided for convenience of small prints but really combined plating options aren't needed beyond that as individual parts can be combined in the slicer. The exception being the print in place latches. Clean up the selection list and make it neat and orderly. 

    a. check lock and open position detents where latch interfaces with box/lid at the sides, make sure it can snap in place both closed and open positions, and that it can print in a position of no interference as well. Maintain in place printability and snug clearances where able. 
    b. latch can print in place as part of the lid, or export as a separate part aligned with the lid cutouts for multimaterial printing import. Consider plating in the half locked position so tree supports can hold it in place for in place printing without binding to the model. 
    c. make the latch ribbing inset rather than outset so it doesn't reduce clearance to other boxes.
    d. for the latch and lid we need the following plating options available: lid with latches (print in place), lid (without latches), latches (in their positions to fit how the lid is plated), and plated latches only (they're supposed to be a captive part so that might not be very useful). For the other plated modes, use print in place latches.
    e. the plated latches need to be faced the other side down.
    
    4. tri can preview: can we show the full back wall instead of partial back and front walls ? side and end cans appear to show partial walls where there should be no wall (lid)
    
    5. don't do any testing with openscad renders-- the openscad linux binary is gcal only, and takes forever to render anything. There's a nightly build exe at /opt/openscad-nightly/openscad.exe which should work but needs to be run in wine so I don't know if you can invoke it in a script or not. 
    
    6. if we CAN use the nightly exe in WINE, then we want to make a version of the export ammoboxes powershell script that runs in python or bash for it. 
  
    
*/

/*
PRINT PROFILE & SLICER RECOMMENDATIONS (To minimize stringing, blobs, & fit issues):

1. RETRACTION & WIPING:
   - Direct Drive: 0.6–0.8 mm retraction length, 35–45 mm/s retract speed.
   - Bowden: 3.0–5.0 mm retraction length, 40–50 mm/s retract speed.
   - "Wipe while retracting" (OrcaSlicer / Bambu Studio) or "Wipe on loops": ENABLE.
     Set wipe distance to 1.5–2.0 mm. This cleans the nozzle tip inside the wall
     before crossing open air, completely eliminating stringing between pocket bores.
   - "Retract on layer change": ENABLE.
   - "Avoid crossing perimeters / Combing": Set to "Within infill" so travel moves
     never track loose strings across the open cartridge pockets or rail tongues.

2. SEAM PLACEMENT:
   - Crucial: Set Seam Position to "Rear" or manually paint the seam along the 
     fixed rear wall (X = 0) or the back outer corner.
   - NEVER allow seams on the sliding dovetail/tongue rail surfaces (Y = 0 or 
     Y = box_depth) or on detent studs; seam zits on rails will bind the lid!

3. TEMPERATURE & COOLING:
   - Run a temperature tower: print at the lowest nozzle temperature that achieves
     strong layer bonding (e.g., 200–205°C for PLA, 235–240°C for PETG). A 5°C
     reduction dramatically reduces oozing and whisker strings.
   - Part Cooling Fan: 100% on bridges, overhangs, and small rail detent studs.

4. WALL ORDERING & DIMENSIONAL ACCURACY:
   - Set Wall Ordering to "Inner / Outer / Inner" or "Inner walls first".
     This ensures the inner bore diameter and rail tongue dimensions are printed
     with exact dimensional fidelity without outer wall push-out.
   - Slicer Horizontal Expansion (X-Y Hole Compensation): If your printer tends
     to print holes slightly small, set XY hole compensation to +0.05 to +0.10 mm,
     or use the built-in "cartridge_hole_clearance" parameter.

5. RAILS & POSITIVE LID RETENTION:
   - Print with layer height <= 0.2 mm (0.16–0.20 mm recommended) so the 45°
     rail overhangs and horizontal anti-lift pins form crisp, clean overhangs.
*/

include <cartridge_db.scad>
include <ammocan_db.scad>
use <qr.scad>

$fa = $preview ? 12  : 4;
$fs = $preview ? 1.0 : 0.3;

// ════════════════════════════════════════════════════════════
//  PRIMARY PARAMETERS
// ════════════════════════════════════════════════════════════

/* [Part] */

// What to render, already oriented for the bed
render_part = "assembly_preview"; // [assembly_preview, box_body, lid, lid_with_latches, lid_without_latches, latches_in_lid_position, locking_latch, stacking_lip_insert, box_labels, lid_labels, box_backing, lid_backing, plated_main, plated_main_labels, plated_main_backing, plated_all, plated_all_labels, lapping_cartridge, tri_can_preview]
// debug render modes: nest_check, detent_check, cartridge_list, test

/* [Cartridge] */

// Chambering; must match name[0] in cartridge_db.scad
selected_cartridge_name = "9x19mm"; // [".17 HM2", ".17 HMR", ".17 Remington", ".204 Ruger", ".218 Bee", ".22 Hornet", ".22 LR", ".22 Short", ".22 WMR", ".22 WRF", ".22-250 Remington", ".220 Swift", ".222 Remington", ".223 Remington", ".224 Valkyrie", ".243 Winchester", ".25 ACP", ".25-06 Remington", ".25-20 Winchester", ".270 Winchester", ".277 SIG Fury", ".30 Carbine", ".30 Luger", ".30 Super Carry", ".30-06 Springfield", ".30-30 Winchester", ".30-40 Krag", ".300 Blackout", ".300 PRC", ".300 Win Mag", ".303 British", ".308 Winchester", ".32 ACP", ".32 H&R Magnum", ".32 S&W Long", ".32 Winchester Special", ".32-20 Winchester", ".327 Federal Magnum", ".338 Lapua Magnum", ".338 Win Mag", ".348 Winchester", ".35 Remington", ".35 Whelen", ".350 Legend", ".357 Magnum", ".357 Maximum", ".357 SIG", ".375 H&H Magnum", ".38 S&W", ".38 Special", ".38 Super Auto", ".38-40 Winchester", ".38-55 Winchester", ".380 ACP", ".40 S&W", ".400 Legend", ".405 Winchester", ".41 Remington Magnum", ".416 Rigby", ".44 Magnum", ".44 Special", ".44-40 Winchester", ".444 Marlin", ".45 ACP", ".45 Auto Rim", ".45 Colt", ".45 GAP", ".45 Schofield", ".45 Win Mag", ".45-70 Government", ".450 Bushmaster", ".454 Casull", ".458 SOCOM", ".458 Win Mag", ".460 S&W Magnum", ".470 Nitro Express", ".475 Linebaugh", ".480 Ruger", ".50 AE", ".50 Beowulf", ".50-70 Government", ".50-140 Sharps", ".500 Linebaugh", ".500 S&W Magnum", ".577 Nitro Express", "4.6x30mm", "5.56x45mm", "5.7x28mm", "6mm ARC", "6mm Creedmoor", "6.5 Creedmoor", "6.5 Grendel", "6.5 PRC", "6.5x52 Carcano", "6.5x55 Swedish", "6.8 SPC", "7mm Rem Mag", "7mm-08 Remington", "7x57mm Mauser", "7.5x55mm Swiss", "7.62x25 Tokarev", "7.62x39mm", "7.62x54mmR", "7.65x53mm Argentine", "7.92x33mm Kurz", "8mm Lebel", "8x57mm IS", "9x18 Makarov", "9x19mm", "10mm Auto", "12.7x99mm", "10 Gauge 3.5in", "12 Gauge 2.75in", "12 Gauge 3in", "12 Gauge 3.5in", "16 Gauge 2.75in", "20 Gauge 2.75in", "20 Gauge 3in", "28 Gauge 2.75in", ".410 Bore 2.75in", ".410 Bore 3in"]

/* [Box size] */

// hex staggers rows for density; square aligns rows and columns
packing_pattern = "hex"; // [hex, square]
// Pockets along X
box_columns = 6; // [1:1:40]
// Pockets along Y
box_rows = 7; // [1:1:40]
// Percent of cartridge length standing above the pocket block
percent_cartridge_exposed = 33; // [5:1:95]

/* [Stripper Clips] */

// Mode for stripper clip access or storage (forces square alignment)
stripper_clip_mode = "none"; // [none, single_column_access, stored_clips]
// Standard stripper clip profile preset
stripper_clip_preset = "auto"; // [auto, "5.56mm NATO (10-rd)", "7.62x39mm (10-rd)", "7.62x51mm / .308 (5-rd)", ".30-06 (5-rd)", "7.62x54mmR (5-rd)", "Custom"]
// Extra spacing between adjacent columns (X axis) so clip can be slid on/off without box walls or adjacent clips interfering
stripper_clip_col_gap = 3.0; // [0:0.5:30]
// Extra clearance at column ends (Y axis)
stripper_clip_row_clearance = 0.0; // [0:0.25:5]
// Show stripper clip holding the rounds in assembly preview
preview_show_stripper_clip = true;
// Custom clip width (mm) if preset is Custom
stripper_clip_custom_width = 12.0; // [8:0.5:25]
// Custom clip thickness (mm) if preset is Custom
stripper_clip_custom_thickness = 2.8; // [1:0.1:6]

/* [Printer] */

// Slicer layer height; the seam and ceiling snap to it
layer_height = 0.2; // [0:0.01:0.4]
// First layer height; match layer_height for exact alignment
first_layer_height = 0.2; // [0:0.01:0.5]

/* [Text] */

// Any font installed on this machine
label_font = "Overpass:style=Bold";
// Add a round-count line under the cartridge name
label_show_count = true;
// Lid text height
label_size_lid = 6.0; // [2:0.5:20]
// Lid text orientation
label_rotation_lid = 90; // [0:90:270]
// Parameter alias for lid text orientation
lid_text_rotation = 90; // [0:90:270]
// Side text height
label_size_side = 5.0; // [2:0.5:20]
// Bury an opaque plaque behind the lid lettering
text_backing_lid = false;
// Bury an opaque plaque behind the side lettering
text_backing_box = false;
// Automatically downscale text if it exceeds available face area
label_auto_fit = true;

/* [Stacking] */

// Which face the glue-in ring is bonded to; sets plating so the elephant foot lands on the glued end and self-centres the ring
stacking_lip_side = "top"; // [top, bottom]

// ════════════════════════════════════════════════════════════
//  ADVANCED PARAMETERS
// ════════════════════════════════════════════════════════════

/* [Advanced: Container fit & Search Constraints] */

// Report how this box packs into a can; console + preview mockup
container_check = true;
// Preset can from ammocan_db.scad; Custom uses the dimensions below
container_preset = "HF Plastic 30 Cal"; // [".30 Cal (M19A1)", ".50 Cal (M2A1)", ".50 Cal Tall (M2A2)", "Fat 50 (PA-108)", "40mm (M116A2)", "20mm (M548)", "81mm Mortar (PA-156)", "120mm Mortar (PA-154)", "Plastic 50 Cal", "Sportsman Dry Box", "HF Plastic 30 Cal", "HF Plastic 50 Cal", "Custom"]
// Active orientation for the single-can preview: 0=Upright, 1=On Side, 2=On End
container_orientation = 0; // [0: Upright, 1: On Side, 2: On End]
// Show all 3 orientations side-by-side at 1/5 scale in assembly preview
container_show_tri_preview = true;
// Maximum lines of fitment results to display in console summary leaderboard
container_top_results_count = 20; // [1:1:30]

// Maximum columns per box to consider in search recommendation
container_max_columns = 30; // [2:1:40]
// Maximum rows per box to consider in search recommendation
container_max_rows = 20; // [2:1:40]
// Maximum rounds per box in search recommendation (0 = unlimited)
container_max_rounds_per_box = 250; // [0:5:500]

// Custom only: interior X / Y / height, mm (height 0 = single layer)
container_x = 0; // [0:1:2000]
container_y = 0; // [0:1:2000]
container_z = 0; // [0:1:2000]
// Custom only: top interior X / Y for trapezoidal drafted cans (0 = rectangular)
container_trap_x = 0; // [0:1:2000]
container_trap_y = 0; // [0:1:2000]
// Slack against the can walls and between adjacent boxes
container_gap = 1.0; // [0:0.5:10]
// Draw the packed can behind the box in preview
container_preview = true;
// as_built packs copies of the box you have; ideal packs the box the design search recommends
container_preview_mode = "as_built"; // [as_built, ideal]
// Centre the packed block in the can instead of corner-anchoring it
container_center_pack = true;
// After the main field, fill the leftover strip with cross-turned boxes
container_pack_remainder = true;
// Design search only: how many boxes to try along the run / across it
container_run_boxes = 4; // [1:1:8]
container_cross_boxes = 4; // [1:1:6]
// Nominal can wall, mockup only (fallback if not in DB)
container_wall = 2.0; // [0.5:0.5:5]
// Gap between the real box and the mockup
container_preview_gap = 50; // [0:5:200]

/* [Advanced: Checks] */

// Turn every advisory warning into a hard error; use for batch export
strict_checks = false;

/* [Advanced: Layout] */

// Material between neighbouring pockets; 0 leaves a knife edge, <0.4 needs min feature width 85%
box_inner_wall_thickness = 0.1; // [0:0.1:5]
// Air between the outermost pocket and the wall
cavity_side_clearance = 0.3; // [0:0.05:2]
// Outer corner fillet, square pattern only
box_corner_radius = 2.0; // [0:0.5:10]
// Slide gap between end-to-end nested boxes; hex only
nest_clearance = 0.3; // [0:0.05:2]

/* [Advanced: Walls] */

// Perimeter wall
box_outer_wall_thickness = 2.8; // [1:0.1:6]
// Floor under the pockets
box_bottom_thickness = 2.0; // [0.8:0.1:6]
// Ceiling panel carried by the lid
lid_panel_thickness = 1.6; // [0.8:0.1:6]

/* [Advanced: Fits] */

// Added to the pocket radius
cartridge_hole_clearance = 0.14; // [0:0.01:0.5]
// Added to the rim counterbore radius
rim_counterbore_clearance = 0.14; // [0:0.01:0.5]
// Extra fudge folded into every cartridge fit
global_print_clearance = 0.0; // [0:0.01:0.5]
// Air above the rim, under the ceiling
cartridge_headroom = 0.5; // [0:0.1:5]
// Extra height so the sliding lid clears every rim
box_cavity_overhead_clearance = 0.5; // [0:0.1:5]
// Sliding gap at the base/lid seam
box_lid_clearance = 0.06; // [0:0.01:0.5]

/* [Advanced: Pocket shape] */

// Pocket follows the real case profile; bottleneck cartridges only
pocket_case_profile = "profiled"; // [profiled, straight]
// Extra radial air over shoulder and neck
neck_extra_clearance = 0.10; // [0:0.01:1]
// Flat / cylindrical relief at the bullet tip to prevent conical wedging
bullet_tip_relief_dia = 2.4; // [0:0.2:6]
// Depth of tip relief pocket at bottom of bore
bullet_tip_relief_depth = 2.0; // [0:0.2:8]
// Nose shape; auto maps the database token
bullet_profile = "auto"; // [auto, rn_pistol, rn_rifle, fn, wc, swc, hp_pistol, hp_rifle]
// Also clear a round-nose pistol bullet
include_rn_pistol = false;
// Also clear a spire-point rifle bullet
include_rn_rifle = false;
// Also clear a flat-nose bullet
include_fn = false;
// Also clear a wadcutter; maximal envelope, no nose support
include_wc = false;
// Also clear a semi-wadcutter
include_swc = false;
// Also clear a pistol hollow point
include_hp_pistol = false;
// Also clear a rifle hollow point
include_hp_rifle = false;

/* [Advanced: Active Drop Latch & Locking] */

// Captive sliding dovetail latch panels on both lid sidewalls
locking_latch_enable = true;
// Latch slider manufacturing mode
locking_latch_mode = "print_in_place"; // [print_in_place, separate, multimaterial]
// Width of the sliding latch panel along X
locking_latch_width = 10.0; // [6:1:20]
// Vertical sliding travel distance of the latch panel
locking_latch_travel = 3.0; // [2:0.5:6]
// Dovetail engagement angle from vertical
locking_latch_angle = 30; // [10:1:30]
// Sliding fit clearance between latch and track
locking_latch_clearance = 0.04; // [0.1:0.02:0.4]
// Plated standalone latches orientation: outer face down or inner face down
latch_plate_face_down = "outer"; // [outer, inner]

/* [Advanced: Lid rail & retention] */

// full = symmetric dovetail; half = lid wraps a base tongue
lid_rail_style = "half"; // [full, half]
// Tongue root thickness (half) or dovetail root width (full)
lid_rail_width = 0.2; // [0.3:0.05:4]
// Outboard growth at the top of the tongue
lid_rail_flare = 1.4; // [0.1:0.05:3]
// Rail height above the seam
lid_rail_height = 3; // [0.4:0.1:4]
// Rail-to-groove sliding fit
lid_rail_clearance = 0.0; // [0:0.01:0.4]
// Thinnest wall the joint may leave
lid_rail_skin = 4.2; // [0.2:0.05:2]
// Snap stud diameter on rails (uses 45° chamfered printable dome geometry)
lid_detent_diameter = 2.0; // [0.4:0.05:3]
// Interference the lid skin splays over to snap home
lid_detent_engagement = 0.8; // [0:0.05:1]
// Number of detents along each side rail
lid_detent_count = 2; // [1, 2]
// Open travel as a fraction of box width
lid_open_fraction = 0.40; // [0.1:0.05:0.9]
// Tapered lead-in at the +X end of each rail
rail_lead_length = 0.0; // [0:0.5:20]
// Flare remaining at the very tip; 0 threads easiest
rail_lead_flare = 0.1; // [0:0.05:1]
// Plug the far end of the lid's groove; ties the end wall into the sides
lid_end_cap = true;
// Running clearance between the tongue tip and the cap face
lid_end_cap_gap = 0.3; // [0.1:0.05:2]

// Inward camber / bow of lid sidewalls creating spring-loaded retention pre-tension
lid_flex_pretension = 0.25; // [0:0.05:1.0]

// Positive horizontal anti-lift pin at the forward (+X) end of rails
rail_end_interlock_enable = true;
// Forward horizontal pin diameter
rail_end_interlock_diameter = 2.0; // [1:0.1:4]
// Forward horizontal pin length into lid socket
rail_end_interlock_length = 2.0; // [0.5:0.1:5]

// Positive horizontal anti-lift pins on fixed rear wall (-X)
rear_interlock_enable = true;
// Rear horizontal pin diameter
rear_interlock_diameter = 2.0; // [1:0.1:4]
// Rear horizontal pin length
rear_interlock_length = 1.5; // [0.5:0.1:5]

/* [Advanced: Rail shoring] */

// Concave cove buttressing the base tongue; pockets are cut back out of it
rail_shore_enable = true;
// Cove radius: how far it reaches inboard and how high it climbs
rail_shore_radius = 3; // [0:0.1:8]
// Straight vertical land at the tongue face before the curve starts
rail_shore_land = 0.0; // [0:0.1:2]

/* [Advanced: Closure] */

// Lead-in on the edges that sweep over each other as the lid shuts
closure_chamfer = 0.8; // [0:0.05:2]
// Slices in the taper; set to closure_chamfer / layer_height
closure_chamfer_steps = 3; // [1:1:12]
// Snap the closed lid down onto the fixed end wall
closure_detent_enable = true;
// Snap stud diameter (45° printable dome geometry)
closure_detent_diameter = 2.0; // [1:0.1:8]
// Interference the ceiling panel flexes over
closure_detent_engagement = 0.8; // [0:0.05:1]
// Stud centre measured in from the -X face
closure_detent_setback = 1.4; // [0.4:0.1:4]
// Number of studs across the end wall
closure_detent_count = 2; // [1:1:2]

/* [Advanced: Stacking] */

// Ring wall thickness
stacking_lip_width = 1.2; // [0.4:0.1:5]
// Recess depth on both faces = protrusion of the ring's free end
stacking_lip_height = 1.0; // [0.4:0.1:3]
// Free end: box-on-box stacking play, per side
stacking_lip_clearance = 0.3; // [0:0.01:0.6]
// Glued end, per side
stacking_lip_glue_clearance = 0.10; // [0:0.01:0.4]
// Lead-in taper at the recess mouth
stacking_lip_lead_in = 0.4; // [0:0.05:1.5]
// Slices in the taper
stacking_lip_lead_steps = 4; // [1:1:12]
// Solid rib that must survive outboard of the recess
stacking_lip_outer_min = 0.8; // [0.4:0.1:3]

/* [Advanced: Lapping cartridge] */

// Thickness of the sandpaper strip wrapped around the body
sandpaper_thickness = 0.3; // [0.2:0.05:2]
// Radial air under the wrapped sandpaper so the crease lies flat
sandpaper_fit_clearance = 0.05; // [0:0.05:1]
// Tangential width of the paper-holding kerf 
lapping_slot_width = 1.0; // [1:0.25:8]
// Depth of the paper holding kerf
lapping_slot_depth = 4; // [2:0.25:10]
// Steel shank size, across flats (1/4" hex)
hex_shank_af = 6.35; // [4:0.05:12]
// Running fit for the steel shank in the socket
hex_shank_clearance = 0.20; // [0:0.01:0.4]
// Hex socket depth from the back face
hex_socket_depth = 16; // [4:1:60]

/* [Advanced: Text] */

// Deboss depth; label-only renders emit matching positives
label_depth = 0.84; // [0.2:0.1:3]
// Text after the round count
label_count_suffix = " RDS";
// Count line size relative to the cartridge name
label_count_scale = 0.75; // [0.4:0.05:1]
// Plaque top face sits this far below the lettered surface
text_backing_inset = 0.2; // [0:0.05:3]
// Plaque thickness; auto-clamped to leave 0.4 mm of shell
text_backing_thickness = 0.6; // [0.2:0.05:3]
// Halo of plaque around the glyphs
text_backing_margin = 1.6; // [0:0.1:8]
// Glyphs punch through so the body colour reads as the letters
text_backing_punch = true;

/* [Advanced: Plating and preview] */

// Gap between parts on the plated_* layouts
plate_gap = 5.0; // [0:0.5:30]
// auto picks whichever arrangement has the smaller longest edge
plate_layout = "auto"; // [auto, rows_y, rows_x]
// Cartridges drawn per axis in assembly_preview
preview_cartridge_count = 3; // [0:1:20]
// Render realistic detailed cartridges with grooves, primer cups & colored hulls
preview_cartridge_detail = true;

/* [Hidden] */

// Deboss a QR code or logo into the bottom of the base
watermark_enable = true;
// Bottom art
watermark_art = "qr"; // [qr, svg, none]
// SVG path, relative to this file
watermark_svg_file = "digitalfront.svg";
// Logo height in mm; width follows the file's aspect
watermark_svg_size = 30.0; // [5:0.5:80]
// Artwork width/height, used to reserve layout space
watermark_svg_aspect = 1.0; // [0.2:0.05:5]
// Some exporters land the art Y-flipped
watermark_svg_flip_y = false;
// Manual nudge if your build lacks import(center=true)
watermark_svg_offset = [0, 0];
// URL encoded in the QR
watermark_qr_url = "https://tinyurl.com/yr83tyw5";
// Error correction: L 7%, M 15%, Q 25%, H 30%
watermark_qr_ecc = "M"; // [L, M, Q, H]
// QR patch size, square
watermark_qr_size = 36.3; // [8:0.1:80]
// Skip the watermark if scaling drops the QR below this
watermark_qr_min_size = 30.0; // [8:0.5:40]
// Maker text under the art
watermark_text = "SimplifyAndAddCoffee";
// Maker text cap height
watermark_text_size = 3.2; // [1:0.1:10]
// Gap between art and text
watermark_gap = 1.6; // [0:0.1:10]
// Deboss depth into the floor
watermark_depth = 0.4; // [0.2:0.05:2]
// Clear space kept inside the wall
watermark_margin = 2.0; // [0:0.5:10]

// ============================================================
//  SECTION 1: DERIVED VALUES
// ============================================================

_CART = cart_get(selected_cartridge_name);

// ── 1a. Cartridge ──
_pocket_clearance = cartridge_hole_clearance  + global_print_clearance;
_rim_clearance    = rim_counterbore_clearance + global_print_clearance;
_length_clearance = cartridge_hole_clearance  + global_print_clearance;

_cart_col   = cart_col(_CART);
_case_len   = cart_case_length(_CART);
_rim_t      = cart_is_rimmed(_CART) ? cart_rim_thickness(_CART) : 0;
_bullet_r   = cart_bullet_diameter(_CART) / 2;
_bullet_h   = _cart_col - _case_len;
_seat_depth = _bullet_r * 2;

// ── 1b. Nose profile ──
_rifle = cart_is_bottleneck(_CART) || _case_len >= 40;

function _nose_of(t) = t == "WC" ? "wc" : t == "SWC" ? "swc" : t == "FP" ? "fn" : t == "HP" ? (_rifle ? "hp_rifle" : "hp_pistol") : _rifle ? "rn_rifle" : "rn_pistol";

_nose = (bullet_profile == "auto") ? _nose_of(cart_bullet_nose(_CART)) : bullet_profile;
_nose_extra = [for (n = [["rn_pistol", include_rn_pistol], ["rn_rifle", include_rn_rifle], ["fn", include_fn], ["wc", include_wc], ["swc", include_swc], ["hp_pistol", include_hp_pistol], ["hp_rifle", include_hp_rifle]]) if (n[1]) n[0]];
_noses = concat([_nose], _nose_extra);

// ── 1c. Case profile (bottleneck) ──
_bottleneck = cart_is_bottleneck(_CART);
_neck_d = cart_neck_diameter(_CART);
_neck_l = cart_neck_length(_CART);
_shld_d = cart_shoulder_diameter(_CART);
_shld_a = cart_shoulder_angle(_CART);

_shld_axial = _bottleneck ? (_shld_d - _neck_d) / 2 / tan(_shld_a) : 0;
_body_l     = _bottleneck ? _case_len - _neck_l - _shld_axial : _case_len;
_neck_wall  = _bottleneck ? (_neck_d - cart_bullet_diameter(_CART)) / 2 : undef;

// ── 1d. Grid & Stripper Clip Layout ──
_hole_r      = cart_base_diameter(_CART) / 2 + _pocket_clearance;
_rim_r       = cart_is_rimmed(_CART) ? cart_rim_diameter(_CART) / 2 + _rim_clearance : _hole_r;
_governing_r = max(_hole_r, _rim_r);

_clip_active = (stripper_clip_mode != "none");
_square      = _clip_active || (packing_pattern == "square");

// Standard stripper clip dimensions: [clip_width, clip_thickness, flange_height, round_count]
function _sc_dim(preset, c_name) =
    (preset == "5.56mm NATO (10-rd)" || (preset == "auto" && (c_name == "5.56x45mm" || c_name == ".223 Remington")))
        ? [12.0, 2.8, 4.2, 10]
    : (preset == "7.62x39mm (10-rd)" || (preset == "auto" && c_name == "7.62x39mm"))
        ? [14.2, 3.2, 4.8, 10]
    : (preset == "7.62x51mm / .308 (5-rd)" || (preset == "auto" && (c_name == ".308 Winchester" || c_name == "7.62x51mm")))
        ? [14.5, 3.0, 4.5, 5]
    : (preset == ".30-06 (5-rd)" || (preset == "auto" && c_name == ".30-06 Springfield"))
        ? [14.5, 3.0, 4.5, 5]
    : (preset == "7.62x54mmR (5-rd)" || (preset == "auto" && c_name == "7.62x54mmR"))
        ? [17.5, 3.5, 5.0, 5]
    : (preset == "Custom")
        ? [stripper_clip_custom_width, stripper_clip_custom_thickness, 4.5, 10]
    : [12.0, 2.8, 4.2, 10];

_sc_spec = _sc_dim(stripper_clip_preset, cart_name(_CART)[0]);

// Always ensure inner wall thickness between widest points of cartridges (crucial for shotshells!)
_cell_insc_r = _governing_r + box_inner_wall_thickness / 2;
_cell_circ_r = _cell_insc_r / cos(30);

// Spacing on columns (X axis) for stripper clip access; rounds within a column sit at standard pitch
_col_pitch_x   = 2 * _cell_insc_r + (_clip_active ? stripper_clip_col_gap : 0);
_row_pitch_y   = _square ? (2 * _cell_insc_r + (_clip_active ? stripper_clip_row_clearance : 0)) : (1.5 * _cell_circ_r);
_row_stagger_x = (_square || box_rows < 2) ? 0 : _col_pitch_x / 2;
_grid_span_x   = (box_columns - 1) * _col_pitch_x + _row_stagger_x;
_grid_span_y   = (box_rows    - 1) * _row_pitch_y;
_num_rnds      = box_rows * box_columns;

// Extra spacing on first row to clear back wall for stripper clip guide tab
_clip_first_row_gap = _clip_active ? max(3.5, stripper_clip_row_clearance + 3.5) : 0;

// Overhead space for stored clips mode so lid closes over clips
_clip_overhead = (stripper_clip_mode == "stored_clips") ? (_sc_spec[1] + 1.2) : 0;

// ── 1e. Footprint ──
_halo_r    = _governing_r + cavity_side_clearance + box_outer_wall_thickness;
_corner_r  = _square ? min(box_corner_radius, box_outer_wall_thickness) : 0;
_box_width = _grid_span_x + 2 * _halo_r;
_box_depth = _grid_span_y + 2 * _halo_r + _clip_first_row_gap;

// ── 1f. End-to-end nesting (hex only) ──
function _nest_limit(dy) = 2 * _halo_r - sqrt(max(0, 4 * _halo_r * _halo_r - dy * dy));
_nest_depth = _square ? 0 : max(0, min(_row_stagger_x, _nest_limit(_row_pitch_y), _nest_limit(2 * _row_pitch_y)) - nest_clearance);
_nest_pitch = _box_width - _nest_depth;

// ── 1g. Height stack ──
function _snap(z) = layer_height <= 0 ? z : first_layer_height + ceil((z - first_layer_height) / layer_height - 1e-6) * layer_height;

_seam_z       = _snap(box_bottom_thickness + _cart_col * (1 - percent_cartridge_exposed / 100));
_pocket_depth = _seam_z - box_bottom_thickness;
_rim_z        = box_bottom_thickness + _cart_col + _length_clearance;
_ceiling_z    = _snap(_rim_z + cartridge_headroom + box_cavity_overhead_clearance + _clip_overhead);

_box_total_height = _ceiling_z + lid_panel_thickness;
_exposed_height   = _cart_col - _pocket_depth;
_lid_wall_height  = _ceiling_z - _seam_z - box_lid_clearance;
_shld_z_hi        = _rim_z - _body_l;

// ── 1h. Part split ──
_seam_x = _square ? box_outer_wall_thickness : max(_halo_r + box_outer_wall_thickness, box_outer_wall_thickness + _row_stagger_x);
_lid_travel   = _box_width * lid_open_fraction;
_rail_x_limit = _box_width - _seam_x;

_end_cap_len = _seam_x - lid_end_cap_gap;
_end_cap_on  = lid_end_cap && _end_cap_len >= 1.2;

// ── 1i. Rail and rail detents ──
_wall = box_outer_wall_thickness;

_skin_lid  = (lid_rail_style == "half") ? _wall - lid_rail_width - lid_rail_flare - lid_rail_clearance : (_wall - lid_rail_width) / 2 - lid_rail_flare - lid_rail_clearance;
_skin_base = (lid_rail_style == "half") ? lid_rail_width : _skin_lid;

_detent_r  = lid_detent_diameter / 2;
_flare_len = sqrt(lid_rail_flare * lid_rail_flare + lid_rail_height * lid_rail_height);
_detent_off = max(0, _detent_r - lid_detent_engagement);
_detent_u  = _wall - lid_rail_width - lid_rail_flare / 2 + _detent_off * lid_rail_height / _flare_len;
_detent_z  = _seam_z + lid_rail_height / 2 + _detent_off * lid_rail_flare / _flare_len;
_detent_x_closed = _seam_x + _wall + lid_detent_diameter;
_detent_x_open   = _detent_x_closed + _lid_travel;

_detent_x_list = (lid_detent_count == 2)
    ? [_detent_x_closed, _detent_x_closed + _lid_travel * 0.5, _detent_x_open]
    : [_detent_x_closed, _detent_x_open];

// ── 1j. Closure detent and rear interlocks ──
_cd_r = closure_detent_diameter / 2;
_cd_x = closure_detent_setback;
_cd_z = _ceiling_z + closure_detent_engagement - _cd_r;

function _cd_row(f) = 2 * round(min(max(f * (box_rows - 1), 0), 2 * floor((box_rows - 1) / 2)) / 2);
_cd_ys_raw = _square
    ? ((closure_detent_count == 1) ? [_box_depth / 2] : [_box_depth * 0.28, _box_depth * 0.72])
    : ((closure_detent_count == 1) ? [pocket_y(_cd_row(0.5))] : [pocket_y(_cd_row(0.25)), pocket_y(_cd_row(0.75))]);
_cd_ys = (len(_cd_ys_raw) == 2 && abs(_cd_ys_raw[0] - _cd_ys_raw[1]) < _cd_r) ? [_cd_ys_raw[0]] : _cd_ys_raw;
_cd_foot  = sqrt(max(0, pow(_cd_r, 2) - pow(max(0, _cd_r - closure_detent_engagement - box_lid_clearance), 2)));
_cd_proud = closure_detent_engagement + box_lid_clearance;

_el_z  = (_seam_z + lid_rail_height + _ceiling_z) / 2;
_el_ys = [_wall / 2 + 0.5, _box_depth - _wall / 2 - 0.5];

// ── 1k. Rail shoring ──
_shore_r = max(0, min(rail_shore_radius, lid_rail_height - rail_shore_land));

// ── 1l. Stacking ──
_lip_inset = box_outer_wall_thickness - stacking_lip_width;
_lip_lead_out = max(0, min(stacking_lip_lead_in, _lip_inset - stacking_lip_clearance - stacking_lip_outer_min));
_lip_lead_in  = stacking_lip_lead_in;

// ── 1m. Text and watermark ──
_label_t = abs(label_depth);
_cart_fn = $preview ? 16 : 48;

function _est_text_w(s, sz) = len(s) * sz * 0.62;

_wm_svg   = (watermark_art == "svg" && watermark_svg_file != "");
_wm_gfx_h = _wm_svg ? watermark_svg_size : watermark_qr_size;
_wm_gfx_w = _wm_svg ? watermark_svg_size * watermark_svg_aspect : watermark_qr_size;
_wm_art_w = max(_wm_gfx_w, _est_text_w(watermark_text, watermark_text_size));
_wm_art_h = _wm_gfx_h + watermark_gap + watermark_text_size;
_wm_fit_x = _box_width - 2 * (box_outer_wall_thickness + watermark_margin);
_wm_fit_y = _box_depth - 2 * (box_outer_wall_thickness + watermark_margin);
_wm_scale = min(1, _wm_fit_x / _wm_art_w, _wm_fit_y / _wm_art_h);
_wm_on = watermark_enable && watermark_art != "none" && (_wm_svg || (watermark_art == "qr" && _wm_scale * watermark_qr_size >= watermark_qr_min_size));

// ── 1n. Print Bed Sizing ──
_box_bed_x = _box_width;
_box_bed_y = _box_depth;
_box_bed_diag = sqrt(_box_width * _box_width + _box_depth * _box_depth);

_lid_bed_x = _box_width;
_lid_bed_y = _box_depth;
_lid_bed_diag = sqrt(_box_width * _box_width + _box_depth * _box_depth);

_pl_a_x = _box_width + plate_gap + _box_depth;
_pl_a_y = max(2 * _box_depth + plate_gap, _box_width);
_pl_b_x = max(2 * _box_width + plate_gap, _box_depth);
_pl_b_y = _box_depth + plate_gap + _box_width;
_pl_a = (plate_layout == "rows_y") ? true : (plate_layout == "rows_x") ? false : max(_pl_a_x, _pl_a_y) <= max(_pl_b_x, _pl_b_y);

// ── 1o. Container Database Lookup & Usable Envelope ──
_ctr_can = ammocan_get(container_preset, AMMOCAN_DB);
_ctr_use_base = (container_preset == "Custom" || is_undef(_ctr_can))
    ? [container_x, container_y, container_z]
    : can_interior(_ctr_can);

_ctr_can_tx = (container_preset == "Custom") ? container_trap_x : (is_undef(_ctr_can) ? 0 : can_trap_x_top(_ctr_can));
_ctr_can_ty = (container_preset == "Custom") ? container_trap_y : (is_undef(_ctr_can) ? 0 : can_trap_y_top(_ctr_can));
_ctr_wall   = is_undef(_ctr_can) ? container_wall : can_wall(_ctr_can);
_ctr_hinge  = is_undef(_ctr_can) ? "short_back" : can_hinge_edge(_ctr_can);

// Orientation envelope: 0=Upright, 1=On Side, 2=On End
_ctr_dims_orient = (container_orientation == 1)
    ? [_ctr_use_base[0], _ctr_use_base[2], _ctr_use_base[1]]
    : (container_orientation == 2)
    ? [_ctr_use_base[1], _ctr_use_base[2], _ctr_use_base[0]]
    : [_ctr_use_base[0], _ctr_use_base[1], _ctr_use_base[2]];

_ctr_ix = _ctr_dims_orient[0];
_ctr_iy = _ctr_dims_orient[1];
_ctr_iz = _ctr_dims_orient[2];

_ctr_x = _ctr_ix - 2 * container_gap;
_ctr_y = _ctr_iy - 2 * container_gap;
_ctr_z = (_ctr_iz > 0) ? _ctr_iz - container_gap : 0;

_ctr_levels = (_ctr_z > 0) ? floor(_ctr_z / _box_total_height) : 1;
_ctr_fits_z = (_ctr_levels >= 1);

function _can_layer_x(k) =
    let(tx = is_undef(_ctr_can_tx) ? 0 : _ctr_can_tx)
    (container_orientation != 0 || tx <= _ctr_use_base[0] || _ctr_iz <= 0)
    ? _ctr_x
    : _ctr_use_base[0] + (tx - _ctr_use_base[0]) * min(1, (k * _box_total_height) / _ctr_iz) - 2 * container_gap;

function _can_layer_y(k) =
    let(ty = is_undef(_ctr_can_ty) ? 0 : _ctr_can_ty)
    (container_orientation != 0 || ty <= _ctr_use_base[1] || _ctr_iz <= 0)
    ? _ctr_y
    : _ctr_use_base[1] + (ty - _ctr_use_base[1]) * min(1, (k * _box_total_height) / _ctr_iz) - 2 * container_gap;

// ── 1p. Packing Engine (Per-Layer & Multi-Orientation) ──
function _pk_fx(rot) = (rot == 0) ? _box_width : _box_depth;
function _pk_fy(rot) = (rot == 0) ? _box_depth : _box_width;
function _pk_px(rot) = (rot == 0) ? _box_width - _nest_depth + container_gap : _box_depth + container_gap;
function _pk_py(rot) = (rot == 0) ? _box_depth + container_gap : _box_width - _nest_depth + container_gap;

function _pk_n(L, first, pitch) = (L < first - 1e-6 || pitch <= 0) ? 0 : 1 + floor((L - first + 1e-6) / pitch);
function _pk_ux(n, rot) = (n < 1) ? 0 : _pk_fx(rot) + (n - 1) * _pk_px(rot);
function _pk_uy(n, rot) = (n < 1) ? 0 : _pk_fy(rot) + (n - 1) * _pk_py(rot);

function _pk_count(Lx, Ly, rot) = [_pk_n(Lx, _pk_fx(rot), _pk_px(rot)), _pk_n(Ly, _pk_fy(rot), _pk_py(rot))];

function _eval_layer_pack(Lx, Ly) =
    let(c0 = _pk_count(Lx, Ly, 0),
        c9 = _pk_count(Lx, Ly, 90),
        rot = (c9[0] * c9[1] > c0[0] * c0[1]) ? 90 : 0,
        alt = (rot == 0) ? 90 : 0,
        main = (rot == 0) ? c0 : c9,
        main_n = main[0] * main[1],
        mux = (main_n < 1) ? 0 : _pk_ux(main[0], rot),
        muy = (main_n < 1) ? 0 : _pk_uy(main[1], rot),
        ox = mux + (main_n < 1 ? 0 : container_gap),
        oy = muy + (main_n < 1 ? 0 : container_gap),
        rx = container_pack_remainder ? _pk_count(Lx - ox, Ly, alt) : [0, 0],
        ry = container_pack_remainder ? _pk_count(Lx, Ly - oy, alt) : [0, 0],
        nrx = rx[0] * rx[1],
        nry = ry[0] * ry[1],
        rside = (nrx < 1 && nry < 1) ? "none" : (nrx >= nry ? "x" : "y"),
        rem = (rside == "x") ? rx : ((rside == "y") ? ry : [0, 0]),
        total_boxes = main_n + rem[0] * rem[1])
    [total_boxes, rot, main[0], main[1], rem[0], rem[1], rside];

_pk_layer0 = _ctr_fits_z ? _eval_layer_pack(_can_layer_x(0), _can_layer_y(0)) : [0, 0, 0, 0, 0, 0, "none"];
_pk_rot    = _pk_layer0[1];
_pk_alt    = (_pk_rot == 0) ? 90 : 0;
_pk_main   = [_pk_layer0[2], _pk_layer0[3]];
_pk_rem    = [_pk_layer0[4], _pk_layer0[5]];
_pk_rem_side = _pk_layer0[6];

_pk_layer_counts = _ctr_fits_z ? [for (k = [0 : _ctr_levels - 1]) _eval_layer_pack(_can_layer_x(k), _can_layer_y(k))[0]] : [0];
function _sum_vec(v, i = 0) = i >= len(v) ? 0 : v[i] + _sum_vec(v, i + 1);
_pk_boxes  = _ctr_fits_z ? _sum_vec(_pk_layer_counts) : 0;
_pk_rounds = _pk_boxes * _num_rnds;

function _pk_grid(nx, ny, ox, oy, rot, cbase) =
    (nx < 1 || ny < 1) ? []
    : [for (i = [0 : nx - 1], j = [0 : ny - 1])
         [ox + i * _pk_px(rot), oy + j * _pk_py(rot), rot, (cbase + i + j) % 3]];

function _layer_placements(k) =
    let(info = _eval_layer_pack(_can_layer_x(k), _can_layer_y(k)),
        rot = info[1], alt = (rot == 0) ? 90 : 0,
        mn = [info[2], info[3]],
        mux = (mn[0]*mn[1] < 1) ? 0 : _pk_ux(mn[0], rot),
        muy = (mn[0]*mn[1] < 1) ? 0 : _pk_uy(mn[1], rot),
        ox = mux + (mn[0]*mn[1] < 1 ? 0 : container_gap),
        oy = muy + (mn[0]*mn[1] < 1 ? 0 : container_gap),
        rm = [info[4], info[5]],
        rs = info[6])
    concat(
        _pk_grid(mn[0], mn[1], 0, 0, rot, 0),
        (rs == "x") ? _pk_grid(rm[0], rm[1], ox, 0, alt, mn[0])
        : (rs == "y") ? _pk_grid(rm[0], rm[1], 0, oy, alt, mn[1])
        : []);

_pk_palette = ["#B4694A", "#D9C38B", "#6E8CA0"];

function _ctr_best(v, i = 0, b = undef) =
    i >= len(v) ? b : _ctr_best(v, i + 1, (is_undef(b) || v[i][0] > b[0]) ? v[i] : b);

function _eval_orient_as_built(orient_idx) =
    let(base = _ctr_use_base,
        dims = (orient_idx == 1) ? [base[0], base[2], base[1]]
             : (orient_idx == 2) ? [base[1], base[2], base[0]]
             : [base[0], base[1], base[2]],
        Lx = dims[0] - 2 * container_gap,
        Ly = dims[1] - 2 * container_gap,
        Lz = (dims[2] > 0) ? dims[2] - container_gap : 0,
        lvls = (Lz > 0) ? floor(Lz / _box_total_height) : 0)
    (lvls < 1 || Lx <= 0 || Ly <= 0) ? [0, 0, lvls]
    : let(p = _eval_layer_pack(Lx, Ly),
          b_per_lvl = p[0],
          tot_b = b_per_lvl * lvls)
      [tot_b, tot_b * _num_rnds, lvls];

// ── 1q. Multi-Orientation Evaluation for Summary Leaderboard ──
// Dynamic row/col pitch for Hex vs Square search
function _dyn_row_pitch(pat) =
    (pat == "hex") ? (1.5 * (_cell_insc_r / cos(30))) : (2 * _cell_insc_r);
function _dyn_nest_depth(pat) =
    (pat == "hex") ? _nest_depth : 0;
function _dyn_halo_r() = _halo_r;

function _dyn_bw(c, r, pat) = (c - 1) * (2 * _cell_insc_r) + ((pat == "hex" && r >= 2) ? _cell_insc_r : 0) + 2 * _halo_r;
function _dyn_bd(r, pat)    = (r - 1) * _dyn_row_pitch(pat) + 2 * _halo_r;

function _dyn_share_run(L, n, pat)   = (L - (n - 1) * container_gap + (n - 1) * _dyn_nest_depth(pat)) / n;
function _dyn_share_cross(L, m, pat) = (L - (m - 1) * container_gap) / m;

function _dyn_rows(d, pat) =
    let(max_r = min(container_max_rows, 40))
    (d < 2 * _halo_r) ? 0 : min(max_r, floor((d - 2 * _halo_r) / _dyn_row_pitch(pat)) + 1);

function _dyn_cols(w, r, pat) =
    let(max_c = min(container_max_columns, 40),
        s = (pat == "hex" && r >= 2) ? _cell_insc_r : 0)
    (w < 2 * _halo_r + s) ? 0 : min(max_c, floor((w - s - 2 * _halo_r) / (2 * _cell_insc_r)) + 1);

function _dyn_eval_tuple(orient_idx, orient_name, pat, o, nx, ny) =
    let(base = _ctr_use_base,
        dims = (orient_idx == 1) ? [base[0], base[2], base[1]]
             : (orient_idx == 2) ? [base[1], base[2], base[0]]
             : [base[0], base[1], base[2]],
        Lx = dims[0] - 2 * container_gap,
        Ly = dims[1] - 2 * container_gap,
        Lz = (dims[2] > 0) ? dims[2] - container_gap : 0,
        lvls = (Lz > 0) ? floor(Lz / _box_total_height) : 0)
    (lvls < 1 || Lx <= 0 || Ly <= 0) ? undef
    : let(n_run   = (o == 0) ? nx : ny,
          L_run   = (o == 0) ? Lx : Ly,
          n_cross = (o == 0) ? ny : nx,
          L_cross = (o == 0) ? Ly : Lx,
          r  = _dyn_rows(_dyn_share_cross(L_cross, n_cross, pat), pat),
          c  = _dyn_cols(_dyn_share_run(L_run, n_run, pat), r, pat),
          rds_per_box = c * r,
          tot_rds = nx * ny * lvls * rds_per_box)
      (r >= 1 && c >= 1 && tot_rds > 0 && (container_max_rounds_per_box <= 0 || rds_per_box <= container_max_rounds_per_box))
      ? [tot_rds, orient_name, c, r, nx, ny, lvls, pat, rds_per_box, o, orient_idx]
      : undef;

_orient_specs = [ [0, "upright"], [1, "side stack"], [2, "end stack"] ];
_pattern_specs = [ "hex", "square" ];

_fit_all_raw = [
    for (os = _orient_specs, pat = _pattern_specs, o = [0, 1], nx = [1 : container_run_boxes], ny = [1 : container_cross_boxes])
        let(e = _dyn_eval_tuple(os[0], os[1], pat, o, nx, ny))
        if (!is_undef(e)) e
];

function _sort_fit(v) =
    len(v) <= 1 ? v :
    let(pivot = v[0],
        greater = [for (i = [1 : len(v) - 1]) if (v[i][0] > pivot[0]) v[i]],
        equal   = [for (i = [1 : len(v) - 1]) if (v[i][0] == pivot[0]) v[i]],
        lesser  = [for (i = [1 : len(v) - 1]) if (v[i][0] < pivot[0]) v[i]])
    concat(_sort_fit(greater), [pivot], equal, _sort_fit(lesser));

function _dedup_fit(v, i = 0, acc = []) =
    i >= len(v) ? acc :
    let(cur = v[i],
        exists = [for (x = acc) if (x[0] == cur[0] && x[1] == cur[1] && x[2] == cur[2] && x[3] == cur[3] && x[4] == cur[4] && x[5] == cur[5] && x[6] == cur[6] && x[7] == cur[7]) x])
    _dedup_fit(v, i + 1, len(exists) > 0 ? acc : concat(acc, [cur]));

_fit_ranked = _dedup_fit(_sort_fit(_fit_all_raw));

function _best_fit_for_orient(orient_idx) =
    let(matches = [for (f = _fit_ranked) if (f[10] == orient_idx) f])
    len(matches) > 0 ? matches[0] : undef;


// ============================================================
//  SECTION 2: CHECKS AND DIAGNOSTICS
// ============================================================

module _warn(ok, msg) {
    if (!ok) {
        if (strict_checks) assert(false, str("STRICT: ", msg));
        else echo(str("WARNING: ", msg));
    }
}

// ── Fatal ──
assert(!is_undef(_CART), str("

  !! CARTRIDGE NOT FOUND: '", selected_cartridge_name, "'
  Must match name[0] in cartridge_db.scad.
"));
assert(percent_cartridge_exposed > 0 && percent_cartridge_exposed < 100, "percent_cartridge_exposed must be 0-100 (exclusive).");
assert(_seam_z > box_bottom_thickness, "Pocket depth <= 0 — reduce percent_cartridge_exposed.");
assert(!_bottleneck || _body_l > 0.5, str("Bottleneck geometry does not close: neck (", _neck_l, ") + shoulder cone (", _shld_axial, ") >= case length (", _case_len, "). The case polygon would self-intersect."));

// ── Height stack ──
_is_shotshell = (cart_headspace_type(_CART) == "rimmed" && cart_bullet_nose(_CART) == "FP" && _case_len == _cart_col && _bullet_r > 5);
_warn(_is_shotshell || _bullet_h > 0.5, str("Exposed bullet length is ", _bullet_h, " mm — check col vs case_length in the DB."));
_warn(_pocket_depth < _cart_col + _length_clearance - _rim_t, str("Rim buried in pocket block (depth ", _pocket_depth, " vs rim seat ", _cart_col + _length_clearance - _rim_t, ")."));
_warn(_lid_wall_height > lid_rail_height + lid_rail_clearance, str("Lid wall (", _lid_wall_height, ") shorter than rail (", lid_rail_height + lid_rail_clearance, ") — groove will breach the ceiling."));

// ── Rail joint ──
_warn(lid_rail_flare > 0, "lid_rail_flare = 0: the lid will lift straight off.");
_warn(min(_skin_lid, _skin_base) >= lid_rail_skin, str("Joint leaves only ", min(_skin_lid, _skin_base), " mm (want ", lid_rail_skin, "). lid skin=", _skin_lid, " base tongue=", _skin_base, "."));
_warn(lid_rail_style != "half" || atan(lid_rail_flare / lid_rail_height) <= 45, str("Tongue overhang ", atan(lid_rail_flare / lid_rail_height), " deg from vertical."));

// ── Summary ──
echo("════════════════════════════════════════");
echo("Cartridge:", cart_name(_CART), " Base dia:", cart_base_diameter(_CART), " Rim dia:", _rim_r * 2, " Case:", _case_len, " COL:", _cart_col);
if (_clip_active) echo("Stripper clip mode:", stripper_clip_mode, " Preset:", stripper_clip_preset, " Col gap:", stripper_clip_col_gap);
echo("Packing:", packing_pattern, box_columns, "x", box_rows, "=", _num_rnds, " Pitch X:", _col_pitch_x, " Y:", _row_pitch_y, " stagger:", _row_stagger_x);
echo("Box WxDxH:", _box_width, "x", _box_depth, "x", _box_total_height, " Halo r:", _halo_r);
echo("Seam z:", _seam_z, "(", _seam_z / layer_height, "layers)  Ceiling z:", _ceiling_z, " Lid wall h:", _lid_wall_height, " Exposed:", _exposed_height);
echo("Rail:", lid_rail_style, " lid skin:", _skin_lid, " base tongue:", _skin_base, " detents:", len(_detent_x_list), " pre-tension bow:", lid_flex_pretension, "mm");
if (locking_latch_enable) echo("Active locking latch: dovetail slider width", locking_latch_width, "travel", locking_latch_travel);
if (rail_end_interlock_enable) echo("Horizontal anti-lift interlock: forward (+X) pin dia", rail_end_interlock_diameter, "len", rail_end_interlock_length);
if (rear_interlock_enable) echo("Horizontal anti-lift interlock: rear (-X) pin dia", rear_interlock_diameter, "len", rear_interlock_length);
echo("──────────────── PRINT BED REQUIRED ────────────────");
echo(str("  BOX BODY only:  ", _box_bed_x, " x ", _box_bed_y, " mm  (diagonal: ", round(_box_bed_diag * 10) / 10, " mm)"));
echo(str("  LID only:       ", _lid_bed_x, " x ", _lid_bed_y, " mm  (diagonal: ", round(_lid_bed_diag * 10) / 10, " mm)"));
echo(str("  Plated combined (", _pl_a ? "rows_y" : "rows_x", "): ", _pl_a ? _pl_a_x : _pl_b_x, " x ", _pl_a ? _pl_a_y : _pl_b_y, " mm"));
echo("════════════════════════════════════════");

if (container_check) {
    echo(str("──────── Container: ", container_preset, " (", can_orientation_name(container_orientation), ") ────────"));
    echo(str("  Interior envelope: ", _ctr_ix, " x ", _ctr_iy, " x ", _ctr_iz, " mm  (usable: ", _ctr_x, " x ", _ctr_y, " x ", _ctr_z, " mm)"));
    if (can_is_trapezoidal(_ctr_can)) {
        echo(str("  Trapezoidal drafted can: top expands to ", _ctr_can_tx, " x ", _ctr_can_ty, " mm"));
    }
    echo(str("  AS BUILT CONFIGURATION: ", _pk_boxes, " boxes (", box_columns, "x", box_rows, " pockets each = ", _num_rnds, " rds/box), ", _pk_rounds, " rounds total across ", _ctr_levels, " level(s)."));
    
    echo("────── TOP AMMO CAN FITMENT LEADERBOARD (by capacity) ──────");
    max_rank_idx = min(container_top_results_count - 1, len(_fit_ranked) - 1);
    if (max_rank_idx >= 0) for (idx = [0 : max_rank_idx]) {
        res = _fit_ranked[idx];
        // Format: <total_rounds> = <orientation> <nx>x<ny>x<levels> <pattern> boxes (<cols>x<rows> pockets = <rds_per_box> rds/box)
        echo(str("  ", res[0], " rds = ", res[1], " ", res[4], "x", res[5], "x", res[6], " ", res[7], " boxes (", res[2], "x", res[3], " pockets = ", res[8], " rds/box)"));
    }
    echo("────────────────────────────────────────────────────────────");
}


// ============================================================
//  SECTION 3: PURE FUNCTIONS
// ============================================================

function pocket_x(col, row) = _halo_r + col * _col_pitch_x + ((row % 2 == 1) ? _row_stagger_x : 0);
function pocket_y(row) = _halo_r + _clip_first_row_gap + row * _row_pitch_y;
function _label_lines(v) = is_string(v) ? [v] : v;
function _sum(v, i = 0, e = undef) = let (n = is_undef(e) ? len(v) : e) i >= n ? 0 : v[i] + _sum(v, i + 1, n);
function _cart_label_lines() = concat(_label_lines(cart_name(_CART)), label_show_count ? [str(_num_rnds, label_count_suffix)] : []);
function _face_size(face) = (face == "lid_top") ? label_size_lid : label_size_side;
function _face_avail(face) = (face == "lid_top") ? lid_panel_thickness : box_outer_wall_thickness;
function _tb_t(face) = min(text_backing_thickness, _face_avail(face) - text_backing_inset - 0.4);

function _stag_of(rows) = (_square || rows < 2) ? 0 : _col_pitch_x / 2;
function _bw_of(cols, rows) = (cols - 1) * _col_pitch_x + _stag_of(rows) + 2 * _halo_r;
function _bd_of(rows) = (rows - 1) * _row_pitch_y + 2 * _halo_r + _clip_first_row_gap;


// ============================================================
//  SECTION 4: CARTRIDGE GEOMETRY & DETAILED RENDERING
// ============================================================

module _ogive(r, h, k) {
    nose = min(r * k, h);
    if (h > nose) cylinder(r = r, h = h - nose, $fn = _cart_fn);
    translate([0, 0, h - nose]) intersection() {
        scale([1, 1, nose / r]) sphere(r = r, $fn = _cart_fn);
        cylinder(r = r, h = nose, $fn = _cart_fn);
    }
}

module _ogive_flat(r, h, k, over) {
    intersection() {
        _ogive(r, h + over, k);
        cylinder(r = r, h = h, $fn = _cart_fn);
    }
}

module _nose_swc(r, h) {
    f = h * 0.35;
    cylinder(r = r, h = f, $fn = _cart_fn);
    translate([0, 0, f]) cylinder(r1 = r * 0.88, r2 = r * 0.55, h = h - f, $fn = _cart_fn);
}

module _nose_hp(r, h, k, cavity) {
    cav = min(h * 0.3, r);
    difference() {
        _ogive_flat(r, h, k, r * 0.3);
        if (cavity) translate([0, 0, h - cav]) cylinder(r1 = r * 0.12, r2 = r * 0.5, h = cav + 0.01, $fn = _cart_fn);
    }
}

module _bullet_shape(r, h, type, seat, cavity = false) {
    if (seat > 0) translate([0, 0, -seat]) cylinder(r = r, h = seat, $fn = _cart_fn);
    if      (type == "wc")        cylinder(r = r, h = h, $fn = _cart_fn);
    else if (type == "swc")       _nose_swc(r, h);
    else if (type == "fn")        _ogive_flat(r, h, 2, r * 0.25);
    else if (type == "rn_pistol") _ogive(r, h, 1.5);
    else if (type == "rn_rifle")  _ogive(r, h, 4);
    else if (type == "hp_pistol") _nose_hp(r, h, 1.5, cavity);
    else if (type == "hp_rifle")  _nose_hp(r, h, 4, cavity);
    else assert(false, str("Unknown bullet_profile: '", type, "'"));
}

module _cartridge_bullets(r, h, seat, cavity = false) {
    for (t = _noses) _bullet_shape(r, h, t, seat, cavity);
}

function _case_profile(rc = 0, rc_rim = 0, rc_neck = 0, zc = 0, taper = false) =
    let(
        rimmed = cart_is_rimmed(_CART),
        rim_r  = rimmed ? cart_rim_diameter(_CART) / 2 + rc_rim : 0,
        rim_t  = rimmed ? cart_rim_thickness(_CART) + zc : 0,
        base_r = cart_base_diameter(_CART) / 2 + rc,
        len    = _case_len + zc,
        tap    = taper ? tan(cart_body_taper(_CART)) : 0,
        head   = rimmed ? [[rim_r, -rim_t], [rim_r, 0]] : [],
        body   = _bottleneck
            ? [[base_r, 0], [base_r - tap * _body_l, _body_l], [_shld_d / 2 + rc_neck, _body_l], [_neck_d / 2 + rc_neck, _body_l + _shld_axial], [_neck_d / 2 + rc_neck, len]]
            : [[base_r, 0], [base_r - tap * len, len]]
    ) concat(head, body);

function _sfxmax(p, i) = i >= len(p) ? 0 : max(p[i][0], _sfxmax(p, i + 1));
function _sweep(p, seed) = [for (i = [0 : len(p) - 1]) [max(seed, _sfxmax(p, i)), p[i][1]]];

module _revolve(pts) {
    rotate_extrude($fn = _cart_fn) polygon(concat([[0, pts[0][1]]], pts, [[0, pts[len(pts) - 1][1]]]));
}

module case_solid(rc = 0, rc_rim = 0, rc_neck = 0, zc = 0, taper = false, swept = false) {
    p = _case_profile(rc, rc_rim, rc_neck, zc, taper);
    _revolve(swept ? _sweep(p, _bullet_r + rc) : p);
}

module case_solid_straight(rc = 0, rc_rim = 0, zc = 0) {
    base_r = cart_base_diameter(_CART) / 2 + rc;
    if (cart_is_rimmed(_CART)) translate([0, 0, -(cart_rim_thickness(_CART) + zc)]) cylinder(r = max(cart_rim_diameter(_CART) / 2 + rc_rim, base_r), h = cart_rim_thickness(_CART) + zc, $fn = _cart_fn);
    cylinder(r = base_r, h = _case_len + zc, $fn = _cart_fn);
}

// Fixed bullet pocket geometry: bullet receives neck clearance so no step narrowing occurs
module cartridge_solid(clearance = 0, rim_clr = 0, len_clr = 0, profiled = true, swept = false) {
    neck_rc = clearance + ((profiled && _bottleneck) ? neck_extra_clearance : 0);
    if (profiled) case_solid(clearance, rim_clr, neck_rc, len_clr, !swept, swept);
    else          case_solid_straight(clearance, rim_clr, len_clr);
    translate([0, 0, _case_len + len_clr]) _cartridge_bullets(_bullet_r + neck_rc, _bullet_h, _seat_depth + clearance);
}

function _mat_color(c, default_c) =
    (c == "Brass" || c == "brass")   ? "#D4AF37" :
    (c == "Copper" || c == "copper") ? "#B87333" :
    (c == "Silver" || c == "silver") ? "#C0C4C8" :
    (c == "Black" || c == "black")   ? "#2A2A2A" :
    (c == "Lead" || c == "lead")     ? "#708090" : default_c;

// Realistic full-detail cartridge render for preview
module cartridge_detailed_render() {
    is_rimmed_cart = cart_is_rimmed(_CART);
    htype = cart_headspace_type(_CART);
    
    c_case   = _mat_color(cart_case_color_eff(_CART), "#D4AF37");
    c_bullet = _mat_color(cart_bullet_color_eff(_CART), "#B87333");
    c_primer = (c_case == "#C0C4C8") ? "#D4AF37" : "#C0C4C8";
    
    if (_is_shotshell) {
        brass_h = min(20, _case_len * 0.3);
        color("#D4AF37") {
            difference() {
                translate([0, 0, -_rim_t]) cylinder(r = _rim_r, h = _rim_t, $fn = _cart_fn);
                translate([0, 0, -_rim_t - 0.01]) cylinder(d = 6.2, h = 1.0, $fn = 24);
            }
            cylinder(r = cart_base_diameter(_CART) / 2, h = brass_h, $fn = _cart_fn);
        }
        color(c_primer) translate([0, 0, -_rim_t - 0.005]) cylinder(d = 6.0, h = 0.9, $fn = 24);
        
        hull_col = (_bullet_r > 9) ? "#B22222" : (_bullet_r > 8) ? "#4B0082" : (_bullet_r > 7) ? "#FFD700" : "#2E8B57";
        color(hull_col) translate([0, 0, brass_h]) {
            cylinder(r = cart_base_diameter(_CART) / 2 * 0.98, h = _case_len - brass_h, $fn = _cart_fn);
            translate([0, 0, _case_len - brass_h - 0.01])
                cylinder(r1 = cart_base_diameter(_CART) / 2 * 0.98, r2 = cart_base_diameter(_CART) / 2 * 0.85, h = 1.5, $fn = _cart_fn);
        }
    } else {
        color(c_case) difference() {
            union() {
                case_solid(taper = true);
                if (htype == "belted") {
                    translate([0, 0, 3.0]) cylinder(r = cart_rim_diameter(_CART)/2, h = 3.0, $fn = _cart_fn);
                }
            }
            if (!is_rimmed_cart || htype == "rebated") {
                eg_z = cart_eg_z_eff(_CART);
                eg_w = is_undef(cart_eg_width(_CART)) ? 1.2 : cart_eg_width(_CART);
                eg_dep = is_undef(cart_eg_depth(_CART)) ? 0.8 : cart_eg_depth(_CART);
                translate([0, 0, eg_z]) difference() {
                    cylinder(r = cart_base_diameter(_CART)/2 + 0.1, h = eg_w, $fn = _cart_fn);
                    cylinder(r = cart_base_diameter(_CART)/2 - eg_dep, h = eg_w + 0.02, $fn = _cart_fn);
                }
            }
            if (htype != "rimfire") {
                pd = cart_primer_d_eff(_CART);
                pdep = cart_primer_dep(_CART);
                translate([0, 0, -_rim_t - 0.01]) cylinder(d = pd, h = pdep + 0.01, $fn = 24);
            }
        }
        if (htype != "rimfire") {
            pd = cart_primer_d_eff(_CART);
            pdep = cart_primer_dep(_CART);
            color(c_primer) translate([0, 0, -_rim_t]) cylinder(d = pd - 0.05, h = pdep, $fn = 24);
        }
        color(c_bullet) translate([0, 0, _case_len]) {
            _bullet_shape(_bullet_r, _bullet_h, _nose, _seat_depth, true);
        }
    }
}

module cartridge_silhouette() {
    if (preview_cartridge_detail) cartridge_detailed_render();
    else {
        color("Goldenrod") case_solid(taper = true);
        color(_bottleneck ? "#B87333" : "#888888") translate([0, 0, _case_len]) _cartridge_bullets(_bullet_r, _bullet_h, _seat_depth, true);
    }
}


// ============================================================
//  SECTION 5: POCKETS
// ============================================================

module cartridge_pocket() {
    rotate([180, 0, 0]) translate([0, 0, -(_cart_col + _length_clearance)]) {
        cartridge_solid(_pocket_clearance, _rim_clearance, _length_clearance, pocket_case_profile == "profiled", true);
        if (bullet_tip_relief_depth > 0) {
            tip_d = max(bullet_tip_relief_dia, _bullet_r * 0.7);
            translate([0, 0, _cart_col + _length_clearance - bullet_tip_relief_depth])
                cylinder(d = tip_d, h = bullet_tip_relief_depth + 0.1, $fn = _cart_fn);
        }
    }
}

module pocket_array() {
    for (row = [0 : box_rows - 1], col = [0 : box_columns - 1])
        translate([pocket_x(col, row), pocket_y(row), box_bottom_thickness]) cartridge_pocket();
}


// ============================================================
//  SECTION 6: 2D FOOTPRINT PROFILES
// ============================================================

module profile_outer_gen(cols, rows) {
    W = _bw_of(cols, rows);
    D = _bd_of(rows);
    s = _stag_of(rows);
    if (_square) translate([_corner_r, _corner_r]) offset(r = _corner_r) square([W - 2 * _corner_r, D - 2 * _corner_r]);
    else {
        for (row = [0 : rows - 1]) hull() for (col = [0, cols - 1])
            translate([_halo_r + col * _col_pitch_x + ((row % 2 == 1) ? s : 0), _halo_r + row * _row_pitch_y]) circle(r = _halo_r);
        if ((cols - 1) * _col_pitch_x + s > 0) translate([_halo_r, 0]) square([(cols - 1) * _col_pitch_x + s, D]);
    }
}

module profile_outer_2d() { profile_outer_gen(box_columns, box_rows); }

module profile_cavity_2d() { offset(r = -box_outer_wall_thickness) profile_outer_2d(); }

module profile_lip_2d(inset, width) {
    difference() {
        offset(delta = -inset) profile_outer_2d();
        offset(delta = -(inset + width)) profile_outer_2d();
    }
}


// ============================================================
//  SECTION 7: SHELL, SPLIT AND CLOSURE
// ============================================================

module cavity_solid(h) { linear_extrude(h) profile_cavity_2d(); }

module pocket_block() { cavity_solid(_seam_z); }

module box_shell_monolithic() {
    difference() {
        linear_extrude(_box_total_height) profile_outer_2d();
        translate([0, 0, box_bottom_thickness]) cavity_solid(_ceiling_z - box_bottom_thickness);
    }
}

module split_base_keep() {
    translate([-1, -1, -1]) cube([_box_width + 2, _box_depth + 2, _seam_z + 1]);
    translate([-1, -1, _seam_z]) cube([_seam_x + 1, _box_depth + 2, _ceiling_z - _seam_z - box_lid_clearance]);
}

module split_lid_keep() {
    translate([_seam_x + box_lid_clearance, -1, _seam_z + box_lid_clearance]) cube([_box_width - _seam_x + 1, _box_depth + 2, _ceiling_z - _seam_z - box_lid_clearance + 1]);
    translate([-1, -1, _ceiling_z]) cube([_box_width + 2, _box_depth + 2, _box_total_height - _ceiling_z + 1]);
}

module _xz_bar(pts) {
    translate([0, _box_depth + 1, 0]) rotate([90, 0, 0]) linear_extrude(_box_depth + 2) polygon(pts);
}

module _wall_ring_prism() {
    translate([0, 0, -1]) linear_extrude(_box_total_height + 2) difference() { profile_outer_2d(); profile_cavity_2d(); }
}

module base_closure_chamfer() {
    c = closure_chamfer;
    zt = _ceiling_z - box_lid_clearance;
    if (c > 0) _xz_bar([[_seam_x + 0.01, zt + 0.01], [_seam_x + 0.01, zt - c], [_seam_x - c, zt + 0.01]]);
}

module _panel_edge_chamfer() {
    c = closure_chamfer;
    n = max(1, closure_chamfer_steps);
    s = c / n;
    intersection() {
        union() for (i = [0 : n - 1]) {
            k = 1 - i / n;
            translate([0, 0, _ceiling_z + i * s - (i == 0 ? 0.02 : 0)])
                linear_extrude(s + 0.01 + (i == 0 ? 0.02 : 0))
                    difference() { offset(delta = 0.01) profile_outer_2d(); offset(delta = -c * k) profile_outer_2d(); }
        }
        translate([-1, -1, _ceiling_z - 1]) cube([_seam_x + 1, _box_depth + 2, c + 2]);
    }
}

module lid_closure_chamfer() {
    c  = closure_chamfer;
    xw = _seam_x + box_lid_clearance;
    zb = _seam_z + box_lid_clearance;
    if (c > 0) {
        _panel_edge_chamfer();
        _xz_bar([[xw - 0.01, zb + 0.01], [xw + c, zb + 0.01], [xw - 0.01, zb - c]]);
    }
}

// 45° Printable Horizontal Anti-Lift Pin
// Flat base resting at z=0, 45° gable roof at the top, and 45° lead-in wedge nose.
// Completely self-supporting in FDM without supports.
// Conical horizontal anti-lift pin for printable self-centering engagement
module _conical_interlock_pin(L, r_base, r_tip = 0.4) {
    rotate([0, 90, 0])
        cylinder(r1 = r_base, r2 = max(0.1, r_tip), h = L, $fn = 24);
}

module closure_detents() {
    if (closure_detent_enable) intersection() {
        for (y = _cd_ys) translate([_cd_x, y, _cd_z]) sphere(r = _cd_r, $fn = 24);
        _wall_ring_prism();
    }
}

// Rear horizontal anti-lift conical studs engaging sockets in lid
// Rear horizontal anti-lift conical studs on box wall placed up HIGH ABOVE THE RAIL
module rear_interlocks(grow = 0) {
    if (rear_interlock_enable) {
        zc = (_seam_z + lid_rail_height + _ceiling_z) / 2;
        rb = min(rear_interlock_diameter / 2, (_ceiling_z - (_seam_z + lid_rail_height)) * 0.35) + grow;
        rt = max(0.15, (rb - grow) * 0.25 + grow);
        L  = rear_interlock_length;
        for (y = _el_ys) translate([_seam_x - 0.01, y, zc]) {
            _conical_interlock_pin(L, rb, rt);
        }
    }
}

// ── Captive Sliding Dovetail Latch on Lid Sidewalls ──
// Placed safely BEHIND first rail detent to prevent any interference
_detent_x_first = _seam_x + _wall + lid_detent_diameter;
_latch_x        = _detent_x_first + lid_detent_diameter / 2 + locking_latch_width / 2 + 3.0;

// Safe depth constrained by outer wall skin past the rail groove (never breaches rail)
_latch_t_max    = max(0.4, _skin_lid - 0.35);
_latch_t        = min(1.0, _latch_t_max);

_latch_w        = locking_latch_width;
_latch_ang      = locking_latch_angle;
_latch_h        = max(5.0, (_ceiling_z - _seam_z - box_lid_clearance) - 1.2);
_latch_sh_w     = 1.0; // Captive shoulder tab width on each side
_latch_sh_h     = max(2.0, _latch_h * 0.35); // Shoulder tab height near top

function _dovetail_poly(w, t, ang, grow = 0) =
    let(w_out = w + 2 * grow,
        w_in  = w_out + 2 * (t + grow) * tan(ang),
        tt    = t + grow)
    [ [-w_out / 2, -grow], [w_out / 2, -grow], [w_in / 2, tt], [-w_in / 2, tt] ];

// Cutout track in lid sidewalls with internal travel stops (retains captive slider)
module locking_latch_track(grow = 0) {
    if (locking_latch_enable) {
        c_poly = _dovetail_poly(_latch_w, _latch_t, _latch_ang, grow);
        c_sh_poly = _dovetail_poly(_latch_w + 2 * _latch_sh_w, _latch_t, _latch_ang, grow);
        
        z_start = _seam_z + box_lid_clearance - locking_latch_travel - 0.1;
        z_len = _latch_h + locking_latch_travel + 0.1;
        
        // Stop ledge height: limits downward travel so slider cannot drop out
        z_stop = _seam_z + box_lid_clearance + (_latch_h - _latch_sh_h) - locking_latch_travel;
        z_sh_len = (_seam_z + box_lid_clearance + _latch_h) - z_stop;
        
        // Detents dimples in lid track:
        // Upper dimple at UP/open position, lower dimple at DOWN/locked position
        dz_open = _seam_z + box_lid_clearance + _latch_h * 0.5;
        dz_lock = dz_open - locking_latch_travel;
        
        for (side = [0, 1]) {
            y_tr = (side == 0) ? 0 : _box_depth;
            m_vec = (side == 0) ? [1, 1, 1] : [1, -1, 1];
            
            translate([_latch_x, y_tr, 0]) scale(m_vec) {
                // Main sliding channel
                translate([0, 0, z_start])
                    linear_extrude(z_len) polygon(c_poly);
                // Upper widened shoulder track (stops at z_stop ledge)
                translate([0, 0, z_stop])
                    linear_extrude(z_sh_len + 0.1) polygon(c_sh_poly);
                // Open and closed position detent dimples on side walls
                for (dz = [dz_open, dz_lock])
                    for (sx = [-_latch_w / 2, _latch_w / 2])
                        translate([sx, _latch_t * 0.5, dz])
                            sphere(r = 0.45 + grow, $fn = 16);
            }
        }
    }
}

// Cutout notch in box body sidewalls (engages slider when lowered in closed position)
module locking_latch_recess(grow = 0) {
    if (locking_latch_enable) {
        c_poly = _dovetail_poly(_latch_w, _latch_t, _latch_ang, grow + 0.06);
        z_start = _seam_z - locking_latch_travel - 0.2;
        z_len = locking_latch_travel + 0.3;
        for (side = [0, 1]) {
            y_tr = (side == 0) ? 0 : _box_depth;
            m_vec = (side == 0) ? [1, 1, 1] : [1, -1, 1];
            translate([_latch_x, y_tr, z_start]) scale(m_vec)
                linear_extrude(z_len) polygon(c_poly);
        }
    }
}

// Single dovetail slider panel with captive retention shoulders, INSET grip ribs, and detents
module _single_latch_panel() {
    c = locking_latch_clearance;
    h = _latch_h - 2 * c;
    poly_body = _dovetail_poly(_latch_w - 2 * c, _latch_t - c, _latch_ang, 0);
    poly_sh   = _dovetail_poly(_latch_w + 2 * _latch_sh_w - 2 * c, _latch_t - c, _latch_ang, 0);
    sh_z0     = h - _latch_sh_h + c;
    
    difference() {
        union() {
            // Lower body (standard width to drop into box recess)
            linear_extrude(sh_z0) polygon(poly_body);
            // Upper captive shoulder section (catches lid stop ledge)
            translate([0, 0, sh_z0])
                linear_extrude(h - sh_z0) polygon(poly_sh);
            // Detent retention beads on side shoulders (engage lid track dimples)
            for (sx = [-(_latch_w - 2 * c) / 2, (_latch_w - 2 * c) / 2])
                translate([sx, (_latch_t - c) * 0.5, h * 0.5])
                    sphere(r = 0.35, $fn = 16);
        }
        // Inset flutes / grip grooves cut into outer face (never protrude past box wall)
        for (rz = [h * 0.25, h * 0.5, h * 0.75])
            translate([0, 0.1, rz]) rotate([0, 90, 0])
                cylinder(r = 0.45, h = (_latch_w - 2 * c) * 0.75, center = true, $fn = 16);
        // Chamfer top and bottom outer edges for smooth entry
        translate([0, 0, -0.01]) rotate([45, 0, 0]) cube([_latch_w * 2 + 4, 1, 1], center = true);
        translate([0, 0, h + 0.01]) rotate([45, 0, 0]) cube([_latch_w * 2 + 4, 1, 1], center = true);
    }
}

// Latch sliders in position (assembly preview, PIP, or locked)
module locking_latch(pos = "preview") {
    c = locking_latch_clearance;
    // When lid is open in preview, render in UP / unlocked position!
    // When pos=="pip", render in half-travel position for print-in-place
    // When pos=="locked", render in down / locked position
    z_off = (pos == "pip")
        ? (_seam_z + box_lid_clearance - locking_latch_travel * 0.5)
        : (pos == "locked")
        ? (_seam_z + box_lid_clearance - locking_latch_travel + c)
        : (_seam_z + box_lid_clearance + c); // UP / unlocked (default for open preview)
    
    color("Crimson") {
        translate([_latch_x, c, z_off])
            _single_latch_panel();
        translate([_latch_x, _box_depth - c, z_off])
            mirror([0, 1, 0]) _single_latch_panel();
    }
}

// Plated standalone latches (both panels flat on the build plate at Z=0)
module plate_latches_flat() {
    c = locking_latch_clearance;
    t_eff = _latch_t - c;
    h_eff = _latch_h - 2 * c;
    sep = _latch_w + 2 * _latch_sh_w + 4.0;
    
    color("Crimson") {
        for (i = [0, 1]) {
            translate([(i == 0 ? -sep / 2 : sep / 2), 0, 0]) {
                if (latch_plate_face_down == "outer") {
                    // Outer fluted face down on build plate (Z=0)
                    translate([0, h_eff, 0]) rotate([90, 0, 0]) _single_latch_panel();
                } else {
                    // Inner flat face down on build plate (Z=0)
                    translate([0, 0, t_eff]) rotate([-90, 0, 0]) _single_latch_panel();
                }
            }
        }
    }
}


// ============================================================
//  SECTION 8: LID RAIL INTERFACE & RETENTION
// ============================================================

module rail_profile_2d(f = undef) {
    w = lid_rail_width;
    ff = is_undef(f) ? lid_rail_flare : f;
    h = lid_rail_height;
    t = box_outer_wall_thickness;
    if (lid_rail_style == "half") polygon([[t - w, 0], [t, 0], [t, h], [t - w - ff, h]]);
    else polygon([[t / 2 - w / 2, 0], [t / 2 + w / 2, 0], [t / 2 + w / 2 + ff, h], [t / 2 - w / 2 - ff, h]]);
}

module _rail_bar(y_face, grow, flip, x0, x1, f = undef) {
    translate([x0, y_face, _seam_z]) rotate([90, 0, 90]) linear_extrude(x1 - x0) offset(delta = grow) mirror([flip ? 1 : 0, 0]) rail_profile_2d(f);
}

module lid_rails(grow = 0, cutter = false) {
    x0 = cutter ? _seam_x - 1 : _seam_x;
    x1 = cutter ? (_end_cap_on ? _rail_x_limit + lid_end_cap_gap : _box_width + 1) : _rail_x_limit;
    L  = cutter ? 0 : max(0, min(rail_lead_length, _rail_x_limit - _seam_x - 1));
    dy_pretension = cutter ? lid_flex_pretension : 0;
    if (cutter) {
        _rail_bar(0 + dy_pretension, grow, false, x0, x1);
        _rail_bar(_box_depth - dy_pretension, grow, true, x0, x1);
    } else intersection() {
        for (yf = [[0, false], [_box_depth, true]]) {
            _rail_bar(yf[0], grow, yf[1], x0, x1 - L);
            if (L > 0) hull() {
                _rail_bar(yf[0], grow, yf[1], x1 - L, x1 - L + 0.01);
                _rail_bar(yf[0], grow, yf[1], x1 - 0.01, x1, rail_lead_flare);
            }
        }
        translate([0, 0, _seam_z - 1]) linear_extrude(lid_rail_height + 2) profile_outer_2d();
    }
}

module lid_detents(grow = 0) {
    for (edge = [0, 1]) {
        yc = (edge == 0) ? _detent_u : _box_depth - _detent_u;
        for (x = _detent_x_list) {
            translate([x, yc, _detent_z]) sphere(r = _detent_r + grow, $fn = 24);
        }
    }
}

// Forward horizontal anti-lift conical studs (+X) engaging sockets in lid
// Profile is intersected with the rail profile so it never exceeds the rail tongue boundary
module rail_end_interlocks(grow = 0) {
    if (rail_end_interlock_enable) {
        rb = min(rail_end_interlock_diameter / 2, lid_rail_height * 0.42) + grow;
        rt = max(0.15, (rb - grow) * 0.25 + grow);
        L  = rail_end_interlock_length;
        zc = _seam_z + lid_rail_height / 2;
        for (edge = [0, 1]) {
            yf = (edge == 0) ? [0, false] : [_box_depth, true];
            yc = (edge == 0) ? (_wall - lid_rail_width / 2) : (_box_depth - (_wall - lid_rail_width / 2));
            intersection() {
                translate([_rail_x_limit - 0.02, yc, zc]) {
                    _conical_interlock_pin(L + 0.05, rb, rt);
                }
                _rail_bar(yf[0], grow, yf[1], _rail_x_limit - 0.05, _rail_x_limit + L + 0.05);
            }
        }
    }
}

module _shore_profile_2d() {
    t = box_outer_wall_thickness;
    R = _shore_r;
    L = rail_shore_land;
    if (R > 0.1) {
        if (L > 0) polygon([[t, 0], [t + R, 0], [t + R, L], [t, L]]);
        translate([0, L]) difference() {
            polygon([[t, 0], [t + R, 0], [t + R, R], [t, R]]);
            translate([t + R, R]) circle(r = R, $fn = 32);
        }
    }
}

module _shore_bar(y_face, flip, x0, x1) {
    translate([x0, y_face, _seam_z]) rotate([90, 0, 90]) linear_extrude(x1 - x0) mirror([flip ? 1 : 0, 0]) _shore_profile_2d();
}

module rail_shoring() {
    if (rail_shore_enable && _shore_r > 0.1) intersection() {
        union() {
            _shore_bar(0, false, _seam_x, _rail_x_limit);
            _shore_bar(_box_depth, true, _seam_x, _rail_x_limit);
        }
        translate([0, 0, _seam_z - 1]) linear_extrude(_shore_r + rail_shore_land + 2) profile_cavity_2d();
    }
}


// ============================================================
//  SECTION 9: STACKING INTERFACE
// ============================================================

module _lip_recess_local() {
    c = stacking_lip_clearance;
    n = max(1, stacking_lip_lead_steps);
    s = stacking_lip_height / n;
    for (i = [0 : n - 1]) {
        k  = 1 - i / n;
        to = _lip_lead_out * k;
        ti = _lip_lead_in * k;
        translate([0, 0, i * s - (i == 0 ? 0.02 : 0)]) linear_extrude(s + 0.01 + (i == 0 ? 0.02 : 0)) profile_lip_2d(_lip_inset - c - to, stacking_lip_width + 2 * c + to + ti);
    }
}

module stacking_recess_bottom() { _lip_recess_local(); }
module stacking_recess_top() { translate([0, 0, _box_total_height]) mirror([0, 0, 1]) _lip_recess_local(); }

module _lip_ring() {
    h  = stacking_lip_height;
    c  = stacking_lip_clearance;
    tg = stacking_lip_glue_clearance;
    linear_extrude(h) profile_lip_2d(_lip_inset - c + tg, stacking_lip_width + 2 * (c - tg));
    translate([0, 0, h]) linear_extrude(h) profile_lip_2d(_lip_inset, stacking_lip_width);
}

module stacking_lip_insert() {
    h = stacking_lip_height;
    if (stacking_lip_side == "top") translate([0, 0, _box_total_height - h]) _lip_ring();
    else translate([0, 0, h]) mirror([0, 0, 1]) _lip_ring();
}


// ============================================================
//  SECTION 10: LABELS, BACKINGS AND WATERMARK
// ============================================================

// Available printable width and height for text on a given face
function _face_bounds(face) =
    (face == "box_front" || face == "box_back")
        ? [max(10, _box_width - 2 * (_wall + 3.0)), max(5, _seam_z - 4.0)]
    : (face == "lid_top")
        ? (((label_rotation_lid % 180) == 0)
            ? [max(10, _box_width - 2 * (_wall + 3.5)), max(10, _box_depth - 2 * (_wall + 3.5))]
            : [max(10, _box_depth - 2 * (_wall + 3.5)), max(10, _box_width - 2 * (_wall + 3.5))])
    : [50, 20];

// Auto-scale font size if text stack exceeds face boundaries
function _auto_label_size(lines, base_sz, face) =
    let(b         = _face_bounds(face),
        avail_w   = b[0],
        avail_h   = b[1],
        max_chars = max([for (l = lines) len(str(l))]),
        est_w     = max_chars * base_sz * 0.62,
        est_h     = len(lines) * base_sz * 1.4,
        scale_w   = avail_w / max(0.1, est_w),
        scale_h   = avail_h / max(0.1, est_h),
        scale_fit = min(1.0, scale_w, scale_h))
    label_auto_fit ? max(2.2, base_sz * scale_fit) : base_sz;

module _label_stack(lines, sz, last_scale = 1) {
    n   = len(lines);
    ss  = [for (i = [0 : n - 1]) sz * ((i == n - 1 && n > 1) ? last_scale : 1)];
    hs  = [for (s = ss) s * 1.4];
    tot = _sum(hs);
    for (i = [0 : n - 1]) translate([0, tot / 2 - _sum(hs, 0, i) - hs[i] / 2]) text(lines[i], size = ss[i], font = label_font, halign = "center", valign = "center");
}

module _face_xform(face) {
    if (face == "lid_top") translate([_box_width / 2, _box_depth / 2, _box_total_height]) rotate([0, 0, label_rotation_lid]) children();
    else if (face == "box_front") translate([_box_width / 2, 0, _seam_z / 2]) rotate([90, 0, 0]) children();
    else if (face == "box_back") translate([_box_width / 2, _box_depth, _seam_z / 2]) rotate([90, 0, 180]) children();
}

module label_solid(lines_in, face, proud = true) {
    lines = _label_lines(lines_in);
    eff_sz = _auto_label_size(lines, _face_size(face), face);
    hz = _label_t + (proud ? 0.01 : 0);
    _face_xform(face) translate([0, 0, -_label_t]) linear_extrude(hz) _label_stack(lines, eff_sz, label_show_count ? label_count_scale : 1);
}

module side_labels(proud = true) {
    label_solid(_cart_label_lines(), "box_front", proud);
    label_solid(_cart_label_lines(), "box_back", proud);
}

module lid_label(proud = true) { label_solid(_cart_label_lines(), "lid_top", proud); }

module _text_backing_2d(lines, sz) {
    offset(r = text_backing_margin) hull() _label_stack(lines, sz, label_show_count ? label_count_scale : 1);
}

module text_backing_solid(face) {
    lines = _cart_label_lines();
    sz = _auto_label_size(lines, _face_size(face), face);
    t = _tb_t(face);
    if (t > 0.1) _face_xform(face) difference() {
        translate([0, 0, -(text_backing_inset + t)]) linear_extrude(t) _text_backing_2d(lines, sz);
        if (text_backing_punch) translate([0, 0, -(text_backing_inset + t) - 0.01]) linear_extrude(text_backing_inset + t + 0.02) _label_stack(lines, sz, label_show_count ? label_count_scale : 1);
    }
}

module box_backings() { if (text_backing_box) { text_backing_solid("box_front"); text_backing_solid("box_back"); } }
module lid_backings() { if (text_backing_lid) text_backing_solid("lid_top"); }

module _wm_graphic_2d() {
    if (_wm_svg) translate(watermark_svg_offset) mirror([0, watermark_svg_flip_y ? 1 : 0, 0]) resize([0, watermark_svg_size], auto = true) import(file = watermark_svg_file, center = true);
    else qr(watermark_qr_url, watermark_qr_ecc, width = watermark_qr_size, height = watermark_qr_size, thickness = 0, center = true);
}

module _watermark_art_2d() {
    mirror([1, 0, 0]) {
        translate([0, (_wm_art_h - _wm_gfx_h) / 2]) _wm_graphic_2d();
        translate([0, -(_wm_art_h - watermark_text_size) / 2]) text(watermark_text, size = watermark_text_size, font = label_font, halign = "center", valign = "center");
    }
}

module watermark_solid(proud = true) {
    e = proud ? 0.01 : 0;
    if (_wm_on) translate([_box_width / 2, _box_depth / 2, -e]) linear_extrude(watermark_depth + e) scale(_wm_scale) _watermark_art_2d();
}

module box_labels() { side_labels(false); watermark_solid(false); }
module lid_labels() { lid_label(false); }


// ============================================================
//  SECTION 11: PART ASSEMBLIES
// ============================================================

module box_body() {
    difference() {
        union() {
            intersection() {
                union() { box_shell_monolithic(); pocket_block(); }
                split_base_keep();
            }
            lid_rails(0);
            lid_detents(0);
            rail_end_interlocks(0);
            rail_shoring();
            closure_detents();
            rear_interlocks(0);
        }
        pocket_array();
        side_labels(true);
        watermark_solid(true);
        stacking_recess_bottom();
        base_closure_chamfer();
        box_backings();
        locking_latch_recess(0);
    }
}

module lid_without_latches() {
    difference() {
        intersection() { box_shell_monolithic(); split_lid_keep(); }
        lid_rails(lid_rail_clearance, true);
        lid_detents(lid_rail_clearance);
        rail_end_interlocks(lid_rail_clearance);
        rear_interlocks(lid_rail_clearance);
        lid_label(true);
        stacking_recess_top();
        closure_detents();
        lid_closure_chamfer();
        lid_backings();
        locking_latch_track(0.08);
    }
}

module lid_with_latches() {
    lid_without_latches();
    if (locking_latch_enable) {
        locking_latch("pip");
    }
}

module lid() {
    if (locking_latch_enable && locking_latch_mode == "print_in_place" && render_part != "assembly_preview") {
        lid_with_latches();
    } else {
        lid_without_latches();
    }
}



// ============================================================
//  SECTION 12: PRINT PLATES, PREVIEWS AND AMMO CAN MOCKUPS
// ============================================================

module _lid_plate_xform() { translate([0, _box_depth, _box_total_height]) rotate([180, 0, 0]) children(); }

module _pl_lid() {
    if (_pl_a) translate([0, _box_depth + plate_gap, 0]) _lid_plate_xform() children();
    else translate([_box_width + plate_gap, 0, 0]) _lid_plate_xform() children();
}

module _pl_lip() {
    if (_pl_a) translate([_box_width + plate_gap, 0, 0]) children();
    else translate([0, _box_depth + plate_gap, 0]) children();
}

module plate_box() { box_body(); }
module plate_lid() { _lid_plate_xform() lid(); }
module plate_lid_with_latches() { _lid_plate_xform() lid_with_latches(); }
module plate_lid_without_latches() { _lid_plate_xform() lid_without_latches(); }
module plate_latches_in_lid_position() { if (locking_latch_enable) _lid_plate_xform() locking_latch("pip"); }

module plate_lip() {
    h = stacking_lip_height;
    if (stacking_lip_side == "top") translate([0, 0, -(_box_total_height - h)]) stacking_lip_insert();
    else translate([0, _box_depth, h]) rotate([180, 0, 0]) stacking_lip_insert();
}

module plate_box_labels() { box_labels(); }
module plate_lid_labels() { _lid_plate_xform() lid_labels(); }
module plate_box_backing() { box_backings(); }
module plate_lid_backing() { _lid_plate_xform() lid_backings(); }
module plate_main() { box_body(); _pl_lid() lid_with_latches(); }
module plate_main_labels() { box_labels(); _pl_lid() lid_labels(); }
module plate_main_backing() { box_backings(); _pl_lid() lid_backings(); }
module plate_all() { plate_main(); _pl_lip() plate_lip(); }
module plate_all_labels() { plate_main_labels(); }

module nest_check() {
    for (i = [0 : 2]) translate([i * _nest_pitch, 0]) profile_outer_2d();
    color("red") for (i = [0 : 1]) intersection() {
        translate([i * _nest_pitch, 0]) profile_outer_2d();
        translate([(i + 1) * _nest_pitch, 0]) profile_outer_2d();
    }
}

module detent_check() {
    r = max(4, 3 * _cd_r);
    intersection() {
        union() { box_body(); color("Peru", 0.45) lid(); }
        translate([_cd_x - r, _cd_ys[0] - r, _ceiling_z - r]) cube([2 * r, 2 * r, 2 * r]);
    }
}

// Upright can shell: preserves full solid back wall (Y=dt) and solid side walls (X=0, X=wt),
// with an open front viewing window above lip_h so interior contents are visible
module _can_shell_upright(W_bot, D_bot, H, W_top = undef, D_top = undef, wall = 2.0) {
    t = wall;
    wt = (is_undef(W_top) || W_top <= W_bot) ? W_bot : W_top;
    dt = (is_undef(D_top) || D_top <= D_bot) ? D_bot : D_top;
    lip_h = min(16.0, H * 0.18);
    
    color([0.34, 0.42, 0.30, 0.70]) difference() {
        union() {
            translate([-t, -t, -t]) cube([W_bot + 2 * t, D_bot + 2 * t, t]);
            hull() {
                translate([-t, -t, 0]) cube([W_bot + 2 * t, D_bot + 2 * t, 0.01]);
                translate([-t, -t, H - 0.01]) cube([wt + 2 * t, dt + 2 * t, 0.01]);
            }
        }
        hull() {
            translate([0, 0, -0.01]) cube([W_bot, D_bot, 0.01]);
            translate([0, 0, H + 0.01]) cube([wt, dt, 0.01]);
        }
        // Viewing window: cuts ONLY the front wall above lip_h (Y <= 0).
        // Preserves 100% full back wall (at Y=D) and full side walls!
        translate([-t - 1, -t - 1, lip_h])
            cube([max(W_bot, wt) + 2 * t + 2, t + 1.01, H + 2]);
    }
}

// Backwards compatibility alias
module _can_shell_full(W_bot, D_bot, H, W_top = undef, D_top = undef, wall = 2.0) {
    _can_shell_upright(W_bot, D_bot, H, W_top, D_top, wall);
}

// Side can shell: can resting on long side.
// Top opening of can is at Y=0 (NO wall, covered only by swinging lid).
// Solid bottom of can is at Y=H (100% full solid back wall).
module _can_shell_side(L_can, H_can, W_can, wall = 2.0) {
    t = wall;
    color([0.34, 0.42, 0.30, 0.70]) difference() {
        translate([-t, 0, -t])
            cube([L_can + 2 * t, H_can + t, W_can + 2 * t]);
        translate([0, -1, 0])
            cube([L_can, H_can + 1, W_can]);
    }
}

// End can shell: can resting on short end.
// Top opening of can is at Y=0 (NO wall, covered only by swinging lid).
// Solid bottom of can is at Y=H (100% full solid back wall).
module _can_shell_end(W_can, H_can, L_can, wall = 2.0) {
    t = wall;
    color([0.34, 0.42, 0.30, 0.70]) difference() {
        translate([-t, 0, -t])
            cube([W_can + 2 * t, H_can + t, L_can + 2 * t]);
        translate([0, -1, 0])
            cube([W_can, H_can + 1, L_can]);
    }
}

// Hinged lid representation correctly anchored to top face and hinge edge
module _can_lid_mockup(W, D, hinge_edge = "short_back", open_angle = 25) {
    color([0.34, 0.42, 0.30, 0.85]) {
        if (hinge_edge == "long_back") {
            // Hinged on long -Y side (spanning X in [0..W])
            translate([0, 0, 0]) rotate([open_angle, 0, 0]) {
                cube([W, D, 4]);
                translate([W/2, 0, 0]) rotate([0, 90, 0]) cylinder(r = 3, h = W, center = true, $fn = 16);
            }
        } else {
            // Hinged on short -X edge (spanning Y in [0..D])
            translate([0, 0, 0]) rotate([0, -open_angle, 0]) {
                cube([W, D, 4]);
                translate([0, D/2, 0]) rotate([90, 0, 0]) cylinder(r = 3, h = D, center = true, $fn = 16);
            }
        }
    }
}

module _pack_place(x, y, z, rot, d) {
    translate([x + (rot == 0 ? 0 : d), y, z]) rotate([0, 0, rot]) children();
}

module _pack_as_built() {
    if (_ctr_levels >= 1 && _pk_boxes > 0) {
        for (k = [0 : _ctr_levels - 1]) {
            pl = _layer_placements(k);
            for (p = pl)
                color(_pk_palette[(p[3] + k) % 3])
                    _pack_place(container_gap + p[0], container_gap + p[1], k * _box_total_height, p[2], _box_depth)
                        linear_extrude(_box_total_height) profile_outer_2d();
        }
    }
}

// Evaluate fitment of CURRENT AS-BUILT BOX in container dimensions [Lx, Ly, Lz]
function _fit_current_box_in_dims(Lx, Ly, Lz) =
    let(ux = Lx - 2 * container_gap,
        uy = Ly - 2 * container_gap,
        uz = (Lz > 0) ? Lz - container_gap : 0,
        lvls = (uz > 0) ? floor(uz / _box_total_height) : 0)
    (lvls < 1 || ux <= 0 || uy <= 0) ? [0, 0, 0, 0, 0, 0]
    : let(
        // Rot = 0: box width along X, box depth along Y
        nx0 = _pk_n(ux, _box_width, _box_width - _nest_depth + container_gap),
        ny0 = _pk_n(uy, _box_depth, _box_depth + container_gap),
        cnt0 = nx0 * ny0,
        
        // Rot = 90: box depth along X, box width along Y
        nx90 = _pk_n(ux, _box_depth, _box_depth + container_gap),
        ny90 = _pk_n(uy, _box_width, _box_width - _nest_depth + container_gap),
        cnt90 = nx90 * ny90,
        
        best_rot = (cnt90 > cnt0) ? 90 : 0,
        best_nx  = (best_rot == 0) ? nx0 : nx90,
        best_ny  = (best_rot == 0) ? ny0 : ny90,
        best_cnt = best_nx * best_ny,
        tot_rds  = best_cnt * lvls * _num_rnds
    )
    [best_cnt * lvls, tot_rds, best_nx, best_ny, lvls, best_rot];

// Render packed grid of CURRENT AS-BUILT BOXES into container dimensions [Lx, Ly, Lz]
module _pack_current_boxes_mockup(Lx, Ly, Lz) {
    fit = _fit_current_box_in_dims(Lx, Ly, Lz);
    tot_boxes = fit[0];
    if (tot_boxes > 0) {
        nx = fit[2];
        ny = fit[3];
        lvls = fit[4];
        rot = fit[5];
        
        px = (rot == 0) ? _box_width - _nest_depth + container_gap : _box_depth + container_gap;
        py = (rot == 0) ? _box_depth + container_gap : _box_width - _nest_depth + container_gap;
        
        fx = (rot == 0) ? _box_width : _box_depth;
        fy = (rot == 0) ? _box_depth : _box_width;
        
        total_span_x = fx + (nx - 1) * px;
        total_span_y = fy + (ny - 1) * py;
        
        off_x = container_gap + (container_center_pack ? (Lx - 2 * container_gap - total_span_x) / 2 : 0);
        off_y = container_gap + (container_center_pack ? (Ly - 2 * container_gap - total_span_y) / 2 : 0);
        
        translate([off_x, off_y, 0])
            for (i = [0 : nx - 1], j = [0 : ny - 1], k = [0 : lvls - 1])
                color(_pk_palette[(i + j + k) % 3])
                    _pack_place(i * px, j * py, k * _box_total_height, rot, _box_depth)
                        linear_extrude(_box_total_height) profile_outer_2d();
    }
}

// Side can lid mockup: top opening faces -Y, hinge at X=0, Y=0, running vertically along Z in [0..W_can]
module _side_can_lid_mockup(L_can, W_can, open_angle = 25) {
    color([0.34, 0.42, 0.30, 0.85]) {
        cylinder(r = 3, h = W_can, $fn = 16);
        rotate([0, 0, -open_angle])
            translate([0, -4, 0])
                cube([L_can, 4, W_can]);
    }
}

// End can lid mockup: top opening faces -Y, hinge at the -Z/-Y corner (Y=0, Z=0) running along X in [0..W_can]
// Covers opening of width W_can and height L_can; rotates outward into -Y
module _end_can_lid_mockup(W_can, L_can, open_angle = 25) {
    color([0.34, 0.42, 0.30, 0.85]) {
        translate([W_can / 2, 0, 0])
            rotate([0, 90, 0])
                cylinder(r = 3, h = W_can, center = true, $fn = 16);
        rotate([open_angle, 0, 0])
            translate([0, -4, 0])
                cube([W_can, 4, L_can]);
    }
}

module container_mockup() {
    if (container_check && container_preview && _ctr_ix > 0 && _ctr_iy > 0) {
        H = (_ctr_iz > 0) ? _ctr_iz : max(1, _ctr_levels) * _box_total_height;
        translate([0, _box_depth + container_preview_gap + 30, 0]) {
            _can_shell_upright(_ctr_ix, _ctr_iy, H, _ctr_can_tx, _ctr_can_ty, _ctr_wall);
            translate([0, 0, H]) _can_lid_mockup(_ctr_ix, _ctr_iy, _ctr_hinge, 25);
            _pack_current_boxes_mockup(_ctr_ix, _ctr_iy, H);
        }
    }
}

// Side-by-side preview of all 3 orientations rendered at 1/5 scale (0.2x)
module tri_can_preview() {
    scale([0.2, 0.2, 0.2]) {
        d0 = _ctr_use_base;
        
        f0 = _fit_current_box_in_dims(d0[0], d0[1], d0[2]);
        f1 = _fit_current_box_in_dims(d0[0], d0[2], d0[1]);
        f2 = _fit_current_box_in_dims(d0[1], d0[2], d0[0]);
        
        // Can 0: Upright (X=L, Y=W, Z=H)
        translate([0, 0, 0]) {
            _can_shell_upright(d0[0], d0[1], d0[2], _ctr_can_tx, _ctr_can_ty, _ctr_wall);
            translate([0, 0, d0[2]]) _can_lid_mockup(d0[0], d0[1], _ctr_hinge, 25);
            _pack_current_boxes_mockup(d0[0], d0[1], d0[2]);
            color("White") translate([0, -35, 0]) linear_extrude(2)
                text(str("UPRIGHT: ", f0[1], " rds (", f0[2], "x", f0[3], "x", f0[4], " bxs, rot ", f0[5], "°)"), size = 13);
        }
        
        // Can 1: On Side (X=L, Y=H, Z=W) -> lid at Y=0, swings into -Y
        translate([d0[0] + 60, 0, 0]) {
            _can_shell_side(d0[0], d0[2], d0[1], _ctr_wall);
            _side_can_lid_mockup(d0[0], d0[1], 25);
            _pack_current_boxes_mockup(d0[0], d0[2], d0[1]);
            color("White") translate([0, -35, 0]) linear_extrude(2)
                text(str("ON SIDE: ", f1[1], " rds (", f1[2], "x", f1[3], "x", f1[4], " bxs, rot ", f1[5], "°)"), size = 13);
        }
        
        // Can 2: On End (X=W, Y=H, Z=L) -> lid at Y=0, hinge at -Z/-Y corner, swings outward into -Y
        translate([2 * d0[0] + 120, 0, 0]) {
            _can_shell_end(d0[1], d0[2], d0[0], _ctr_wall);
            _end_can_lid_mockup(d0[1], d0[0], 25);
            _pack_current_boxes_mockup(d0[1], d0[2], d0[0]);
            color("White") translate([0, -35, 0]) linear_extrude(2)
                text(str("ON END: ", f2[1], " rds (", f2[2], "x", f2[3], "x", f2[4], " bxs, rot ", f2[5], "°)"), size = 13);
        }
    }
}

// Stamped steel stripper clip mockup holding rounds in assembly preview
module stripper_clip_mockup(col, n_rows) {
    if (n_rows > 0) {
        cw = _sc_spec[0];
        ct = _sc_spec[1];
        ch = _sc_spec[2];
        
        xc = pocket_x(col, 0);
        y_min = pocket_y(0) - _governing_r - 1.0;
        y_max = pocket_y(n_rows - 1) + _governing_r + 1.0;
        clip_len = y_max - y_min;
        
        rim_z = box_bottom_thickness + _cart_col - ch + 0.5;
        
        color("#45484D") {
            translate([xc, y_min, rim_z]) {
                translate([-cw / 2, 0, ch - 0.9]) cube([cw, clip_len, 0.9]);
                translate([-cw / 2, 0, 0]) cube([0.8, clip_len, ch]);
                translate([cw / 2 - 0.8, 0, 0]) cube([0.8, clip_len, ch]);
                translate([-cw / 2, 0, 0]) cube([1.4, clip_len, 0.6]);
                translate([cw / 2 - 1.4, 0, 0]) cube([1.4, clip_len, 0.6]);
            }
        }
    }
}

module cartridge_list() {
    names = is_undef(CARTRIDGES) ? [] : [for (cc = CARTRIDGES) cart_name(cc)];
    if (len(names) == 0) echo("CARTRIDGE LIST UNAVAILABLE");
    for (n = names) echo(str("CART|", n));
}

module assembly_preview() {
    n_col = min(preview_cartridge_count, box_columns);
    n_row = min(preview_cartridge_count, box_rows);

    color("SaddleBrown", 0.9) box_body();
    color("RoyalBlue") side_labels(true);
    color("Ivory") box_backings();
    color("DarkSlateGray") watermark_solid(true);
    if (stacking_lip_side == "bottom") color("Peru", 0.85) stacking_lip_insert();

    if (n_col > 0 && n_row > 0)
        for (row = [0 : n_row - 1], col = [0 : n_col - 1])
            translate([pocket_x(col, row), pocket_y(row), box_bottom_thickness])
                rotate([180, 0, 0]) translate([0, 0, -_cart_col]) cartridge_silhouette();

    // Stripper clips holding cartridges in preview
    // Single column access draws only one clip; stored_clips draws all clips
    if (_clip_active && preview_show_stripper_clip && n_col > 0 && n_row > 0) {
        if (stripper_clip_mode == "single_column_access") {
            stripper_clip_mockup(0, n_row);
        } else {
            for (col = [0 : n_col - 1])
                stripper_clip_mockup(col, n_row);
        }
    }

    // Single reference cartridge profile standing across Y axis in front of the box (Item 10)
    translate([_box_width / 2, -22, 0]) {
        cartridge_silhouette();
        color([0.25, 0.25, 0.28, 0.8])
            translate([0, 0, -0.6])
                cylinder(r = _governing_r + 2.0, h = 0.6, $fn = 32);
    }

    translate([_lid_travel, 0, 0]) {
        color("Peru", 0.7) lid();
        color("RoyalBlue") lid_label(true);
        color("Ivory") lid_backings();
        if (stacking_lip_side == "top") color("Peru", 0.85) stacking_lip_insert();
        // Latch rendered in UP / unlocked position on open lid (Item 5a)
        if (locking_latch_enable) locking_latch("preview");
    }

    // Tightened tri-can preview offset (Item 6)
    if (container_show_tri_preview) {
        translate([0, _box_depth + container_preview_gap + 20, 0]) tri_can_preview();
    } else {
        container_mockup();
    }
}

module test_bench() {
}


// ============================================================
//  SECTION 13: LAPPING CARTRIDGE & BORE HONE
// ============================================================

_lc_pr       = sandpaper_thickness + sandpaper_fit_clearance;
_lc_body_r   = (cart_base_diameter(_CART) / 2 + _pocket_clearance) - _lc_pr;
_lc_neck_pr  = _bottleneck ? (_neck_d / 2 + _pocket_clearance + ((pocket_case_profile == "profiled") ? neck_extra_clearance : 0)) : 0;
_lc_neck_r   = _bottleneck ? (_lc_neck_pr - _lc_pr) : 0;
_lc_bullet_r = (_bullet_r + _pocket_clearance) - _lc_pr;
_lc_hex_d    = (hex_shank_af + 2 * hex_shank_clearance) / cos(30);
_lc_hex_cr   = _lc_hex_d / 2;

_lc_eff_hex_depth = min(hex_socket_depth, max(6, _case_len - 4.0));
function _lc_slot_d(r) = min(lapping_slot_depth, max(0.4, r - _lc_hex_cr - 0.3));

module _lc_kerf(z0, z1, r, angles) {
    d = _lc_slot_d(r);
    for (a = angles) rotate([0, 0, a])
        translate([r - d, -lapping_slot_width / 2, z0])
            cube([d + 1, lapping_slot_width, z1 - z0]);
}

module lapping_cartridge() {
    _warn(_lc_eff_hex_depth <= _case_len - 4, str("hex_socket_depth (", _lc_eff_hex_depth, ") leaves under 4 mm of solid ahead of the socket in a ", _case_len, " mm case."));
    _warn(_lc_body_r - _lc_hex_cr >= 0.6, "Small caliber cartridge leaves thin wall between hex socket and outer radius — consider hand sanding or smaller shank.");
    if (_bottleneck)
        _warn(_lc_neck_r - _lc_slot_d(_lc_neck_r) > _lc_hex_cr + 0.8, str("Neck of this cartridge (r ", _lc_neck_r, ") is too small for a kerf beside the ", hex_shank_af, " mm socket."));
    _warn(lapping_slot_width >= 3 * sandpaper_thickness, "lapping_slot_width is narrow for a creased double-thickness sandpaper end.");

    difference() {
        union() {
            if (_bottleneck) {
                cylinder(r = _lc_body_r, h = _body_l, $fn = _cart_fn);
                translate([0, 0, _body_l]) cylinder(r1 = _lc_body_r, r2 = _lc_neck_r, h = _shld_axial, $fn = _cart_fn);
                translate([0, 0, _body_l + _shld_axial]) cylinder(r = _lc_neck_r, h = _neck_l + 0.01, $fn = _cart_fn);
                translate([0, 0, _case_len]) _bullet_shape(_lc_bullet_r, _bullet_h, "fn", 0);
            } else {
                cylinder(r = _lc_body_r, h = _case_len, $fn = _cart_fn);
                translate([0, 0, _case_len]) _bullet_shape(_lc_bullet_r, _bullet_h, _nose, 0);
            }
        }
        translate([0, 0, -0.01]) cylinder(d = _lc_hex_d, h = _lc_eff_hex_depth + 0.01, $fn = 6);
        if (_bottleneck) {
            _lc_kerf(8, _body_l + 3, _lc_body_r, [0, 180]);
            _lc_kerf(_body_l + _shld_axial + 0.5, _case_len - 0.5 + _lc_eff_hex_depth, _lc_neck_r, [90, 270]);
        } else {
            _lc_kerf(8, _case_len + 3, _lc_body_r, [0, 180]);
        }
    }
}


// ============================================================
//  SECTION 14: DISPATCH
// ============================================================

if      (render_part == "assembly_preview")        assembly_preview();
else if (render_part == "box_body")                plate_box();
else if (render_part == "lid")                     plate_lid();
else if (render_part == "lid_with_latches")        plate_lid_with_latches();
else if (render_part == "lid_without_latches")     plate_lid_without_latches();
else if (render_part == "latches_in_lid_position") plate_latches_in_lid_position();
else if (render_part == "locking_latch")           plate_latches_flat();
else if (render_part == "stacking_lip_insert")     plate_lip();
else if (render_part == "box_labels")              plate_box_labels();
else if (render_part == "lid_labels")              plate_lid_labels();
else if (render_part == "box_backing")             plate_box_backing();
else if (render_part == "lid_backing")             plate_lid_backing();
else if (render_part == "plated_main")             plate_main();
else if (render_part == "plated_main_labels")      plate_main_labels();
else if (render_part == "plated_main_backing")     plate_main_backing();
else if (render_part == "plated_all")              plate_all();
else if (render_part == "plated_all_labels")       plate_all_labels();
else if (render_part == "nest_check")              nest_check();
else if (render_part == "detent_check")            detent_check();
else if (render_part == "cartridge_list")          cartridge_list();
else if (render_part == "test")                    test_bench();
else if (render_part == "lapping_cartridge")       lapping_cartridge();
else if (render_part == "tri_can_preview")         tri_can_preview();
else assert(false, str("Unknown render_part: '", render_part, "'"));
