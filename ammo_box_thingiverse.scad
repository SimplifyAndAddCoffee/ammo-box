// ============================================================
//  ammo_box_thingiverse.scad - Thingiverse Customizer Edition
// ============================================================

$fa = $preview ? 12  : 4;
$fs = $preview ? 1.0 : 0.3;

/* [Primary Box Configuration] */

// What to render, oriented for print or preview
render_part = "assembly_preview"; // [assembly_preview, box_no_backing, box_with_backing, box_backing, box_labels, lid_pip, lid_no_backing, lid_with_backing, lid_backing, lid_labels, latches_plated, stacking_lip, lapping_cartridge, dessicant_can, dessicant_body, dessicant_lid, dessicant_funnel, loading_tray, tray_base, tray_handles]

// Chambering; matches cartridge database entry
selected_cartridge_name = "None"; // ["None", ".17 HM2", ".17 HMR", ".17 Remington", ".204 Ruger", ".218 Bee", ".22 Hornet", ".22 LR", ".22 Short", ".22 WMR", ".22 WRF", ".22-250 Remington", ".220 Swift", ".222 Remington", ".223 Remington", ".224 Valkyrie", ".243 Winchester", ".25 ACP", ".25-06 Remington", ".25-20 Winchester", ".270 Winchester", ".277 SIG Fury", ".30 Carbine", ".30 Luger", ".30 Super Carry", ".30-06 Springfield", ".30-30 Winchester", ".30-40 Krag", ".300 Blackout", ".300 PRC", ".300 Win Mag", ".303 British", ".308 Winchester", ".32 ACP", ".32 H&R Magnum", ".32 S&W Long", ".32 Winchester Special", ".32-20 Winchester", ".327 Federal Magnum", ".338 Lapua Magnum", ".338 Win Mag", ".348 Winchester", ".35 Remington", ".35 Whelen", ".350 Legend", ".357 Magnum", ".357 Maximum", ".357 SIG", ".375 H&H Magnum", ".38 S&W", ".38 Special", ".38 Super Auto", ".38-40 Winchester", ".38-55 Winchester", ".380 ACP", ".40 S&W", ".400 Legend", ".405 Winchester", ".41 Remington Magnum", ".416 Rigby", ".44 Magnum", ".44 Special", ".44-40 Winchester", ".444 Marlin", ".45 ACP", ".45 Auto Rim", ".45 Colt", ".45 GAP", ".45 Schofield", ".45 Win Mag", ".45-70 Government", ".450 Bushmaster", ".454 Casull", ".458 SOCOM", ".458 Win Mag", ".460 S&W Magnum", ".470 Nitro Express", ".475 Linebaugh", ".480 Ruger", ".50 AE", ".50 Beowulf", ".50-70 Government", ".50-140 Sharps", ".500 Linebaugh", ".500 S&W Magnum", ".577 Nitro Express", "4.6x30mm", "5.56x45mm", "5.7x28mm", "6mm ARC", "6mm Creedmoor", "6.5 Creedmoor", "6.5 Grendel", "6.5 PRC", "6.5x52 Carcano", "6.5x55 Swedish", "6.8 SPC", "7mm Rem Mag", "7mm-08 Remington", "7x57mm Mauser", "7.5x55mm Swiss", "7.62x25 Tokarev", "7.62x39mm", "7.62x54mmR", "7.65x53mm Argentine", "7.92x33mm Kurz", "8mm Lebel", "8x57mm IS", "9x18 Makarov", "9x19mm", "10mm Auto", "12.7x99mm", "10 Gauge 3.5in", "12 Gauge 2.75in", "12 Gauge 3in", "12 Gauge 3.5in", "16 Gauge 2.75in", "20 Gauge 2.75in", "20 Gauge 3in", "28 Gauge 2.75in", ".410 Bore 2.75in", ".410 Bore 3in"]

// Pockets along Y axis (rows)
box_rows = 0; // [0:1:40]

// Pockets along X axis (columns)
box_columns = 0; // [0:1:40]

// Pocket packing arrangement
packing_pattern = "hex"; // [hex, square]

// Captive sliding dovetail latch panels on both lid sidewalls
locking_latch_enable = 0; // [0:Disabled, 1:Enabled]

// Pre-measured container model
container_preset = "None"; // ["None", ".30 Cal (M19A1)", ".50 Cal (M2A1)", ".50 Cal Tall (M2A2)", "Fat 50 (PA-108)", "40mm (M116A2)", "20mm (M548)", "81mm Mortar (PA-156)", "120mm Mortar (PA-154)", "Plastic 50 Cal", "Sportsman Dry Box", "HF Plastic 30 Cal", "HF Plastic 50 Cal", "Custom"]

// Expand upper box tiers for trapezoidal drafting cans in upright mode
container_ideal_fill_enable = 0; // [0:Disabled, 1:Enabled]

// Tier index when inspecting a tiered box
ideal_fill_tier = 0; // [0:Tier 0 Base, 1:Tier 1, 2:Tier 2, 3:Tier 3, 4:Tier 4]

// Slicer layer height (mm); seam and ceiling heights snap to integer multiples
layer_height = 0.2; // [0.05:0.01:0.4]

// First layer height (mm)
first_layer_height = 0.2; // [0.05:0.01:0.5]

/* [Features and Accessories] */

// Percentage of cartridge case height standing above pocket deck
percent_cartridge_exposed = 33; // [5:1:95]

// Debossed hexagonal honeycomb grip texture on latches and lid sidewalls
grip_pattern_enable = 1; // [0:Disabled, 1:Enabled]

// Enclosed internal contrast plaque in lid (requires multi-material; for transparent shells)
text_backing_lid = 1; // [0:Disabled, 1:Enabled]

// Inset lid contrast plaque beneath outer shell (disable to express on outer surface)
inset_text_backing_lid = 1; // [0:Disabled, 1:Enabled]

// Enclosed internal contrast plaque in box front wall (requires multi-material; for transparent shells)
text_backing_box = 0; // [0:Disabled, 1:Enabled]

// Inset box contrast plaque beneath outer shell (disable to express on outer surface)
inset_text_backing_box = 1; // [0:Disabled, 1:Enabled]

// Display round count line below cartridge name
label_show_count = 1; // [0:Disabled, 1:Enabled]

// Stripper clip access or storage mode (forces square packing)
stripper_clip_mode = "none"; // [none, single_column_access, stored_clips]

// Stripper clip profile preset
stripper_clip_preset = "auto"; // ["auto", "5.56mm NATO (10-rd)", "7.62x39mm (10-rd)", "7.62x51mm / .308 (5-rd)", ".30-06 (5-rd)", "7.62x54mmR (5-rd)", "Custom"]

// Which face glue-in stacking ring is bonded to
stacking_lip_side = "top"; // [top, bottom]

/* [Desiccant Canister and Funnel] */

// Desiccant canister wall thickness (mm)
dessicant_wall_thickness = 1.6; // [1.0:0.2:3.0]

// Desiccant airflow slot width (mm; <2mm retains standard silica gel beads)
dessicant_vent_slot_width = 1.2; // [0.8:0.1:2.0]

// Maximum canister dimension before dividing into smaller canisters (mm)
dessicant_max_size = 180; // [60:10:300]

// Sliding dovetail lid fit clearance (mm)
dessicant_lid_clearance = 0.20; // [0.10:0.02:0.40]

// Extra clearance between desiccant container and ammo box stack (mm)
dessicant_stack_clearance = 1.0; // [0.0:0.5:10.0]

// Manual override for desiccant container dimensions [W, D, H] (0 = auto-derive from can leftover space)
dessicant_custom_dims = [0, 0, 0];


/* [Loading Tray] */

// Enable drop-in loading tray with handles for upright ammo cans
loading_tray_enable = 0; // [0:Disabled, 1:Enabled]

// Bottom tray base plate thickness (mm)
tray_bottom_thickness = 1.6; // [1.0:0.2:4.0]

// Upright handle strap thickness (mm)
tray_handle_thickness = 1.6; // [1.0:0.2:4.0]

// Clearance between handles and can wall / boxes (mm)
tray_clearance = 1.0; // [0.5:0.1:3.0]


/* [Labels and Typography] */

// Font family installed on system
label_font = "Overpass:style=Bold";

// Lid text cap height (mm)
label_size_lid = 6.0; // [2:0.5:20]

// Side text cap height (mm)
label_size_side = 5.0; // [2:0.5:20]

// Lid text rotation angle (degrees)
label_rotation_lid = 90; // [0:90:270]

// Text after the round count
label_count_suffix = " RDS";

// Count line size relative to cartridge name
label_count_scale = 0.75; // [0.4:0.05:1]

// Automatically downscale text if it exceeds available face area
label_auto_fit = 1; // [0:Disabled, 1:Enabled]

// Deboss depth for text lettering (mm)
label_depth = 0.84; // [0.2:0.1:3]

// Enclosed plaque top face depth below exterior face (mm)
text_backing_inset = 0.2; // [0:0.05:3]

// Enclosed plaque thickness inside shell wall (mm)
text_backing_thickness = 0.6; // [0.2:0.05:3]

// Halo margin of enclosed plaque around text glyphs (mm)
text_backing_margin = 1.6; // [0:0.1:8]

// Extra horizontal margin / plaque width padding around text (mm)
text_backing_margin_x = 2.4; // [0:0.2:10]

// Width scaling factor for enclosed text backing plaque
text_backing_width_scale = 1.35; // [1.0:0.02:2.0]

// Glyphs punch through plaque so transparent shell material reads as letters
text_backing_punch = 1; // [0:Disabled, 1:Enabled]


/* [Wall and Cavity Dimensions] */

// Outer side wall thickness along sliding rails and latch dovetails (mm)
box_outer_side_wall_thickness = 3.2; // [1.0:0.1:6.0]

// Outer end wall thickness along scalloped front and rear walls (mm)
box_outer_end_wall_thickness = 1.6; // [1.0:0.1:6.0]

// Floor thickness beneath cartridge pockets (mm)
box_bottom_thickness = 2.0; // [0.8:0.1:6]

// Ceiling panel thickness carried by the lid (mm)
lid_panel_thickness = 2.0; // [0.8:0.1:6]

// Web thickness between neighbouring pockets (mm, 0 = knife edge)
box_inner_wall_thickness = 0.1; // [0:0.1:5]

// Radial clearance between outermost pockets and outer wall (mm)
cavity_side_clearance = 0.3; // [0:0.05:2]

// Radial clearance for pocket bore (mm)
cartridge_hole_clearance = 0.14; // [0:0.01:0.5]

// Radial clearance for rim counterbore (mm)
rim_counterbore_clearance = 0.14; // [0:0.01:0.5]

// Headroom clearance above cartridge rim beneath ceiling (mm)
cartridge_headroom = 0.5; // [0:0.1:5]

// Overhead clearance so sliding lid clears every rim during travel (mm)
box_cavity_overhead_clearance = 0.5; // [0:0.1:5]

// Sliding fit clearance at the base/lid horizontal seam (mm)
box_lid_clearance = 0.06; // [0:0.01:0.5]

// Outer corner fillet radius for square packing (mm)
box_corner_radius = 2.0; // [0:0.5:10]

// Sliding fit clearance between nested boxes in hex packing (mm)
nest_clearance = 0.3; // [0:0.05:2]


/* [Rails, Latches and Detents] */

// Rail geometry: half = exterior tongue wrap; full = symmetric dovetail
lid_rail_style = "half"; // [full, half]

// Tongue root thickness (half) or dovetail root width (full) (mm)
lid_rail_width = 0.2; // [0.1:0.05:4]

// Outboard 45-degree flare at top of rail tongue (mm)
lid_rail_flare = 1.4; // [0.1:0.05:3]

// Rail vertical height above base seam (mm)
lid_rail_height = 3.0; // [0.4:0.1:4]

// Sliding clearance on rail tongue-and-groove interface (mm)
lid_rail_clearance = 0.0; // [0:0.01:0.4]

// Minimum outer skin thickness over lid groove (mm)
lid_rail_skin = 0.8; // [0.2:0.05:5]

// Snap detent count along each side rail
lid_detent_count = 2; // [1, 2]

// Side rail snap detent bead diameter (mm)
lid_detent_diameter = 1.6; // [0.4:0.05:3]

// Interference snap engagement on rail detents (mm)
lid_detent_engagement = 0.8; // [0:0.05:1]

// Side rail snap detent clearance in lid socket (mm)
lid_detent_clearance = 0.22; // [0:0.01:0.5]

// Inward camber / bow of lid sidewalls creating spring retention (mm)
lid_flex_pretension = 0.10; // [0:0.05:1.0]

// Open travel fraction of box width in assembly preview
lid_open_fraction = 0.40; // [0.1:0.05:0.9]

// Solid end cap closing far end of lid groove
lid_end_cap = 1; // [0:Disabled, 1:Enabled]

// Running clearance between tongue tip and end cap face (mm)
lid_end_cap_gap = 0.3; // [0.1:0.05:2]

// Concave cove buttressing base rail tongue
rail_shore_enable = 1; // [0:Disabled, 1:Enabled]

// Rail buttress cove radius (mm)
rail_shore_radius = 3.0; // [0:0.1:8]

// Vertical land before buttress curve (mm)
rail_shore_land = 0.0; // [0:0.1:2]

// Forward horizontal anti-lift pin at (+X) rail end
rail_end_interlock_enable = 1; // [0:Disabled, 1:Enabled]

// Forward horizontal pin diameter (mm)
rail_end_interlock_diameter = 2.0; // [1:0.1:4]

// Forward horizontal pin length into lid socket (mm)
rail_end_interlock_length = 2.0; // [0.5:0.1:5]

// Forward rail-end pin clearance in lid socket (mm)
rail_end_interlock_clearance = 0.22; // [0:0.01:0.5]

// Rear horizontal anti-lift pins on fixed rear wall (-X)
rear_interlock_enable = 1; // [0:Disabled, 1:Enabled]

// Rear horizontal pin diameter (mm)
rear_interlock_diameter = 2.0; // [1:0.1:4]

// Rear horizontal pin length (mm)
rear_interlock_length = 1.5; // [0.5:0.1:5]

// Rear horizontal pin clearance in lid socket (mm)
rear_interlock_clearance = 0.25; // [0:0.01:0.5]

// Lead-in chamfer on closing edges (mm)
closure_chamfer = 0.6; // [0:0.05:2]

// Slices in closure lead-in chamfer
closure_chamfer_steps = 2; // [1:1:12]

// Lid-to-top-of-wall closure detents on box rear wall
closure_detent_enable = 0; // [0:Disabled, 1:Enabled]

// Number of closure detents across rear wall
closure_detent_count = 2; // [1:1:2]

// Rear wall closure detent diameter (mm, capped to wall - 0.38mm)
closure_detent_diameter = 1.2; // [0.6:0.1:4]

// Interference rear wall ceiling flexes over (mm)
closure_detent_engagement = 0.8; // [0:0.05:1]

// Rear closure wall detent clearance in lid socket (mm)
closure_detent_clearance = 0.18; // [0:0.01:0.5]

// Latch panel width along X (mm)
locking_latch_width = 15.0; // [6:1:20]

// Latch panel vertical travel distance (mm)
locking_latch_travel = 4.0; // [2:0.5:6]

// Latch dovetail angle from vertical (degrees)
locking_latch_angle = 45; // [10:1:55]

// Latch body thickness (mm, 0 = auto-maximize into rail interface)
locking_latch_thickness = 2.0; // [0:0.1:4.0]

// Minimum remaining web thickness behind latch track in lid sidewall (mm)
locking_latch_web_thickness = 0.8; // [0.4:0.05:2.0]

// Sliding fit clearance on latch dovetail flanks along X axis (mm)
locking_latch_clearance_x = 0.18; // [0.02:0.01:0.4]

// Sliding fit clearance across sidewall track thickness along Y axis (mm)
locking_latch_clearance_y = 0.2; // [0.05:0.01:0.5]

// Vertical clearance between latch shoulder and lid stop ledge in locked position (mm)
locking_latch_vert_clearance = 0.25; // [0.1:0.05:0.6]

// Detent bead & dimple diameter on latch shoulders (mm)
locking_latch_detent_diameter = 1.2; // [0.4:0.05:1.6]

// Plated standalone latches build plate orientation
latch_plate_face_down = "inner"; // [outer, inner]


/* [Cartridge Profiles and Tooling] */

// Stepped cavity profile matching bottleneck cartridges
pocket_case_profile = "profiled"; // [profiled, straight]

// Extra radial clearance over shoulder and neck (mm)
neck_extra_clearance = 0.10; // [0:0.01:1]

// Diameter of bullet tip relief well at bottom of bore (mm)
bullet_tip_relief_dia = 2.4; // [0:0.2:6]

// Depth of bullet tip relief well (mm)
bullet_tip_relief_depth = 2.0; // [0:0.2:8]

// Bullet nose shape profile (auto maps database token)
bullet_profile = "auto"; // [auto, rn_pistol, rn_rifle, fn, wc, swc, hp_pistol, hp_rifle, spire_point]

// Additional clearance for round-nose pistol bullets
include_rn_pistol = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for spire-point rifle bullets
include_rn_rifle = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for flat-nose bullets
include_fn = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for wadcutter bullets
include_wc = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for semi-wadcutter bullets
include_swc = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for pistol hollow point bullets
include_hp_pistol = 0; // [0:Disabled, 1:Enabled]

// Additional clearance for rifle hollow point bullets
include_hp_rifle = 0; // [0:Disabled, 1:Enabled]

// Honeycomb grip cell across-flats diameter (mm)
grip_pattern_size = 1.6; // [1.0:0.1:10.0]

// Honeycomb grip deboss depth (mm)
grip_pattern_depth = 0.4; // [0.1:0.05:1.2]

// Honeycomb grip cell wall line width (mm)
grip_pattern_line_width = 0.45; // [0.2:0.05:1.5]

// Stripper clip column gap and end clearance (mm)
stripper_clip_col_gap = 3.0; // [0:0.5:30]

// Extra row clearance for stripper clip end tabs (mm)
stripper_clip_row_clearance = 0.0; // [0:0.25:5]

// Custom stripper clip width (mm)
stripper_clip_custom_width = 12.0; // [8:0.5:25]

// Custom stripper clip thickness (mm)
stripper_clip_custom_thickness = 2.8; // [1:0.1:6]

// Stacking ring wall thickness (mm)
stacking_lip_width = 1.2; // [0.4:0.1:5]

// Stacking ring recess depth on box and lid (mm)
stacking_lip_height = 1.0; // [0.4:0.1:3]

// Stacking ring clearance on free sliding joint (mm)
stacking_lip_clearance = 0.3; // [0:0.01:0.6]

// Stacking ring clearance on glued interface (mm)
stacking_lip_glue_clearance = 0.10; // [0:0.01:0.4]

// Stacking ring lead-in taper angle (mm)
stacking_lip_lead_in = 0.4; // [0:0.05:1.5]

// Slices in stacking ring lead-in taper
stacking_lip_lead_steps = 4; // [1:1:12]

// Minimum outer solid plastic rib around stacking ring recess (mm)
stacking_lip_outer_min = 0.8; // [0.4:0.1:3]

// Thickness of sandpaper wrapped around lapping mandrel body (mm)
sandpaper_thickness = 0.3; // [0.2:0.05:2]

// Radial fit clearance under wrapped sandpaper (mm)
sandpaper_fit_clearance = 0.05; // [0:0.05:1]

// Tangential width of paper-holding kerf (mm)
lapping_slot_width = 1.0; // [1:0.25:8]

// Depth of sandpaper kerf slot (mm)
lapping_slot_depth = 3.0; // [2:0.25:10]

// Steel drive shank size across flats (1/4 in hex) (mm)
hex_shank_af = 6.35; // [4:0.05:12]

// Clearance for steel shank in socket (mm)
hex_shank_clearance = 0.20; // [0:0.01:0.4]

// Hex socket depth from rear face (mm)
hex_socket_depth = 16; // [4:1:60]


/* [Advanced Can Search and Plating] */

// Maximum rows in console ammo can fitment leaderboard
container_top_results_count = 20; // [1:1:30]

// Maximum rows per box to evaluate in search
container_max_rows = 20; // [2:1:40]

// Maximum columns per box to evaluate in search
container_max_columns = 30; // [2:1:40]

// Maximum rounds per box in search recommendation (0 = unlimited)
container_max_rounds_per_box = 500; // [0:5:500]

// Slack between ammo can walls and adjacent boxes (mm)
container_gap = 0.5; // [0:0.1:10]

// Fill leftover space with cross-turned boxes in search
container_pack_remainder = 1; // [0:Disabled, 1:Enabled]

// Search limit: max boxes along run axis
container_run_boxes = 4; // [1:1:8]

// Search limit: max boxes across run axis
container_cross_boxes = 4; // [1:1:6]

// Custom can: interior X (mm)
container_x = 0; // [0:1:2000]

// Custom can: interior Y (mm)
container_y = 0; // [0:1:2000]

// Custom can: interior height (mm, 0 = single layer)
container_z = 0; // [0:1:2000]

// Custom can: top interior X for trapezoidal draft (mm, 0 = rectangular)
container_trap_x = 0; // [0:1:2000]

// Custom can: top interior Y for trapezoidal draft (mm, 0 = rectangular)
container_trap_y = 0; // [0:1:2000]

// Custom can nominal wall thickness for preview mockup (mm)
container_wall = 2.0; // [0.5:0.5:5]

// Separation between parts on plated build plate (mm)
plate_gap = 5.0; // [0:0.5:30]

// Plating arrangement orientation
plate_layout = "auto"; // [auto, rows_y, rows_x]

// Number of sample cartridges drawn per axis in preview
preview_cartridge_count = 3; // [0:1:20]

// Render realistic cartridges with primer and extractor grooves
preview_cartridge_detail = 1; // [0:Disabled, 1:Enabled]

// Draw stripper clip holding sample cartridges in preview
preview_show_stripper_clip = 1; // [0:Disabled, 1:Enabled]

// Convert every advisory warning into hard assertion error
strict_checks = 0; // [0:Disabled, 1:Enabled]

// Global printer horizontal expansion offset folded into all cartridge cavities (mm)
global_print_clearance = 0.0; // [0:0.01:0.5]


/* [Hidden] */


// Evaluate fitment inside military/commercial ammo cans
container_check = true;

// Spatial container orientation for fitment analysis
container_orientation = 0; // [0: Upright, 1: On Side, 2: On End]

// Rear wall closure detent setback distance (mm, retained for preset compatibility)
closure_detent_setback = 1.4; // [0.4:0.1:4]

// -- Consolidated CSG Micro-Offsets & Overlaps --
// Base parameters in GUI/presets should use clean nominal dimensions without artificial epsilons.
// All CSG boolean overlaps and coplanar clearance offsets are consolidated here.
_csg_eps             = 0.01;  // Single-sided CSG through-cut overlap to prevent coplanar/non-manifold faces (mm)
_csg_eps2            = 0.02;  // Dual-sided CSG through-cut expansion (2 * _csg_eps, mm)
_csg_preview_emboss  = 0.01;  // Micro-emboss offset to prevent coplanar z-fighting in previews (mm)

// Consolidated base parameter fine-tuning offsets (applied downstream in Section 1)
_wall_thickness_offset = 0.0; // Micro-offset applied to outer wall thicknesses (mm)
_lid_clearance_offset  = 0.0; // Micro-offset applied to lid sliding clearance (mm)
_latch_travel_offset   = 0.0; // Micro-offset applied to locking latch travel (mm)

// Deboss art into bottom of base
watermark_enable = true;

// Bottom art type: logo (built-in Digital Front vector), text (maker text only), none
watermark_art = "logo"; // [logo, text, none]

// Built-in logo height (mm)
watermark_logo_size = 30.0; // [5:0.5:80]

// Maker text under the art
watermark_text = "SimplifyAndAddCoffee";

// Maker text cap height
watermark_text_size = 3.2; // [1:0.1:10]

// Gap between art and text
watermark_gap = 1.6; // [0:0.1:10]

// Deboss depth into the floor
watermark_depth = 0.4; // [0.2:0.05:2]

// Clear space kept inside wall
watermark_margin = 2.0; // [0:0.5:10]

// ============================================================

// Backward-compatibility shims for OpenSCAD < 2019.05 (Thingiverse Customizer engine)
function is_undef(v) = (v == undef);
function is_string(v) = (v != undef && v != true && v != false && v == str(v));
function is_list(v) = (v != undef && len(v) != undef && !is_string(v));

function _has_str(needle, haystack, idx = 0) =
    idx >= len(haystack) ? false :
    (haystack[idx] == needle ? true : _has_str(needle, haystack, idx + 1));

function _is_space_or_quote(c) =
    (c == " " || c == "\t" || c == "\"" || c == "'");

function _trim_start(s, i = 0) =
    i >= len(s) ? len(s) :
    _is_space_or_quote(s[i]) ? _trim_start(s, i + 1) : i;

function _trim_end(s, i) =
    i < 0 ? -1 :
    _is_space_or_quote(s[i]) ? _trim_end(s, i - 1) : i;

function _substr(s, start, end, cur = -1) =
    let(c = (cur == -1) ? start : cur)
    (start > end || c > end) ? "" :
    str(s[c], (c < end) ? _substr(s, start, end, c + 1) : "");

function trim_str(s) =
    !is_string(s) ? "" :
    let(start = _trim_start(s), end = _trim_end(s, len(s) - 1))
    (start > end) ? "" : _substr(s, start, end);

// ============================================================
//  EMBEDDED LIBRARIES
// ============================================================


function cartridge(
    // -- identity ----------------------------------------------
    name, headspace_type,
    // -- case body ---------------------------------------------
    base_diameter, case_length,
    case_head_thickness = 1.27, body_taper = 0,
    // -- rim / belt --------------------------------------------
    rim_diameter = undef, rim_thickness = undef,
    // -- shoulder / neck (bottleneck only) ---------------------
    shoulder_diameter = undef, shoulder_length = undef, shoulder_angle = undef,
    neck_diameter = undef, neck_length = undef,
    // -- bullet ------------------------------------------------
    bullet_diameter, bullet_nose_profile = "RN", col,
    // -- #9 detail-preview fields (all optional) ---------------
    extraction_groove_depth = undef,
    extraction_groove_width = undef,
    extraction_groove_z     = undef,
    cannelure_z             = undef,
    primer_diameter         = undef,
    primer_depth            = 0.7,
    case_color              = undef,
    bullet_color            = undef
) = [
    // positional slots 0-15: identical layout to original -- existing
    // accessor indices and all main-script logic unchanged.
    name, headspace_type,
    base_diameter, case_length, case_head_thickness, body_taper,
    rim_diameter, rim_thickness,
    shoulder_diameter, shoulder_length, shoulder_angle,
    neck_diameter, neck_length,
    bullet_diameter, bullet_nose_profile, col,
    // slots 16-23: new optional detail-preview fields appended at end.
    extraction_groove_depth,
    extraction_groove_width,
    extraction_groove_z,
    cannelure_z,
    primer_diameter,
    primer_depth,
    case_color,
    bullet_color
];

// -- Core accessor indices (unchanged from original) ----------------------
_C_NAME = 0; _C_HEADSPACE_TYPE = 1; _C_BASE_DIAM = 2; _C_CASE_LEN = 3;
_C_HEAD_THICKNESS = 4; _C_BODY_TAPER = 5; _C_RIM_DIAM = 6; _C_RIM_THICKNESS = 7;
_C_SHOULDER_DIAM = 8; _C_SHOULDER_LEN = 9; _C_SHOULDER_ANGLE = 10;
_C_NECK_DIAM = 11; _C_NECK_LEN = 12; _C_BULLET_DIAM = 13;
_C_BULLET_NOSE = 14; _C_COL = 15;

// -- Detail-preview accessor indices (new, slots 16-23) -------------------
_C_EG_DEPTH  = 16;   // extraction_groove_depth
_C_EG_WIDTH  = 17;   // extraction_groove_width
_C_EG_Z      = 18;   // extraction_groove_z
_C_CANN_Z    = 19;   // cannelure_z
_C_PRIMER_D  = 20;   // primer_diameter
_C_PRIMER_DEP= 21;   // primer_depth
_C_CASE_COL  = 22;   // case_color
_C_BULL_COL  = 23;   // bullet_color

// -- Core accessors (unchanged) -------------------------------------------
function cart_name(c)              = c[_C_NAME];
function cart_headspace_type(c)    = c[_C_HEADSPACE_TYPE];
function cart_base_diameter(c)     = c[_C_BASE_DIAM];
function cart_case_length(c)       = c[_C_CASE_LEN];
function cart_head_thickness(c)    = c[_C_HEAD_THICKNESS];
function cart_body_taper(c)        = c[_C_BODY_TAPER];
function cart_rim_diameter(c)      = c[_C_RIM_DIAM];
function cart_rim_thickness(c)     = c[_C_RIM_THICKNESS];
function cart_shoulder_diameter(c) = c[_C_SHOULDER_DIAM];
function cart_shoulder_length(c)   = c[_C_SHOULDER_LEN];
function cart_shoulder_angle(c)    = c[_C_SHOULDER_ANGLE];
function cart_neck_diameter(c)     = c[_C_NECK_DIAM];
function cart_neck_length(c)       = c[_C_NECK_LEN];
function cart_bullet_diameter(c)   = c[_C_BULLET_DIAM];
function cart_bullet_nose(c)       = c[_C_BULLET_NOSE];
function cart_col(c)               = c[_C_COL];

// -- Detail-preview accessors (new) ---------------------------------------
function cart_eg_depth(c)    = c[_C_EG_DEPTH];
function cart_eg_width(c)    = c[_C_EG_WIDTH];
function cart_eg_z(c)        = c[_C_EG_Z];
function cart_cannelure_z(c) = c[_C_CANN_Z];
function cart_primer_d(c)    = c[_C_PRIMER_D];
function cart_primer_dep(c)  = c[_C_PRIMER_DEP];
function cart_case_color(c)  = c[_C_CASE_COL];
function cart_bullet_color(c)= c[_C_BULL_COL];

// -- Derived helpers (unchanged) -------------------------------------------
function cart_is_bottleneck(c) = !is_undef(cart_neck_diameter(c));
function cart_is_rimmed(c)     = !is_undef(cart_rim_diameter(c));

// -- Fallback accessors for #9 (safe even when fields are undef) -----------
// Returns estimated primer diameter if not explicitly stored.
function cart_primer_d_eff(c)  =
    is_undef(cart_primer_d(c)) ? cart_bullet_diameter(c) * 0.45 : cart_primer_d(c);
// Returns estimated extraction groove z if not stored (2 mm from base).
function cart_eg_z_eff(c) =
    is_undef(cart_eg_z(c)) ? 2.0 : cart_eg_z(c);
// Returns case color, defaulting to Brass.
function cart_case_color_eff(c) =
    is_undef(cart_case_color(c)) ? "Brass" : cart_case_color(c);
// Returns bullet color, defaulting to Copper.
function cart_bullet_color_eff(c) =
    is_undef(cart_bullet_color(c)) ? "Copper" : cart_bullet_color(c);

function _cart_get_raw(clean, db, i = 0) =
    i >= len(db) ? undef :
    (db[i][_C_NAME][0] == clean || _has_str(clean, db[i][_C_NAME])) ? db[i] :
    _cart_get_raw(clean, db, i + 1);

function cart_get(search_name, db = CARTRIDGE_DB, i = 0) =
    let(clean = trim_str(search_name))
    (clean == "" || clean == "None") ? undef :
    _cart_get_raw(clean, db, i);

// ============================================================
//  MASTER DATABASE -- cart_get() searches by name[0]
//  Order: .NNN names ASCII, then metric names by bore. Keep it.
// ============================================================

CARTRIDGE_DB = [

// -- .17 -----------------------------------------------------
cartridge(name = [".17 HM2", ".17 Mach 2"], headspace_type = "rimfire",
    base_diameter = 5.74, case_length = 18.14, case_head_thickness = 0.25,
    rim_diameter = 6.99, rim_thickness = 1.02,
    bullet_diameter = 4.37, bullet_nose_profile = "HP", col = 25.40),

cartridge(name = [".17 HMR", "Hornady Magnum Rimfire"], headspace_type = "rimfire",
    base_diameter = 6.05, case_length = 26.87, case_head_thickness = 0.25,
    rim_diameter = 7.26, rim_thickness = 1.02,
    bullet_diameter = 4.37, bullet_nose_profile = "HP", col = 34.26),

cartridge(name = [".17 Remington"], headspace_type = "rimless",
    base_diameter = 9.55, case_length = 45.62, body_taper = 0.45,
    shoulder_diameter = 9.04, shoulder_angle = 23.0,
    neck_diameter = 5.05, neck_length = 6.0,
    bullet_diameter = 4.37, bullet_nose_profile = "HP", col = 54.61),

// -- .20 / .21 -----------------------------------------------
cartridge(name = [".204 Ruger"], headspace_type = "rimless",
    base_diameter = 9.56, case_length = 46.99, body_taper = 0.45,
    shoulder_diameter = 9.14, shoulder_angle = 30.0,
    neck_diameter = 5.87, neck_length = 6.0,
    bullet_diameter = 5.18, bullet_nose_profile = "HP", col = 57.40),

cartridge(name = [".218 Bee"], headspace_type = "rimmed",
    base_diameter = 8.86, case_length = 34.16,
    rim_diameter = 10.36, rim_thickness = 1.65,
    shoulder_diameter = 8.36, shoulder_angle = 15.0,
    neck_diameter = 6.15, neck_length = 6.4,
    bullet_diameter = 5.69, bullet_nose_profile = "HP", col = 42.67),   // ~col

// -- .22 -----------------------------------------------------
cartridge(name = [".22 Hornet"], headspace_type = "rimmed",
    base_diameter = 7.57, case_length = 35.64,
    rim_diameter = 8.89, rim_thickness = 1.65,
    shoulder_diameter = 7.01, shoulder_angle = 6.0,   // ~angle, very shallow
    neck_diameter = 6.17, neck_length = 6.0,
    bullet_diameter = 5.69, bullet_nose_profile = "HP", col = 43.76),

cartridge(name = [".22 LR", ".22 Long Rifle"], headspace_type = "rimfire",
    base_diameter = 5.74, case_length = 15.57, case_head_thickness = 0.25,
    rim_diameter = 7.06, rim_thickness = 1.27,
    bullet_diameter = 5.72, bullet_nose_profile = "RN", col = 25.40),

cartridge(name = [".22 Short"], headspace_type = "rimfire",
    base_diameter = 5.74, case_length = 10.69, case_head_thickness = 0.25,
    rim_diameter = 7.06, rim_thickness = 1.02,
    bullet_diameter = 5.64, bullet_nose_profile = "RN", col = 17.65),

cartridge(name = [".22 WMR", ".22 Magnum"], headspace_type = "rimfire",
    base_diameter = 6.15, case_length = 26.80, case_head_thickness = 0.25,
    rim_diameter = 7.47, rim_thickness = 1.27,
    bullet_diameter = 5.69, bullet_nose_profile = "HP", col = 34.29),

cartridge(name = [".22 WRF", ".22 Rem Special"], headspace_type = "rimfire",
    base_diameter = 6.15, case_length = 24.51, case_head_thickness = 0.25,
    rim_diameter = 7.47, rim_thickness = 1.14,
    bullet_diameter = 5.69, bullet_nose_profile = "FP", col = 29.97),

cartridge(name = [".22-250 Remington"], headspace_type = "rimless",
    base_diameter = 11.91, case_length = 48.56, body_taper = 0.45,
    shoulder_diameter = 10.52, shoulder_angle = 28.0,   // ~shoulder (.250 Sav parent)
    neck_diameter = 6.45, neck_length = 5.1,
    bullet_diameter = 5.69, bullet_nose_profile = "HP", col = 59.69),

cartridge(name = [".220 Swift"], headspace_type = "semi_rimmed",
    base_diameter = 11.30, case_length = 56.01,
    rim_diameter = 12.01, rim_thickness = 1.14,          // ~rim thickness
    shoulder_diameter = 10.21, shoulder_angle = 21.0,
    neck_diameter = 6.60, neck_length = 6.1,
    bullet_diameter = 5.69, bullet_nose_profile = "SP", col = 65.53),

cartridge(name = [".222 Remington"], headspace_type = "rimless",
    base_diameter = 9.55, case_length = 43.18, body_taper = 0.45,
    shoulder_diameter = 9.07, shoulder_angle = 23.0,
    neck_diameter = 6.43, neck_length = 6.1,
    bullet_diameter = 5.69, bullet_nose_profile = "SP", col = 54.10),

cartridge(name = [".223 Remington"], headspace_type = "rimless",
    base_diameter = 9.55, case_length = 44.70, body_taper = 0.57,
    shoulder_diameter = 8.99, shoulder_angle = 23.0,
    neck_diameter = 6.43, neck_length = 4.6,
    bullet_diameter = 5.69, bullet_nose_profile = "SP", col = 57.40),

cartridge(name = [".224 Valkyrie"], headspace_type = "rimless",
    base_diameter = 10.69, case_length = 40.64, body_taper = 0.30,
    shoulder_diameter = 10.36, shoulder_angle = 30.0,
    neck_diameter = 6.50, neck_length = 5.3,
    bullet_diameter = 5.69, bullet_nose_profile = "BT", col = 57.40),

// -- .24 / .25 -----------------------------------------------
cartridge(name = [".243 Winchester"], headspace_type = "rimless",
    base_diameter = 11.96, case_length = 51.94, body_taper = 0.46,
    shoulder_diameter = 11.53, shoulder_angle = 20.0,
    neck_diameter = 7.01, neck_length = 6.1,
    bullet_diameter = 6.17, bullet_nose_profile = "SP", col = 68.83),

cartridge(name = [".25 ACP", "6.35mm Browning"], headspace_type = "semi_rimmed",
    base_diameter = 7.06, case_length = 15.62, case_head_thickness = 1.02,
    rim_diameter = 7.67, rim_thickness = 1.14,
    bullet_diameter = 6.38, bullet_nose_profile = "FMJ", col = 23.11),

cartridge(name = [".25-06 Remington"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 63.35,
    shoulder_diameter = 11.20, shoulder_angle = 17.5,
    neck_diameter = 7.37, neck_length = 7.6,
    bullet_diameter = 6.53, bullet_nose_profile = "SP", col = 82.55),

cartridge(name = [".25-20 Winchester", "25-20 WCF"], headspace_type = "rimmed",
    base_diameter = 8.86, case_length = 33.78, body_taper = 1.00,
    rim_diameter = 10.36, rim_thickness = 1.65,
    bullet_diameter = 6.55, bullet_nose_profile = "FP", col = 40.44),

// -- .27 -----------------------------------------------------
cartridge(name = [".270 Winchester"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 64.52, body_taper = 0.46,
    shoulder_diameter = 11.20, shoulder_angle = 17.5,
    neck_diameter = 7.82, neck_length = 7.9,
    bullet_diameter = 7.04, bullet_nose_profile = "SP", col = 84.84),

cartridge(name = [".277 SIG Fury", ".277 Fury"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 51.18, body_taper = 0.30,
    shoulder_diameter = 11.71, shoulder_angle = 30.0,
    neck_diameter = 7.87, neck_length = 6.9,
    bullet_diameter = 7.04, bullet_nose_profile = "BT", col = 71.76),

// -- .30 -----------------------------------------------------
cartridge(name = [".30 Carbine", "7.62x33mm"], headspace_type = "rimless",
    base_diameter = 8.99, case_length = 32.77, body_taper = 0.50,
    bullet_diameter = 7.82, bullet_nose_profile = "FMJ", col = 41.91),

cartridge(name = [".30 Luger", "7.65x21mm Para"], headspace_type = "rimless",
    base_diameter = 9.93, case_length = 21.59, case_head_thickness = 1.14,
    shoulder_diameter = 9.93, shoulder_angle = 30.0,
    neck_diameter = 8.43, neck_length = 3.0,
    bullet_diameter = 7.85, bullet_nose_profile = "FMJ", col = 29.85),

cartridge(name = [".30 Super Carry"], headspace_type = "rimless",
    base_diameter = 8.64, case_length = 21.01, case_head_thickness = 1.14,
    body_taper = 0.30,
    bullet_diameter = 7.95, bullet_nose_profile = "FMJ", col = 29.21),   // ~col

cartridge(name = [".30-06 Springfield"], headspace_type = "rimless",
    base_diameter = 11.96, case_length = 63.35,
    shoulder_diameter = 11.20, shoulder_angle = 17.5,
    neck_diameter = 8.64, neck_length = 7.6,
    bullet_diameter = 7.82, bullet_nose_profile = "FMJ", col = 84.84),

cartridge(name = [".30-30 Winchester", "30 WCF"], headspace_type = "rimmed",
    base_diameter = 10.72, case_length = 51.79,
    rim_diameter = 12.85, rim_thickness = 1.60,
    shoulder_diameter = 10.19, shoulder_angle = 15.0,   // ~shoulder (.32 Win Spl parent)
    neck_diameter = 8.38, neck_length = 7.6,
    bullet_diameter = 7.82, bullet_nose_profile = "FP", col = 64.77),

cartridge(name = [".30-40 Krag"], headspace_type = "rimmed",
    base_diameter = 11.61, case_length = 58.78,
    rim_diameter = 13.84, rim_thickness = 1.63,
    shoulder_diameter = 10.74, shoulder_angle = 20.0,
    neck_diameter = 8.59, neck_length = 7.6,
    bullet_diameter = 7.82, bullet_nose_profile = "SP", col = 78.46),

cartridge(name = [".300 Blackout", "300 AAC BLK"], headspace_type = "rimless",
    base_diameter = 9.55, case_length = 34.75, body_taper = 0.57,
    shoulder_diameter = 9.14, shoulder_angle = 30.0,
    neck_diameter = 8.48, neck_length = 4.6,
    bullet_diameter = 7.82, bullet_nose_profile = "FMJ", col = 57.40),

cartridge(name = [".300 PRC"], headspace_type = "rimless",
    base_diameter = 13.51, case_length = 65.53, body_taper = 0.30,
    shoulder_diameter = 13.15, shoulder_angle = 30.0,
    neck_diameter = 8.64, neck_length = 7.4,
    bullet_diameter = 7.82, bullet_nose_profile = "BT", col = 93.98),

cartridge(name = [".300 Win Mag"], headspace_type = "belted",
    base_diameter = 13.03, case_length = 66.55, body_taper = 0.50,
    rim_diameter = 13.51, rim_thickness = 1.27,   // belt: diameter is what counts
    shoulder_diameter = 12.42, shoulder_angle = 25.0,
    neck_diameter = 8.61, neck_length = 7.1,
    bullet_diameter = 7.82, bullet_nose_profile = "BT", col = 84.84),

cartridge(name = [".303 British"], headspace_type = "rimmed",
    base_diameter = 11.68, case_length = 56.44, body_taper = 0.60,
    rim_diameter = 13.72, rim_thickness = 1.63,
    shoulder_diameter = 10.19, shoulder_angle = 17.0,
    neck_diameter = 8.64, neck_length = 8.0,
    bullet_diameter = 7.92, bullet_nose_profile = "FMJ", col = 78.11),

cartridge(name = [".308 Winchester", "7.62x51mm NATO"], headspace_type = "rimless",
    base_diameter = 11.96, case_length = 51.18, body_taper = 0.76,
    shoulder_diameter = 11.53, shoulder_angle = 20.0,
    neck_diameter = 8.72, neck_length = 7.6,
    bullet_diameter = 7.82, bullet_nose_profile = "FMJ", col = 71.12),

// -- .32 -----------------------------------------------------
cartridge(name = [".32 ACP", "7.65x17mm Browning"], headspace_type = "semi_rimmed",
    base_diameter = 8.56, case_length = 17.27, case_head_thickness = 1.02,
    rim_diameter = 9.09, rim_thickness = 1.14,
    bullet_diameter = 7.92, bullet_nose_profile = "FMJ", col = 24.99),

cartridge(name = [".32 H&R Magnum"], headspace_type = "rimmed",
    base_diameter = 8.56, case_length = 27.31, case_head_thickness = 1.07,
    rim_diameter = 9.53, rim_thickness = 1.14,
    bullet_diameter = 7.92, bullet_nose_profile = "FP", col = 34.29),

cartridge(name = [".32 S&W Long"], headspace_type = "rimmed",
    base_diameter = 8.56, case_length = 23.37, case_head_thickness = 0.99,
    rim_diameter = 9.53, rim_thickness = 1.14,
    bullet_diameter = 7.92, bullet_nose_profile = "WC", col = 32.51),

cartridge(name = [".32 Winchester Special"], headspace_type = "rimmed",
    base_diameter = 10.72, case_length = 51.82,
    rim_diameter = 12.85, rim_thickness = 1.60,
    shoulder_diameter = 10.19, shoulder_angle = 15.0,
    neck_diameter = 8.71, neck_length = 7.6,
    bullet_diameter = 8.15, bullet_nose_profile = "FP", col = 65.15),

cartridge(name = [".32-20 Winchester", "32-20 WCF"], headspace_type = "rimmed",
    base_diameter = 8.97, case_length = 33.40, body_taper = 1.00,
    rim_diameter = 10.36, rim_thickness = 1.60,
    bullet_diameter = 7.92, bullet_nose_profile = "FP", col = 40.44),

cartridge(name = [".327 Federal Magnum"], headspace_type = "rimmed",
    base_diameter = 8.56, case_length = 30.48, case_head_thickness = 1.07,
    rim_diameter = 9.53, rim_thickness = 1.14,
    bullet_diameter = 7.92, bullet_nose_profile = "FP", col = 37.34),

// -- .33 / .34 -----------------------------------------------
cartridge(name = [".338 Lapua Magnum"], headspace_type = "rimless",
    base_diameter = 14.91, case_length = 69.19, case_head_thickness = 1.53,
    shoulder_diameter = 13.82, shoulder_angle = 30.0,
    neck_diameter = 9.45, neck_length = 9.4,
    bullet_diameter = 8.59, bullet_nose_profile = "BT", col = 93.50),

cartridge(name = [".338 Win Mag"], headspace_type = "belted",
    base_diameter = 13.03, case_length = 63.50, body_taper = 0.50,
    rim_diameter = 13.51, rim_thickness = 1.27,
    shoulder_diameter = 12.47, shoulder_angle = 25.0,
    neck_diameter = 9.37, neck_length = 6.9,
    bullet_diameter = 8.59, bullet_nose_profile = "SP", col = 84.84),

cartridge(name = [".348 Winchester"], headspace_type = "rimmed",
    base_diameter = 14.05, case_length = 57.28,
    rim_diameter = 15.49, rim_thickness = 1.65,
    shoulder_diameter = 12.32, shoulder_angle = 15.0,   // ~shoulder
    neck_diameter = 9.63, neck_length = 8.0,
    bullet_diameter = 8.84, bullet_nose_profile = "FP", col = 70.99),

// -- .35 -----------------------------------------------------
cartridge(name = [".35 Remington"], headspace_type = "rimless",
    base_diameter = 11.63, case_length = 48.77,
    shoulder_diameter = 10.29, shoulder_angle = 23.0,   // ~shoulder
    neck_diameter = 9.75, neck_length = 7.6,
    bullet_diameter = 9.09, bullet_nose_profile = "SP", col = 64.14),

cartridge(name = [".35 Whelen"], headspace_type = "rimless",
    base_diameter = 11.99, case_length = 63.35,
    shoulder_diameter = 11.20, shoulder_angle = 17.5,
    neck_diameter = 9.78, neck_length = 7.6,
    bullet_diameter = 9.09, bullet_nose_profile = "SP", col = 84.84),

cartridge(name = [".350 Legend"], headspace_type = "rebated",
    base_diameter = 9.91, case_length = 43.43,
    rim_diameter = 9.60, rim_thickness = 1.14,   // rebated to the .223 bolt face
    bullet_diameter = 9.07, bullet_nose_profile = "FP", col = 57.40),

cartridge(name = [".357 Magnum"], headspace_type = "rimmed",
    base_diameter = 9.63, case_length = 32.77, case_head_thickness = 1.07,
    rim_diameter = 11.18, rim_thickness = 1.45,
    bullet_diameter = 9.07, bullet_nose_profile = "HP", col = 40.39),

cartridge(name = [".357 Maximum", ".357 Rem Max"], headspace_type = "rimmed",
    base_diameter = 9.63, case_length = 40.77, case_head_thickness = 1.07,
    rim_diameter = 11.18, rim_thickness = 1.45,
    bullet_diameter = 9.07, bullet_nose_profile = "FP", col = 50.55),

cartridge(name = [".357 SIG"], headspace_type = "rimless",
    base_diameter = 10.77, case_length = 21.97,
    shoulder_diameter = 10.77, shoulder_angle = 20.0,
    neck_diameter = 9.68, neck_length = 3.0,
    bullet_diameter = 9.02, bullet_nose_profile = "FMJ", col = 28.96),

// -- .37 / .38 -----------------------------------------------
cartridge(name = [".375 H&H Magnum"], headspace_type = "belted",
    base_diameter = 13.03, case_length = 72.39, body_taper = 0.50,
    rim_diameter = 13.51, rim_thickness = 1.27,
    shoulder_diameter = 11.38, shoulder_angle = 8.5,
    neck_diameter = 10.26, neck_length = 8.9,
    bullet_diameter = 9.53, bullet_nose_profile = "SP", col = 91.44),

cartridge(name = [".38 S&W", "38 Colt New Police"], headspace_type = "rimmed",
    base_diameter = 9.83, case_length = 19.69, case_head_thickness = 0.99,
    rim_diameter = 11.18, rim_thickness = 1.14,
    bullet_diameter = 9.17, bullet_nose_profile = "RN", col = 31.50),

cartridge(name = [".38 Special"], headspace_type = "rimmed",
    base_diameter = 9.63, case_length = 29.34, case_head_thickness = 0.99,
    rim_diameter = 11.18, rim_thickness = 1.45,
    bullet_diameter = 9.07, bullet_nose_profile = "RN", col = 39.37),

cartridge(name = [".38 Super Auto", ".38 Super +P"], headspace_type = "semi_rimmed",
    base_diameter = 9.78, case_length = 22.73, case_head_thickness = 1.14,
    rim_diameter = 10.31, rim_thickness = 1.14,
    bullet_diameter = 9.04, bullet_nose_profile = "FMJ", col = 32.51),

cartridge(name = [".38-40 Winchester", "38-40 WCF"], headspace_type = "rimmed",
    base_diameter = 11.81, case_length = 33.02, body_taper = 1.00,
    rim_diameter = 13.21, rim_thickness = 1.60,
    bullet_diameter = 10.19, bullet_nose_profile = "FP", col = 40.39),

cartridge(name = [".38-55 Winchester"], headspace_type = "rimmed",
    base_diameter = 10.69, case_length = 52.96, body_taper = 1.00,
    rim_diameter = 12.85, rim_thickness = 1.60,
    bullet_diameter = 9.58, bullet_nose_profile = "FP", col = 63.75),

cartridge(name = [".380 ACP", "9x17mm"], headspace_type = "rimless",
    base_diameter = 9.50, case_length = 17.27, case_head_thickness = 1.14,
    body_taper = 0.40,
    bullet_diameter = 9.02, bullet_nose_profile = "FMJ", col = 24.99),

// -- .40 / .41 -----------------------------------------------
cartridge(name = [".40 S&W"], headspace_type = "rimless",
    base_diameter = 10.77, case_length = 21.59, body_taper = 0.30,
    bullet_diameter = 10.16, bullet_nose_profile = "FMJ", col = 28.83),

cartridge(name = [".400 Legend"], headspace_type = "rebated",
    base_diameter = 11.18, case_length = 41.91,
    rim_diameter = 10.72, rim_thickness = 1.14,
    bullet_diameter = 10.19, bullet_nose_profile = "FP", col = 57.40),

cartridge(name = [".405 Winchester"], headspace_type = "rimmed",
    base_diameter = 11.71, case_length = 65.61, body_taper = 1.00,
    rim_diameter = 13.79, rim_thickness = 1.78,
    bullet_diameter = 10.46, bullet_nose_profile = "SP", col = 80.65),

cartridge(name = [".41 Remington Magnum"], headspace_type = "rimmed",
    base_diameter = 11.02, case_length = 32.77,
    rim_diameter = 12.50, rim_thickness = 1.52,
    bullet_diameter = 10.41, bullet_nose_profile = "FP", col = 40.39),

cartridge(name = [".416 Rigby"], headspace_type = "rimless",
    base_diameter = 14.96, case_length = 73.66, case_head_thickness = 1.53,
    shoulder_diameter = 13.72, shoulder_angle = 45.0,   // ~shoulder and angle
    neck_diameter = 11.33, neck_length = 8.0,
    bullet_diameter = 10.57, bullet_nose_profile = "SP", col = 95.25),

// -- .44 -----------------------------------------------------
cartridge(name = [".44 Magnum"], headspace_type = "rimmed",
    base_diameter = 11.61, case_length = 32.64,
    rim_diameter = 13.06, rim_thickness = 1.52,
    bullet_diameter = 10.90, bullet_nose_profile = "HP", col = 40.89),

cartridge(name = [".44 Special"], headspace_type = "rimmed",
    base_diameter = 11.61, case_length = 29.46, case_head_thickness = 1.14,
    rim_diameter = 13.06, rim_thickness = 1.52,
    bullet_diameter = 10.90, bullet_nose_profile = "RN", col = 41.02),

cartridge(name = [".44-40 Winchester", "44 WCF"], headspace_type = "rimmed",
    base_diameter = 11.96, case_length = 33.27, body_taper = 1.00,
    rim_diameter = 13.34, rim_thickness = 1.60,
    bullet_diameter = 10.85, bullet_nose_profile = "FP", col = 40.44),   // ~col

cartridge(name = [".444 Marlin"], headspace_type = "rimmed",
    base_diameter = 11.96, case_length = 56.52, body_taper = 0.50,
    rim_diameter = 13.06, rim_thickness = 1.65,
    bullet_diameter = 10.90, bullet_nose_profile = "FP", col = 64.77),

// -- .45 -----------------------------------------------------
cartridge(name = [".45 ACP"], headspace_type = "rimless",
    base_diameter = 12.09, case_length = 22.81, case_head_thickness = 1.32,
    body_taper = 0.40,
    bullet_diameter = 11.46, bullet_nose_profile = "FMJ", col = 32.39),

cartridge(name = [".45 Auto Rim"], headspace_type = "rimmed",
    base_diameter = 11.96, case_length = 22.86,
    rim_diameter = 13.08, rim_thickness = 2.26,   // ~thick rim replaces the clip
    bullet_diameter = 11.48, bullet_nose_profile = "RN", col = 32.13),

cartridge(name = [".45 Colt", ".45 Long Colt"], headspace_type = "rimmed",
    base_diameter = 12.19, case_length = 32.64, case_head_thickness = 1.14,
    rim_diameter = 13.00, rim_thickness = 1.52,
    bullet_diameter = 11.48, bullet_nose_profile = "FP", col = 40.64),

cartridge(name = [".45 GAP", ".45 Glock"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 19.18, case_head_thickness = 1.57,
    bullet_diameter = 11.46, bullet_nose_profile = "FMJ", col = 27.18),

cartridge(name = [".45 Schofield", ".45 S&W"], headspace_type = "rimmed",
    base_diameter = 12.12, case_length = 27.94,
    rim_diameter = 13.26, rim_thickness = 1.52,
    bullet_diameter = 11.53, bullet_nose_profile = "RN", col = 36.32),

cartridge(name = [".45 Win Mag"], headspace_type = "rimless",
    base_diameter = 12.09, case_length = 30.43, case_head_thickness = 1.40,
    bullet_diameter = 11.48, bullet_nose_profile = "FMJ", col = 40.01),

cartridge(name = [".45-70 Government"], headspace_type = "rimmed",
    base_diameter = 12.83, case_length = 53.47, body_taper = 0.50,
    rim_diameter = 15.44, rim_thickness = 1.78,
    bullet_diameter = 11.63, bullet_nose_profile = "FP", col = 64.77),

cartridge(name = [".450 Bushmaster"], headspace_type = "rebated",
    base_diameter = 12.70, case_length = 43.18,
    rim_diameter = 12.01, rim_thickness = 1.24,   // rebated to .308 bolt face
    bullet_diameter = 11.48, bullet_nose_profile = "FP", col = 57.40),

cartridge(name = [".454 Casull"], headspace_type = "rimmed",
    base_diameter = 12.19, case_length = 35.13, case_head_thickness = 1.52,
    rim_diameter = 13.00, rim_thickness = 1.45,
    bullet_diameter = 11.48, bullet_nose_profile = "HP", col = 44.96),

cartridge(name = [".458 SOCOM"], headspace_type = "rebated",
    base_diameter = 13.74, case_length = 40.01,
    rim_diameter = 12.01, rim_thickness = 1.04,
    shoulder_diameter = 13.49, shoulder_angle = 30.0,
    neck_diameter = 12.32, neck_length = 6.0,
    bullet_diameter = 11.63, bullet_nose_profile = "FP", col = 57.40),

cartridge(name = [".458 Win Mag"], headspace_type = "belted",
    base_diameter = 13.03, case_length = 63.50, body_taper = 0.50,
    rim_diameter = 13.51, rim_thickness = 1.27,
    bullet_diameter = 11.63, bullet_nose_profile = "SP", col = 84.84),

cartridge(name = [".460 S&W Magnum"], headspace_type = "rimmed",
    base_diameter = 12.14, case_length = 45.72, case_head_thickness = 1.52,
    rim_diameter = 13.21, rim_thickness = 1.52,
    bullet_diameter = 11.48, bullet_nose_profile = "HP", col = 58.42),

// -- .47 / .48 -----------------------------------------------
cartridge(name = [".470 Nitro Express"], headspace_type = "rimmed",
    base_diameter = 14.55, case_length = 82.55, body_taper = 0.50,
    rim_diameter = 16.64, rim_thickness = 1.78,
    bullet_diameter = 12.04, bullet_nose_profile = "SP", col = 101.09),

cartridge(name = [".475 Linebaugh"], headspace_type = "rimmed",
    base_diameter = 12.80, case_length = 35.56,
    rim_diameter = 13.72, rim_thickness = 1.52,
    bullet_diameter = 12.07, bullet_nose_profile = "FP", col = 44.96),

cartridge(name = [".480 Ruger"], headspace_type = "rimmed",
    base_diameter = 12.80, case_length = 32.64,
    rim_diameter = 13.72, rim_thickness = 1.52,
    bullet_diameter = 12.07, bullet_nose_profile = "HP", col = 41.91),

// -- .50 and up ----------------------------------------------
cartridge(name = [".50 AE", ".50 Action Express"], headspace_type = "rebated",
    base_diameter = 13.89, case_length = 32.64, case_head_thickness = 1.40,
    rim_diameter = 13.06, rim_thickness = 1.24,   // rebated to the .44 Mag bolt face
    bullet_diameter = 12.70, bullet_nose_profile = "HP", col = 40.89),

cartridge(name = [".50 Beowulf"], headspace_type = "rebated",
    base_diameter = 13.59, case_length = 41.91,
    rim_diameter = 11.30, rim_thickness = 1.14,
    bullet_diameter = 12.70, bullet_nose_profile = "FP", col = 53.98),

cartridge(name = [".50-70 Government"], headspace_type = "rimmed",
    base_diameter = 14.35, case_length = 44.45, body_taper = 0.50,
    rim_diameter = 16.76, rim_thickness = 1.78,
    bullet_diameter = 13.08, bullet_nose_profile = "FP", col = 57.15),

cartridge(name = [".50-140 Sharps"], headspace_type = "rimmed",
    base_diameter = 13.99, case_length = 82.55, body_taper = 0.50,
    rim_diameter = 16.56, rim_thickness = 1.78,
    bullet_diameter = 13.00, bullet_nose_profile = "FP", col = 100.33),

cartridge(name = [".500 Linebaugh"], headspace_type = "rimmed",
    base_diameter = 14.05, case_length = 35.69,
    rim_diameter = 15.49, rim_thickness = 1.65,
    bullet_diameter = 12.95, bullet_nose_profile = "FP", col = 44.58),

cartridge(name = [".500 S&W Magnum"], headspace_type = "rimmed",
    base_diameter = 13.36, case_length = 41.28, case_head_thickness = 1.65,
    rim_diameter = 14.12, rim_thickness = 1.65,
    bullet_diameter = 12.70, bullet_nose_profile = "HP", col = 58.42),

cartridge(name = [".577 Nitro Express"], headspace_type = "rimmed",
    base_diameter = 16.76, case_length = 76.20, body_taper = 0.50,
    rim_diameter = 19.00, rim_thickness = 1.78,
    bullet_diameter = 14.86, bullet_nose_profile = "SP", col = 93.98),

// -- metric --------------------------------------------------
cartridge(name = ["4.6x30mm", "HK MP7"], headspace_type = "rimless",
    base_diameter = 8.03, case_length = 30.51, case_head_thickness = 1.14,
    shoulder_diameter = 7.95, shoulder_angle = 30.0,
    neck_diameter = 5.31, neck_length = 4.0,
    bullet_diameter = 4.65, bullet_nose_profile = "FMJ", col = 38.51),

cartridge(name = ["5.56x45mm", "NATO / .223 Rem"], headspace_type = "rimless",
    base_diameter = 9.58, case_length = 44.70, body_taper = 0.57,
    shoulder_diameter = 8.99, shoulder_angle = 23.0,
    neck_diameter = 6.43, neck_length = 4.6,
    bullet_diameter = 5.69, bullet_nose_profile = "FMJ", col = 57.40),

cartridge(name = ["5.7x28mm", "FN P90 / Five-seveN"], headspace_type = "rebated",
    base_diameter = 7.92, case_length = 28.90,
    rim_diameter = 7.80, rim_thickness = 1.14,
    shoulder_diameter = 7.90, shoulder_angle = 30.0,
    neck_diameter = 6.38, neck_length = 4.8,
    bullet_diameter = 5.70, bullet_nose_profile = "FMJ", col = 40.49),

cartridge(name = ["6mm ARC"], headspace_type = "rimless",
    base_diameter = 11.20, case_length = 37.85, body_taper = 0.30,
    shoulder_diameter = 10.92, shoulder_angle = 30.0,
    neck_diameter = 6.96, neck_length = 6.0,
    bullet_diameter = 6.17, bullet_nose_profile = "BT", col = 57.40),

cartridge(name = ["6mm Creedmoor"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 48.77, body_taper = 0.30,
    shoulder_diameter = 11.78, shoulder_angle = 30.0,
    neck_diameter = 7.04, neck_length = 6.2,
    bullet_diameter = 6.17, bullet_nose_profile = "BT", col = 71.76),

cartridge(name = ["6.5 Creedmoor"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 48.77, case_head_thickness = 1.40,
    body_taper = 0.30,
    shoulder_diameter = 11.66, shoulder_angle = 30.0,
    neck_diameter = 7.54, neck_length = 6.2,
    bullet_diameter = 6.71, bullet_nose_profile = "BT", col = 71.76),

cartridge(name = ["6.5 Grendel"], headspace_type = "rimless",
    base_diameter = 11.15, case_length = 38.61, body_taper = 0.30,
    shoulder_diameter = 10.97, shoulder_angle = 30.0,
    neck_diameter = 7.44, neck_length = 6.0,
    bullet_diameter = 6.71, bullet_nose_profile = "BT", col = 57.40),

cartridge(name = ["6.5 PRC"], headspace_type = "rimless",
    base_diameter = 13.51, case_length = 51.56, body_taper = 0.30,
    shoulder_diameter = 13.15, shoulder_angle = 30.0,
    neck_diameter = 7.54, neck_length = 6.4,
    bullet_diameter = 6.71, bullet_nose_profile = "BT", col = 75.06),

cartridge(name = ["6.5x52 Carcano"], headspace_type = "rimless",
    base_diameter = 11.43, case_length = 52.50,
    shoulder_diameter = 10.75, shoulder_angle = 20.0,   // ~shoulder
    neck_diameter = 7.52, neck_length = 7.6,
    bullet_diameter = 6.81, bullet_nose_profile = "RN", col = 76.20),   // ~col

cartridge(name = ["6.5x55 Swedish", "6.5x55 SE"], headspace_type = "rimless",
    base_diameter = 12.19, case_length = 54.99, body_taper = 0.30,
    shoulder_diameter = 11.05, shoulder_angle = 25.5,
    neck_diameter = 7.54, neck_length = 7.4,
    bullet_diameter = 6.71, bullet_nose_profile = "SP", col = 80.01),

cartridge(name = ["6.8 SPC", "6.8 Rem SPC II"], headspace_type = "rimless",
    base_diameter = 10.69, case_length = 42.34, body_taper = 0.30,
    shoulder_diameter = 10.27, shoulder_angle = 23.0,
    neck_diameter = 7.57, neck_length = 5.3,
    bullet_diameter = 7.04, bullet_nose_profile = "SP", col = 57.40),

cartridge(name = ["7mm Rem Mag"], headspace_type = "belted",
    base_diameter = 13.00, case_length = 63.50, body_taper = 0.50,
    rim_diameter = 13.51, rim_thickness = 1.27,
    shoulder_diameter = 12.47, shoulder_angle = 25.0,
    neck_diameter = 8.00, neck_length = 6.9,
    bullet_diameter = 7.21, bullet_nose_profile = "BT", col = 83.57),

cartridge(name = ["7mm-08 Remington"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 51.69, body_taper = 0.76,
    shoulder_diameter = 11.53, shoulder_angle = 20.0,
    neck_diameter = 8.00, neck_length = 7.6,
    bullet_diameter = 7.21, bullet_nose_profile = "SP", col = 71.12),

cartridge(name = ["7x57mm Mauser"], headspace_type = "rimless",
    base_diameter = 12.01, case_length = 57.00,
    rim_diameter = 12.09, rim_thickness = 1.14,
    shoulder_diameter = 10.92, shoulder_angle = 20.75,
    neck_diameter = 8.26, neck_length = 8.0,
    bullet_diameter = 7.24, bullet_nose_profile = "SP", col = 78.00),

cartridge(name = ["7.5x55mm Swiss", "GP11"], headspace_type = "rimless",
    base_diameter = 12.60, case_length = 55.60,
    shoulder_diameter = 11.51, shoulder_angle = 21.0,   // ~shoulder
    neck_diameter = 8.51, neck_length = 7.6,
    bullet_diameter = 7.77, bullet_nose_profile = "FMJ", col = 77.70),

cartridge(name = ["7.62x25 Tokarev"], headspace_type = "semi_rimmed",
    base_diameter = 9.83, case_length = 24.89, case_head_thickness = 1.14,
    rim_diameter = 9.96, rim_thickness = 1.32,
    shoulder_diameter = 9.47, shoulder_angle = 20.0,
    neck_diameter = 8.48, neck_length = 3.0,
    bullet_diameter = 7.87, bullet_nose_profile = "FMJ", col = 34.04),

cartridge(name = ["7.62x39mm", "AK / SKS"], headspace_type = "rimless",
    base_diameter = 11.35, case_length = 38.71, body_taper = 1.00,
    shoulder_diameter = 10.06, shoulder_angle = 20.0,
    neck_diameter = 8.61, neck_length = 6.1,
    bullet_diameter = 7.90, bullet_nose_profile = "FMJ", col = 56.01),

cartridge(name = ["7.62x54mmR", "7.62 Mosin"], headspace_type = "rimmed",
    base_diameter = 12.37, case_length = 53.72,
    rim_diameter = 14.40, rim_thickness = 1.60,
    shoulder_diameter = 11.61, shoulder_angle = 17.0,
    neck_diameter = 8.53, neck_length = 7.6,
    bullet_diameter = 7.92, bullet_nose_profile = "FMJ", col = 77.17),

cartridge(name = ["7.65x53mm Argentine", "7.65 Mauser"], headspace_type = "rimless",
    base_diameter = 12.01, case_length = 53.59,
    shoulder_diameter = 10.94, shoulder_angle = 20.0,   // ~shoulder
    neck_diameter = 8.79, neck_length = 7.6,
    bullet_diameter = 7.95, bullet_nose_profile = "FMJ", col = 76.00),

cartridge(name = ["7.92x33mm Kurz", "8mm Kurz / StG-44"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 33.00,
    shoulder_diameter = 11.18, shoulder_angle = 20.0,   // ~shoulder
    neck_diameter = 9.09, neck_length = 7.0,
    bullet_diameter = 8.23, bullet_nose_profile = "FMJ", col = 48.01),

cartridge(name = ["8mm Lebel", "8x50mmR"], headspace_type = "rimmed",
    base_diameter = 13.77, case_length = 50.50,
    rim_diameter = 16.00, rim_thickness = 1.78,
    shoulder_diameter = 12.37, shoulder_angle = 20.0,   // ~shoulder
    neck_diameter = 8.84, neck_length = 6.0,
    bullet_diameter = 8.31, bullet_nose_profile = "FMJ", col = 75.01),

cartridge(name = ["8x57mm IS", "8mm Mauser"], headspace_type = "rimless",
    base_diameter = 11.94, case_length = 57.00,
    shoulder_diameter = 10.95, shoulder_angle = 20.25,
    neck_diameter = 9.07, neck_length = 7.6,
    bullet_diameter = 8.20, bullet_nose_profile = "SP", col = 82.00),

cartridge(name = ["9x18 Makarov"], headspace_type = "rimless",
    base_diameter = 9.96, case_length = 18.11, case_head_thickness = 1.14,
    body_taper = 0.30,
    bullet_diameter = 9.27, bullet_nose_profile = "FMJ", col = 24.99),

cartridge(name = ["9x19mm", "Parabellum"], headspace_type = "rimless",
    base_diameter = 9.93, case_length = 19.15, case_head_thickness = 1.27,
    body_taper = 0.30,
    bullet_diameter = 9.02, bullet_nose_profile = "FMJ", col = 29.69),

cartridge(name = ["10mm Auto"], headspace_type = "rimless",
    base_diameter = 10.80, case_length = 25.20, case_head_thickness = 1.27,
    body_taper = 0.30,
    bullet_diameter = 10.16, bullet_nose_profile = "FMJ", col = 32.00),

cartridge(name = ["12.7x99mm", ".50 BMG"], headspace_type = "rimless",
    base_diameter = 20.42, case_length = 99.31, case_head_thickness = 2.16,
    shoulder_diameter = 18.14, shoulder_angle = 20.0,   // ~angle
    neck_diameter = 14.22, neck_length = 9.9,
    bullet_diameter = 12.95, bullet_nose_profile = "FMJ", col = 138.43),

// -- shotshell ------------------------------------------------------------


cartridge(name = ["10 Gauge 3.5in", "10ga 3-1/2"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.8900" = 22.61 mm
    // OLD DB had 21.70 mm (hull body tube, not head) -- corrected.
    base_diameter = 22.61, case_length = 78.99, case_head_thickness = 1.78,
    rim_diameter = 23.70, rim_thickness = 1.78,
    bullet_diameter = 19.69, bullet_nose_profile = "FP", col = 78.99),

cartridge(name = ["12 Gauge 2.75in", "12ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 max rim diameter: 0.895" = 22.73 mm
    base_diameter = 21.59, case_length = 61.09, case_head_thickness = 1.52,
    rim_diameter = 22.73, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 61.09),

cartridge(name = ["12 Gauge 3in", "12ga 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 max rim diameter: 0.895" = 22.73 mm
    base_diameter = 21.59, case_length = 67.44, case_head_thickness = 1.52,
    rim_diameter = 22.73, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 67.44),

cartridge(name = ["12 Gauge 3.5in", "12ga 3-1/2"], headspace_type = "rimmed",
    // SAAMI Z299.2 max rim diameter: 0.895" = 22.73 mm
    base_diameter = 21.59, case_length = 80.14, case_head_thickness = 1.52,
    rim_diameter = 22.73, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 80.14),

cartridge(name = ["16 Gauge 2.75in", "16ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.7850" = 19.94 mm
    // OLD DB had 20.80 mm -- that is the RIM diameter, not the base. Corrected.
    // rim_diameter: SAAMI head diameter 0.819" = 20.80 mm
    // OLD DB had 22.80 mm -- was significantly overstated. Corrected.
    // bullet_diameter: SAAMI bore 0.665" = 16.89 mm (was 16.82 mm -- corrected)
    base_diameter = 19.94, case_length = 61.98, case_head_thickness = 1.52,
    rim_diameter = 20.80, rim_thickness = 1.57,
    bullet_diameter = 16.89, bullet_nose_profile = "FP", col = 61.98),

cartridge(name = ["20 Gauge 2.75in", "20ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.7300" = 18.54 mm
    // OLD DB had 17.46 mm (hull body tube) -- corrected.
    // col: folded COAL 2.445" = 62.10 mm -- confirmed correct.
    base_diameter = 18.54, case_length = 62.10, case_head_thickness = 1.52,
    rim_diameter = 19.46, rim_thickness = 1.47,
    bullet_diameter = 15.62, bullet_nose_profile = "FP", col = 62.10),

cartridge(name = ["20 Gauge 3in", "20ga 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 17.46 -> 18.54 mm.
    // col: folded COAL 2.695" = 68.45 mm -- confirmed correct.
    base_diameter = 18.54, case_length = 68.45, case_head_thickness = 1.52,
    rim_diameter = 19.68, rim_thickness = 1.47,
    bullet_diameter = 15.62, bullet_nose_profile = "FP", col = 68.45),

cartridge(name = ["28 Gauge 2.75in", "28ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.6550" = 16.64 mm
    // OLD DB had 15.45 mm (hull body tube) -- corrected.
    // bullet_diameter: SAAMI bore 0.545" = 13.84 mm (was 13.97 mm -- corrected)
    // col: folded COAL 2.500" = 63.50 mm -- confirmed correct.
    base_diameter = 16.64, case_length = 63.50, case_head_thickness = 1.52,
    rim_diameter = 17.45, rim_thickness = 1.55,
    bullet_diameter = 13.84, bullet_nose_profile = "FP", col = 63.50),

cartridge(name = [".410 Bore 2.75in", ".410 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.5050" = 12.83 mm
    // OLD DB had 11.59 mm (hull body tube) -- corrected.
    // col: folded COAL 2.360" = 59.94 mm -- confirmed correct.
    base_diameter = 12.83, case_length = 59.94, case_head_thickness = 1.52,
    rim_diameter = 13.59, rim_thickness = 1.52,
    bullet_diameter = 10.41, bullet_nose_profile = "FP", col = 59.94),

cartridge(name = [".410 Bore 3in", ".410 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 11.59 -> 12.83 mm.
    // col: folded COAL 2.840" = 72.14 mm -- confirmed correct.
    base_diameter = 12.83, case_length = 72.14, case_head_thickness = 1.52,
    rim_diameter = 13.72, rim_thickness = 1.52,
    bullet_diameter = 10.41, bullet_nose_profile = "FP", col = 72.14),


// -- Add new entries above this line --
];

// ============================================================


// Compute vertical height from slant wall hypotenuse and total taper delta across both walls
function can_calc_h(slant_h, delta) =
    (is_undef(slant_h) || slant_h <= 0) ? undef :
    let(run = abs(delta) / 2)
    (slant_h > run) ? sqrt(slant_h * slant_h - run * run) : slant_h;

// Resolve true vertical height from direct height and/or calculated slant wall heights
function can_resolve_height(h_direct, h_end_calc, h_side_calc) =
    (!is_undef(h_direct) && h_direct > 0) ? h_direct :
    (!is_undef(h_end_calc) && !is_undef(h_side_calc)) ? (h_end_calc + h_side_calc) / 2 :
    (!is_undef(h_end_calc)) ? h_end_calc :
    (!is_undef(h_side_calc)) ? h_side_calc : 0;

function ammocan(
    name,
    // Positional / legacy parameters
    interior_x             = undef,
    interior_y             = undef,
    interior_z             = undef,
    trapezoid_x_top        = undef,
    trapezoid_y_top        = undef,
    // Standard measurement parameters
    bottom_length          = undef,
    bottom_width           = undef,
    top_length             = undef,
    top_width              = undef,
    height_wall_length_end = undef,
    height_wall_length_side = undef,
    height_wall_width_side = undef,
    height                 = undef,
    draft_angle_x          = undef,
    draft_angle_y          = undef,
    wall                   = 2.0,
    hinge_edge             = "short_back",
    notes                  = ""
) =
    let(
        // Resolve bottom / floor dimensions
        _bx = !is_undef(bottom_length) ? bottom_length : (!is_undef(interior_x) ? interior_x : 0),
        _by = !is_undef(bottom_width)  ? bottom_width  : (!is_undef(interior_y) ? interior_y : 0),

        // Resolve top dimensions if directly specified
        _raw_tx = !is_undef(top_length) ? top_length : trapezoid_x_top,
        _raw_ty = !is_undef(top_width)  ? top_width  : trapezoid_y_top,

        // Resolve slant heights (supporting length_end and length_side aliases)
        _h_slant_x = !is_undef(height_wall_length_end) ? height_wall_length_end : height_wall_length_side,
        _h_slant_y = height_wall_width_side,

        // Calculate vertical heights from slant wall hypotenuses if provided
        _hx_calc = !is_undef(_h_slant_x) && !is_undef(_raw_tx)
            ? can_calc_h(_h_slant_x, _raw_tx - _bx)
            : (!is_undef(_h_slant_x) ? _h_slant_x : undef),
        _hy_calc = !is_undef(_h_slant_y) && !is_undef(_raw_ty)
            ? can_calc_h(_h_slant_y, _raw_ty - _by)
            : (!is_undef(_h_slant_y) ? _h_slant_y : undef),

        // Resolve true vertical height (direct height takes precedence, or average of slants)
        _dir_h  = !is_undef(height) ? height : interior_z,
        _h_true = can_resolve_height(_dir_h, _hx_calc, _hy_calc),

        // Compute top dimensions if angles were specified instead of top widths
        _tx = !is_undef(_raw_tx) ? _raw_tx :
              (!is_undef(draft_angle_x) && _h_true > 0 ? _bx + 2 * _h_true * tan(draft_angle_x) : undef),
        _ty = !is_undef(_raw_ty) ? _raw_ty :
              (!is_undef(draft_angle_y) && _h_true > 0 ? _by + 2 * _h_true * tan(draft_angle_y) : undef)
    )
    [
        name,
        _bx,
        _by,
        _h_true,
        _tx,
        _ty,
        wall,
        hinge_edge,
        notes
    ];

// -- Accessor indices -----------------------------------------
_AC_NAME    = 0;
_AC_IX      = 1;
_AC_IY      = 2;
_AC_IZ      = 3;
_AC_TRAP_X  = 4;   // trapezoid top width along X; undef = rectangular
_AC_TRAP_Y  = 5;   // trapezoid top width along Y; undef = rectangular
_AC_WALL    = 6;
_AC_HINGE   = 7;   // "short_back", "long_back"
_AC_NOTES   = 8;

// -- Accessor functions ----------------------------------------
function can_name(ac)         = ac[_AC_NAME];
function can_interior_x(ac)   = ac[_AC_IX];
function can_interior_y(ac)   = ac[_AC_IY];
function can_interior_z(ac)   = ac[_AC_IZ];
function can_trap_x_top(ac)   = ac[_AC_TRAP_X];
function can_trap_y_top(ac)   = ac[_AC_TRAP_Y];
function can_wall(ac)         = ac[_AC_WALL];
function can_hinge_edge(ac)   = is_undef(ac[_AC_HINGE]) ? "short_back" : ac[_AC_HINGE];
function can_notes(ac)        = ac[_AC_NOTES];

// Draft angle accessors (degrees from vertical)
function can_draft_angle_x(ac) =
    let(x0 = can_interior_x(ac), xt = can_trap_x_top(ac), iz = can_interior_z(ac))
    (is_undef(xt) || xt <= x0 || iz <= 0) ? 0 : atan(((xt - x0) / 2) / iz);

function can_draft_angle_y(ac) =
    let(y0 = can_interior_y(ac), yt = can_trap_y_top(ac), iz = can_interior_z(ac))
    (is_undef(yt) || yt <= y0 || iz <= 0) ? 0 : atan(((yt - y0) / 2) / iz);

// Returns [x, y, z] interior floor vector
function can_interior(ac) = [can_interior_x(ac), can_interior_y(ac), can_interior_z(ac)];

// Returns true if either X or Y tapers wider towards the top
function can_is_trapezoidal(ac) =
    (!is_undef(can_trap_x_top(ac)) && can_trap_x_top(ac) > can_interior_x(ac)) ||
    (!is_undef(can_trap_y_top(ac)) && can_trap_y_top(ac) > can_interior_y(ac));

// Usable X at height z above floor (0 <= z <= interior_z)
function can_x_at_z(ac, z) =
    let(x0 = can_interior_x(ac), xt = can_trap_x_top(ac), iz = can_interior_z(ac))
    (is_undef(xt) || xt <= x0 || iz <= 0) ? x0 : x0 + (xt - x0) * min(1, max(0, z / iz));

// Usable Y at height z above floor (0 <= z <= interior_z)
function can_y_at_z(ac, z) =
    let(y0 = can_interior_y(ac), yt = can_trap_y_top(ac), iz = can_interior_z(ac))
    (is_undef(yt) || yt <= y0 || iz <= 0) ? y0 : y0 + (yt - y0) * min(1, max(0, z / iz));

// Interior envelope [x, y, z] at a given height z
function can_dim_at_z(ac, z) = [can_x_at_z(ac, z), can_y_at_z(ac, z), can_interior_z(ac)];

// -- Orientation helpers ---------------------------------------
// Orientations:
// 0: Upright  -> dimensions [interior_x, interior_y, interior_z]
// 1: On Side  -> dimensions [interior_x, interior_z, interior_y] (resting on wide side)
// 2: On End   -> dimensions [interior_y, interior_z, interior_x] (standing tall on end)
function can_orientation_dims(ac, orient = 0) =
    let(ix = can_interior_x(ac), iy = can_interior_y(ac), iz = can_interior_z(ac))
    (orient == 1) ? [ix, iz, iy] :
    (orient == 2) ? [iy, iz, ix] :
    [ix, iy, iz];

function can_orientation_name(orient) =
    (orient == 0) ? "Upright" :
    (orient == 1) ? "On Side" :
    (orient == 2) ? "On End" : "Unknown";

// Database lookup by name[0] or any alias in name vector (resilient to whitespace/quotes).
function _ammocan_get_raw(clean, db, i = 0) =
    i >= len(db) ? undef :
    (db[i][_AC_NAME][0] == clean || _has_str(clean, db[i][_AC_NAME])) ? db[i] :
    _ammocan_get_raw(clean, db, i + 1);

function ammocan_get(search_name, db = AMMOCAN_DB, i = 0) =
    let(clean = trim_str(search_name))
    (clean == "" || clean == "None") ? undef :
    _ammocan_get_raw(clean, db, i);

// ============================================================
//  MASTER DATABASE
//  Sorted: steel military cans in size order, then plastic/civilian.
// ============================================================

AMMOCAN_DB = [

// -- Steel military (US MIL-SPEC) ----------------------------

ammocan(
    name  = [".30 Cal (M19A1)", "M19A1", "30 Cal"],
    // Interior 10" x 3.5" x 6.5" -- pdmeasurements, ammoman
    interior_x = 254, interior_y = 89, interior_z = 165,
    wall  = 1.5,
    hinge_edge = "short_back",
    notes = "MILSPEC M19A1; pdmeasurements+ammoman verified"
),

ammocan(
    name  = [".50 Cal (M2A1)", "M2A1", "50 Cal"],
    // Interior 11" x 5.5" x 7.0" -- pdmeasurements, ammoman
    interior_x = 279, interior_y = 140, interior_z = 178,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M2A1; pdmeasurements+ammoman verified"
),

ammocan(
    name  = [".50 Cal Tall (M2A2)", "M2A2", "50 Cal Tall"],
    // Interior 11" x 5.5" x 7.5" -- 0.5" taller than M2A1
    interior_x = 279, interior_y = 140, interior_z = 190,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M2A2; ~0.5\" taller than M2A1"
),

ammocan(
    name  = ["Fat 50 (PA-108)", "PA-108", "Fat 50", "SAW Can"],
    // Interior 11.75" x 6.75" x 8.25" -- pdmeasurements
    interior_x = 298, interior_y = 171, interior_z = 210,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC PA-108; pdmeasurements verified"
),

ammocan(
    name  = ["40mm (M116A2)", "M116A2", "40mm"],
    // Interior 17.25" x 5.5" x 9.5" -- pdmeasurements, ammoman
    interior_x = 438, interior_y = 140, interior_z = 241,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M116A2; pdmeasurements+ammoman verified"
),

ammocan(
    name  = ["20mm (M548)", "M548", "20mm"],
    // Interior 17.25" x 7.5" x 14.0" -- pdmeasurements, ammoman
    interior_x = 438, interior_y = 191, interior_z = 356,
    wall  = 2.5,
    hinge_edge = "short_back",
    notes = "MILSPEC M548; pdmeasurements+ammoman verified"
),

ammocan(
    name  = ["81mm Mortar (PA-156)", "PA-156", "81mm Mortar"],
    // ~estimates from surplus listings; wide variation between makers
    interior_x = 610, interior_y = 203, interior_z = 292,
    wall  = 2.5,
    hinge_edge = "short_back",
    notes = "~estimate from surplus data; measure yours"
),

ammocan(
    name  = ["120mm Mortar (PA-154)", "PA-154", "120mm Mortar"],
    // ~estimates from surplus listings; wide variation between makers
    interior_x = 762, interior_y = 305, interior_z = 356,
    wall  = 2.5,
    hinge_edge = "short_back",
    notes = "~estimate from surplus data; measure yours"
),

// -- Plastic / civilian (with trapezoidal taper specifications) ----

ammocan(
    name                   = ["Plastic 50 Cal", "MTM 50 Cal", "MTM AC50C"],
    bottom_length          = 270,
    bottom_width           = 130,
    top_length             = 285,
    top_width              = 142,
    height                 = 168,
    // height_wall_length_end = undef, // measured slant hypotenuse on length end
    // height_wall_width_side = undef, // measured slant hypotenuse on width side
    // draft_angle_x       = 2.56,    // computed from top_length and height
    // draft_angle_y       = 2.05,    // computed from top_width and height
    wall                   = 3.5,
    hinge_edge             = "short_back",
    notes                  = "MTM/Plano style plastic 50 cal; tapers wider towards top"
),

ammocan(
    name                   = ["Sportsman Dry Box", "Plano 1312"],
    bottom_length          = 330,
    bottom_width           = 165,
    top_length             = 348,
    top_width              = 180,
    height                 = 140,
    // height_wall_length_end = undef, // measured slant hypotenuse on length end
    // height_wall_width_side = undef, // measured slant hypotenuse on width side
    // draft_angle_x       = 3.68,    // computed from top_length and height
    // draft_angle_y       = 3.07,    // computed from top_width and height
    wall                   = 3.5,
    hinge_edge             = "long_back",
    notes                  = "Plano 1312 style dry box; long-side hinge; tapers wider at top"
),

ammocan(
    name                   = ["HF Plastic 30 Cal", "Harbor Freight 30 Cal", "63135"],
    bottom_length          = 232,
    bottom_width           = 96,
    top_length             = 242,
    top_width              = 106,
    height_wall_length_end = 152.5,
    height_wall_width_side = 152.5,
    // height              = 152.42,  // calculated from slant heights: avg(152.42, 152.42) = 152.42
    // draft_angle_x       = 1.88,    // calculated: atan((242-232)/(2*152.42))
    // draft_angle_y       = 1.88,    // calculated: atan((106-96)/(2*152.42))
    wall                   = 3.5,
    hinge_edge             = "short_back",
    notes                  = "Harbor Freight #63135 30 Cal plastic; measured wall-to-wall"
),

ammocan(
    name                   = ["HF Plastic 30 Cal (on its side)", "Harbor Freight 30 Cal Side"],
    bottom_length          = 232,
    bottom_width           = 152.4,
    top_length             = 242,
    top_width              = 152.4,
    height                 = 96,
    // height_wall_length_end = undef,
    // height_wall_width_side = undef,
    wall                   = 3.5,
    hinge_edge             = "short_back",
    notes                  = "Harbor Freight #63135 rotated onto side"
),

ammocan(
    name                   = ["HF Plastic 50 Cal", "Harbor Freight 50 Cal", "57766", "63136"],
    bottom_length          = 280,
    bottom_width           = 140,
    top_length             = 290,
    top_width              = 153,
    height_wall_length_side = 181,    // length end wall slant hypotenuse
    height_wall_width_side = 180,    // width side wall slant hypotenuse
    // height_wall_length_end = 181,  // alias for height_wall_length_side
    // height              = 180.41,  // calculated from slant heights: avg(180.93, 179.88) = 180.41
    // draft_angle_x       = 1.59,    // calculated: atan((290-280)/(2*180.41))
    // draft_angle_y       = 2.06,    // calculated: atan((153-140)/(2*180.41))
    wall                   = 3.5,
    hinge_edge             = "short_back",
    notes                  = "Harbor Freight #57766 / #63136 50 Cal plastic; measured wall-to-wall"
)

// -- Add new entries above this line --
];


//required special variables: 
$print_wall_thickness = 0.4;

module honeycomb_pattern(
    width=undef,
    depth=undef,
    height=undef,
    edge_length=4,
    wall_count=2,
    wall_thickness=undef,
    tolerance=0.01
    ) {
        
    // Check required parameters
    if (is_undef(width) || is_undef(depth) || is_undef(height)) {
        echo("Error: honeycomb_pattern() module requires width, depth, and height parameters.");
    }
        
    //calculate values
    gap = is_undef(wall_thickness) ? $print_wall_thickness * wall_count : wall_thickness;
    hex_width = 2 * edge_length;
    hex_depth = edge_length * sqrt(3);
    x_spacing = hex_width + edge_length + 2 * gap * cos(30);
    y_spacing = (hex_depth + gap) / 2;
    row_offset = x_spacing / 2;

    // Calculate number of rows and columns (at least 1 if area fits)
    raw_rows = floor((depth - hex_depth) / y_spacing) + 1;
    raw_cols = floor((width - hex_width - (raw_rows > 1 ? row_offset : 0)) / x_spacing) + 1;
    num_rows = max(0, raw_rows);
    num_cols = max(0, raw_cols);

    // Calculate total width and depth of honeycomb pattern
    total_width = (num_cols > 0) ? ((num_cols - 1) * x_spacing + hex_width + (num_rows > 1 ? row_offset : 0)) : 0;
    total_depth = (num_rows > 0) ? ((num_rows - 1) * y_spacing + hex_depth) : 0;

    // Calculate x and y offsets to center honeycomb pattern symmetrically
    x_offset = (width - total_width) / 2;
    y_offset = (depth - total_depth) / 2;
        
    if (num_rows > 0 && num_cols > 0) {
        for (row = [0 : num_rows - 1]) {
            for (col = [0 : num_cols - 1]) {
                x_pos = col * x_spacing + (row % 2 == 0 ? 0 : row_offset) + x_offset + edge_length;
                y_pos = row * y_spacing + hex_depth / 2 + y_offset;
                
                translate([x_pos, y_pos, -tolerance]) {
                    cylinder(h = height + 2 * tolerance, r = edge_length, $fn = 6);
                }
            }
        }
    }
}

 




//  SECTION 1: DERIVED VALUES
// ============================================================

_clean_cart_name = trim_str(selected_cartridge_name);
_has_cart = (_clean_cart_name != "None" && _clean_cart_name != "" && !is_undef(cart_get(_clean_cart_name)));
_has_rows = (box_rows > 0);
_has_cols = (box_columns > 0);
_clean_can_name = trim_str(container_preset);
_has_can  = (_clean_can_name != "None" && _clean_can_name != "");
_ready    = (_has_cart && _has_rows && _has_cols);

_eff_cart_name = _has_cart ? _clean_cart_name : "9x19mm";
_eff_rows      = _has_rows ? box_rows : 1;
_eff_cols      = _has_cols ? box_columns : 1;

_CART = cart_get(_eff_cart_name);

// -- Cartridge Dimensions --
_pocket_clearance = cartridge_hole_clearance  + global_print_clearance;
_rim_clearance    = rim_counterbore_clearance + global_print_clearance;
_length_clearance = cartridge_hole_clearance  + global_print_clearance;

_cart_col   = cart_col(_CART);
_case_len   = cart_case_length(_CART);
_rim_t      = cart_is_rimmed(_CART) ? cart_rim_thickness(_CART) : 0;
_bullet_r   = cart_bullet_diameter(_CART) / 2;
_bullet_h   = _cart_col - _case_len;
_seat_depth = _bullet_r * 2;

// -- Bullet Nose Profile --
_cart_fn = $preview ? 16 : 48;
_rifle = cart_is_bottleneck(_CART) || _case_len >= 40;

function _nose_of(t) =
    (t == "WC") ? "wc"
    : (t == "SWC") ? "swc"
    : (t == "FP") ? "fn"
    : (t == "HP") ? (_rifle ? "hp_rifle" : "hp_pistol")
    : (_rifle ? "rn_rifle" : "rn_pistol");

function _nose_auto() =
    let(bn = cart_bullet_nose(_CART))
    is_undef(bn) ? (_rifle ? "rn_rifle" : "rn_pistol") : _nose_of(bn);
_nose = (bullet_profile == "auto") ? _nose_auto() : bullet_profile;

_nose_extra = [for (n = [["rn_pistol", include_rn_pistol], ["rn_rifle", include_rn_rifle], ["fn", include_fn], ["wc", include_wc], ["swc", include_swc], ["hp_pistol", include_hp_pistol], ["hp_rifle", include_hp_rifle]]) if (n[1]) n[0]];
_noses = concat([_nose], _nose_extra);

// -- Case Profile & Bottleneck Geometry --
_bottleneck = cart_is_bottleneck(_CART);
_neck_d = cart_neck_diameter(_CART);
_neck_l = cart_neck_length(_CART);
_shld_d = cart_shoulder_diameter(_CART);
_shld_a = cart_shoulder_angle(_CART);

_shld_axial = _bottleneck ? (_shld_d - _neck_d) / 2 / tan(_shld_a) : 0;
_body_l     = _bottleneck ? _case_len - _neck_l - _shld_axial : _case_len;

// -- Grid & Stripper Clip Layout --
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

// Web between bores is set by the bore, not the rim: a rim wider than the
// base already spaces the pockets, so don't charge for it twice.
_cell_insc_r = max(_governing_r, _hole_r + box_inner_wall_thickness / 2);
_cell_circ_r = _cell_insc_r / cos(30);

// Stripper clip clearances: room before 1st column, and column-to-column spacing
_clip_wall_gap_x    = _clip_active ? stripper_clip_col_gap : 0;
_clip_extra_col_gap = (_clip_active && stripper_clip_mode == "stored_clips")
    ? (2 * stripper_clip_col_gap)
    : (_clip_active ? stripper_clip_col_gap : 0);

// Spacing on columns (X axis) for stripper clip access; rounds within a column sit at standard pitch
_col_pitch_x   = 2 * _cell_insc_r + _clip_extra_col_gap;
_row_pitch_y   = _square ? (2 * _cell_insc_r + (_clip_active ? stripper_clip_row_clearance : 0)) : (1.5 * _cell_circ_r);

// Extra spacing on first row to clear back wall for stripper clip guide tab
_clip_first_row_gap = _clip_active ? max(3.5, stripper_clip_row_clearance + 3.5) : 0;

// Overhead space for stored clips mode so lid closes over clips
_clip_overhead = (stripper_clip_mode == "stored_clips") ? (_sc_spec[1] + 1.2) : 0;

// -- Outer Footprint Dimensions --
_wall_side = box_outer_side_wall_thickness + _wall_thickness_offset;
_wall_end  = box_outer_end_wall_thickness  + _wall_thickness_offset;
_wall      = _wall_side;

_halo_x    = _governing_r + cavity_side_clearance + _wall_end;
_halo_y    = _governing_r + cavity_side_clearance + _wall_side;
_halo_r    = _halo_y;
_corner_r  = _square ? min(box_corner_radius, _wall_end) : 0;

function _stag_of(rows) = (_square || rows < 2) ? 0 : _col_pitch_x / 2;
function _bw_of(cols, rows) = (cols - 1) * _col_pitch_x + _stag_of(rows) + 2 * _halo_x + 2 * _clip_wall_gap_x;
function _bd_of(rows) = (rows - 1) * _row_pitch_y + 2 * _halo_y + _clip_first_row_gap;

_base_bw = _bw_of(_eff_cols, _eff_rows);
_base_bd = _bd_of(_eff_rows);

// -- Vertical Height Stack --
function _snap(z) = layer_height <= 0 ? z : first_layer_height + ceil((z - first_layer_height) / layer_height - 1e-6) * layer_height;

_seam_z       = _snap(box_bottom_thickness + _cart_col * (1 - percent_cartridge_exposed / 100));
_pocket_depth = _seam_z - box_bottom_thickness;
_rim_z        = box_bottom_thickness + _cart_col + _rim_t + _length_clearance;
_ceiling_z    = _snap(_rim_z + cartridge_headroom + box_cavity_overhead_clearance + _clip_overhead);

_box_total_height = _ceiling_z + lid_panel_thickness;
_exposed_height   = _cart_col - _pocket_depth;
_lid_wall_height  = _ceiling_z - _seam_z - (box_lid_clearance + _lid_clearance_offset);

// -- Container Database Lookup & Usable Envelope --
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

// -- End-to-End Nesting (Hex Packing) --
function _nest_limit(dy) = 2 * _halo_x - sqrt(max(0, 4 * _halo_x * _halo_x - dy * dy));
_nest_depth = _square ? 0 : max(0, min(_col_pitch_x / 2, _nest_limit(_row_pitch_y), _nest_limit(2 * _row_pitch_y)) - nest_clearance);

// -- Packing Engine --
function _pk_fx(rot) = (rot == 0) ? _base_bw : _base_bd;
function _pk_fy(rot) = (rot == 0) ? _base_bd : _base_bw;
function _pk_px(rot) = (rot == 0) ? _base_bw - _nest_depth + container_gap : _base_bd + container_gap;
function _pk_py(rot) = (rot == 0) ? _base_bd + container_gap : _base_bw - _nest_depth + container_gap;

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
_pk_main   = [_pk_layer0[2], _pk_layer0[3]];

// -- Ideal Ammo Can Fill Evaluation for Upright Trapezoidal Cans --
function _tier_test_fit(r, c, k) =
    let(W = _bw_of(c, r),
        D = _bd_of(r),
        rot = _pk_rot,
        nx = max(1, _pk_main[0]),
        ny = max(1, _pk_main[1]),
        nd = _square ? 0 : _nest_depth,
        span_x = (rot == 0) ? (W + (nx - 1) * (W - nd + container_gap)) : (D + (nx - 1) * (D + container_gap)),
        span_y = (rot == 0) ? (D + (ny - 1) * (D + container_gap)) : (W + (ny - 1) * (W - nd + container_gap)),
        Lx = _can_layer_x(k),
        Ly = _can_layer_y(k))
    (span_x <= Lx + 0.01 && span_y <= Ly + 0.01);

function _tier_candidates(k) =
    let(r0 = _eff_rows,
        c0 = _eff_cols,
        max_r = min(container_max_rows, 40),
        max_c = min(container_max_columns, 40),
        lim_rds = container_max_rounds_per_box)
    [ for (r = [r0 : max_r], c = [c0 : max_c])
        if ((lim_rds <= 0 || r * c <= lim_rds) && _tier_test_fit(r, c, k))
            [r * c, r, c]
    ];

function _find_max_entry(list, i = 0, best = undef) =
    i >= len(list) ? best :
    _find_max_entry(list, i + 1, (is_undef(best) || list[i][0] > best[0]) ? list[i] : best);

function _ideal_tier_rc(k) =
    (!container_ideal_fill_enable || container_orientation != 0 || !can_is_trapezoidal(_ctr_can))
    ? [_eff_rows, _eff_cols]
    : (k == 0)
    ? [_eff_rows, _eff_cols]
    : let(cand = _tier_candidates(k),
          best = _find_max_entry(cand))
      is_undef(best) ? [_eff_rows, _eff_cols] : [best[1], best[2]];

// Backward-compatibility alias
function _ideal_tier_cr(k) = let(rc = _ideal_tier_rc(k)) [rc[1], rc[0]];

function _find_prev_diff_tier(j, target) =
    (j < 0) ? target :
    let(t = _ideal_tier_rc(j))
    (t[0] != target[0] || t[1] != target[1]) ? t :
    _find_prev_diff_tier(j - 1, target);

function _tier_below_rc(k) =
    (k <= 0) ? _ideal_tier_rc(0) :
    let(curr = _ideal_tier_rc(k))
    _find_prev_diff_tier(k - 1, curr);

function _tier_below_cr(k) = let(rc = _tier_below_rc(k)) [rc[1], rc[0]];

// Resolve active generation tier
_tier_sel   = (container_ideal_fill_enable && container_orientation == 0 && can_is_trapezoidal(_ctr_can)) ? ideal_fill_tier : 0;
_curr_rc    = _ideal_tier_rc(_tier_sel);
_use_rows   = _curr_rc[0];
_use_cols   = _curr_rc[1];
_below_rc   = (container_ideal_fill_enable && container_orientation == 0 && can_is_trapezoidal(_ctr_can)) ? _tier_below_rc(_tier_sel) : _curr_rc;
_below_rows = _below_rc[0];
_below_cols = _below_rc[1];
_prev_rc    = _below_rc;
_prev_rows  = _below_rows;
_prev_cols  = _below_cols;

// Aliases for legacy references
_curr_cr    = [_use_cols, _use_rows];
_below_cr   = [_below_cols, _below_rows];
_prev_cr    = _below_cr;

_boxes_along_box_x = (_pk_rot == 0) ? max(1, _pk_main[0]) : max(1, _pk_main[1]);
_boxes_along_box_y = (_pk_rot == 0) ? max(1, _pk_main[1]) : max(1, _pk_main[0]);

_diff_stack_w = max(0, _bw_of(_use_cols, _use_rows) - _bw_of(_below_cols, _below_rows));
_diff_stack_d = max(0, _bd_of(_use_rows) - _bd_of(_below_rows));

_stack_x_offsets = (_diff_stack_w <= 0.01) ? [0] :
    (_boxes_along_box_x >= 3) ? [0, _diff_stack_w / 2, _diff_stack_w] :
    (_boxes_along_box_x >= 2) ? [0, _diff_stack_w] :
    [_diff_stack_w / 2];

_stack_y_offsets = (_diff_stack_d <= 0.01) ? [0] :
    (_boxes_along_box_y >= 3) ? [0, _diff_stack_d / 2, _diff_stack_d] :
    (_boxes_along_box_y >= 2) ? [0, _diff_stack_d] :
    [_diff_stack_d / 2];

_row_stagger_x = _stag_of(_use_rows);
_num_rnds      = _use_rows * _use_cols;

_box_width     = _bw_of(_use_cols, _use_rows);
_box_depth     = _bd_of(_use_rows);
_nest_pitch    = _box_width - _nest_depth;

// -- Part Split & Clearances --
_seam_x = _wall_end + _row_stagger_x;
_lid_travel   = _box_width * lid_open_fraction;

// -- Rail & Rail Detent Sizing --
_skin_lid  = (lid_rail_style == "half") ? _wall - lid_rail_width - lid_rail_flare - lid_rail_clearance : (_wall - lid_rail_width) / 2 - lid_rail_flare - lid_rail_clearance;
_skin_base = (lid_rail_style == "half") ? lid_rail_width : _skin_lid;

// Rails stop a lid minimum skin thickness + anti-liftoff interlock length + engagement clearance from the box end
_lid_skin_min = max(_wall_end, _skin_lid);
_interlock_stop_margin = (rail_end_interlock_enable ? (rail_end_interlock_length + rail_end_interlock_clearance) : 0);
_rail_end_margin = _lid_skin_min + _interlock_stop_margin + _hole_r/2;
_rail_wall_end_x = _box_width - (_square ? 0 : _row_stagger_x);
_rail_x_limit = _rail_wall_end_x - _rail_end_margin;

_end_cap_len = _rail_end_margin;
_end_cap_on  = lid_end_cap && (_end_cap_len >= 1.0);

_detent_r  = lid_detent_diameter / 2;
_rail_u_face = (lid_rail_style == "half")
    ? (_wall - lid_rail_width - lid_rail_flare / 2)
    : (_wall / 2 - lid_rail_width / 2 - lid_rail_flare / 2);
_detent_eng = min(_detent_r * 0.85, max(0.2, lid_detent_engagement));
_detent_u  = _rail_u_face + (_detent_r - _detent_eng);
_detent_z  = _seam_z + lid_rail_height / 2;

// Latch footprint and non-interfering rail detent positioning
_detent_x_first = _seam_x + _wall + lid_detent_diameter;
_latch_x        = _detent_x_first + lid_detent_diameter / 2 + locking_latch_width / 2 + 2.5;

_detent_x_closed = _detent_x_first;
_detent_x_open   = _rail_x_limit - _wall - lid_detent_diameter;

// Ensure intermediate rail detent never collides with latch slider footprint
_latch_footprint_max = _latch_x + locking_latch_width / 2 + 1.0 + 1.5;
_detent_x_mid        = max(_latch_footprint_max + lid_detent_diameter / 2, (_detent_x_closed + _detent_x_open) / 2);

_detent_x_list = (lid_detent_count == 2)
    ? [_detent_x_closed, _detent_x_open]
    : [_detent_x_closed, _detent_x_mid, _detent_x_open];

// -- Captive Sliding Dovetail Latch Dimensions --
_latch_t_auto  = max(1.2, _wall_side - locking_latch_web_thickness);
_latch_t_req   = (locking_latch_thickness > 0) ? locking_latch_thickness : _latch_t_auto;
_latch_t       = min(_latch_t_req, _wall_side - 0.2);
_remaining_web = _wall_side - _latch_t;
_latch_w       = locking_latch_width;
_latch_travel  = locking_latch_travel + _latch_travel_offset;
_latch_ang     = locking_latch_angle;
_latch_h       = max(6.0, (_ceiling_z - _seam_z - box_lid_clearance) - 1.2);
_latch_sh_w    = 1.0; // Captive shoulder tab width on each side
_latch_sh_h    = min(1.6, max(1.0, _latch_h * 0.15)); // Thin shoulder tab near top edge

// -- Closure Detents & Anti-Lift Interlocks --
_min_printable = 0.38;
_cd_d_max = max(0.5, _wall_end - _min_printable);
_cd_d     = min(closure_detent_diameter, _cd_d_max);
_cd_r     = _cd_d / 2;
_cd_x     = _min_printable + _cd_r; // Perimeter of detent is exactly 0.38mm from outer wall edge (X=0)
_cd_z     = _ceiling_z + closure_detent_engagement - _cd_r;

function _cd_row(f) = 2 * round(min(max(f * (_use_rows - 1), 0), 2 * floor((_use_rows - 1) / 2)) / 2);

_cd_ys = _square
    ? ((closure_detent_count == 1) ? [_box_depth / 2] : [_box_depth * 0.28, _box_depth * 0.72])
    : ((closure_detent_count == 1) ? [pocket_y(_cd_row(0.5))] : [pocket_y(_cd_row(0.25)), pocket_y(_cd_row(0.75))]);


_el_ys = [_wall_side / 2, _box_depth - _wall_side / 2];

// -- Rail Buttress Shoring --
_shore_r = (rail_shore_radius > 0) ? rail_shore_radius : abs(_halo_y - _wall_side);

// -- Stacking Rim Dimensions --
_lip_lead_in  = stacking_lip_height * tan(stacking_lip_lead_in);
_lip_lead_out = stacking_lip_height * tan(stacking_lip_lead_in);
_lip_inset    = max(min(_wall_end, _wall_side) / 2 - stacking_lip_width / 2, stacking_lip_outer_min);

// -- Labels & Watermark Dimensions --
_label_t      = label_depth;
_wm_on        = (watermark_art != "none" && watermark_enable);
_wm_gfx_h     = (watermark_art == "logo") ? watermark_logo_size : 0;
_wm_art_h     = _wm_gfx_h + (_wm_gfx_h > 0 ? watermark_gap : 0) + watermark_text_size;
_wm_box_min_d = min(_box_width - 2 * _wall_end, _box_depth - 2 * _wall_side);
_wm_scale     = (_wm_art_h > _wm_box_min_d && _wm_art_h > 0) ? (_wm_box_min_d * 0.9) / _wm_art_h : 1.0;

// -- Print Bed Footprint --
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

function _sum_vec(v, i = 0) = i >= len(v) ? 0 : v[i] + _sum_vec(v, i + 1);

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

// -- Multi-Orientation Evaluation for As-Built Box --
_d0_base = _ctr_use_base;
_u_z_base = (_d0_base[2] > 0) ? _d0_base[2] - container_gap : 0;
_u_lvls_base = (_u_z_base > 0) ? floor(_u_z_base / _box_total_height) : 0;

function _can_upright_layer_x(k) =
    let(tx = (container_preset == "Custom") ? container_trap_x : (is_undef(_ctr_can) ? 0 : can_trap_x_top(_ctr_can)))
    (is_undef(tx) || tx <= _d0_base[0] || _d0_base[2] <= 0)
    ? (_d0_base[0] - 2 * container_gap)
    : _d0_base[0] + (tx - _d0_base[0]) * min(1, (k * _box_total_height) / _d0_base[2]) - 2 * container_gap;

function _can_upright_layer_y(k) =
    let(ty = (container_preset == "Custom") ? container_trap_y : (is_undef(_ctr_can) ? 0 : can_trap_y_top(_ctr_can)))
    (is_undef(ty) || ty <= _d0_base[1] || _d0_base[2] <= 0)
    ? (_d0_base[1] - 2 * container_gap)
    : _d0_base[1] + (ty - _d0_base[1]) * min(1, (k * _box_total_height) / _d0_base[2]) - 2 * container_gap;

_u_layer_cnts = (_u_lvls_base >= 1) ? [for (k = [0 : _u_lvls_base - 1]) _eval_layer_pack(_can_upright_layer_x(k), _can_upright_layer_y(k))[0]] : [0];
_u_tot_bxs = (_u_lvls_base >= 1) ? _sum_vec(_u_layer_cnts) : 0;
_u_l0_res = (_u_lvls_base >= 1) ? _eval_layer_pack(_can_upright_layer_x(0), _can_upright_layer_y(0)) : [0, 0, 0, 0, 0, 0, "none"];

_as_built_f0 = [_u_tot_bxs, _u_tot_bxs * _num_rnds, _u_l0_res[2], _u_l0_res[3], _u_lvls_base, _u_l0_res[1], 0];

_as_built_f1_raw = _fit_current_box_in_dims(_d0_base[0], _d0_base[2], _d0_base[1]);
_as_built_f1 = [_as_built_f1_raw[0], _as_built_f1_raw[1], _as_built_f1_raw[2], _as_built_f1_raw[3], _as_built_f1_raw[4], _as_built_f1_raw[5], 1];

_as_built_f2_raw = _fit_current_box_in_dims(_d0_base[1], _d0_base[2], _d0_base[0]);
_as_built_f2 = [_as_built_f2_raw[0], _as_built_f2_raw[1], _as_built_f2_raw[2], _as_built_f2_raw[3], _as_built_f2_raw[4], _as_built_f2_raw[5], 2];

_best_as_built_boxes = max(_as_built_f0[0], max(_as_built_f1[0], _as_built_f2[0]));
_eff_orient = (_best_as_built_boxes <= 0) ? 0
            : (container_orientation == 0 && _as_built_f0[0] == _best_as_built_boxes) ? 0
            : (container_orientation == 1 && _as_built_f1[0] == _best_as_built_boxes) ? 1
            : (container_orientation == 2 && _as_built_f2[0] == _best_as_built_boxes) ? 2
            : (_as_built_f1[0] == _best_as_built_boxes) ? 1
            : (_as_built_f2[0] == _best_as_built_boxes) ? 2
            : (_as_built_f0[0] == _best_as_built_boxes) ? 0
            : 0;
_eff_fit = (_eff_orient == 0) ? _as_built_f0 : ((_eff_orient == 1) ? _as_built_f1 : _as_built_f2);

// Packing counts and placements for as-built configuration
_pk_layer_counts = _u_layer_cnts;
_pk_boxes  = _eff_fit[0];
_pk_rounds = _eff_fit[1];

_pk_base_total_rds = _ctr_fits_z ? (_pk_layer0[0] * _ctr_levels * (_eff_rows * _eff_cols)) : 0;
_pk_rem_boxes_per_lvl = max(0, _pk_layer0[0] - (_pk_main[0] * _pk_main[1]));
_pk_rem_total_rds = _ctr_fits_z ? (_pk_rem_boxes_per_lvl * _ctr_levels * (_eff_rows * _eff_cols)) : 0;
_pk_ideal_tier_counts = _ctr_fits_z ? [
    for (k = [0 : _ctr_levels - 1])
        let(rc = _ideal_tier_rc(k),
            bx = _pk_main[0] * _pk_main[1])
        bx * rc[0] * rc[1]
] : [0];
_pk_ideal_total_rds = _sum_vec(_pk_ideal_tier_counts) + _pk_rem_total_rds;
_pk_ideal_gain = _pk_ideal_total_rds - _pk_base_total_rds;
_pk_palette = ["#B4694A", "#D9C38B", "#6E8CA0"];

// -- Loading Tray & Desiccant Space Calculations --
_eff_can_dims = (_eff_orient == 1) ? [_d0_base[0], _d0_base[2], _d0_base[1]]
              : ((_eff_orient == 2) ? [_d0_base[1], _d0_base[2], _d0_base[0]]
              : [_d0_base[0], _d0_base[1], _d0_base[2]]);
_eff_can_x = _eff_can_dims[0];
_eff_can_y = _eff_can_dims[1];
_eff_can_z = _eff_can_dims[2];

_eff_nx   = _eff_fit[2];
_eff_ny   = _eff_fit[3];
_eff_lvls = _eff_fit[4];
_eff_rot  = _eff_fit[5];

_eff_span_x = (_eff_rot == 0)
    ? _box_width + max(0, _eff_nx - 1) * (_box_width - _nest_depth + container_gap)
    : _box_depth + max(0, _eff_nx - 1) * (_box_depth + container_gap);
_eff_span_y = (_eff_rot == 0)
    ? _box_depth + max(0, _eff_ny - 1) * (_box_depth + container_gap)
    : _box_width + max(0, _eff_ny - 1) * (_box_width - _nest_depth + container_gap);
_eff_span_z = _eff_lvls * _box_total_height;

// Loading tray fitment (upright orientation only)
_u_span_x = (_as_built_f0[5] == 0)
    ? _box_width + max(0, _as_built_f0[2] - 1) * (_box_width - _nest_depth + container_gap)
    : _box_depth + max(0, _as_built_f0[2] - 1) * (_box_depth + container_gap);
_u_span_z = _as_built_f0[4] * _box_total_height;

tray_avail_end_x  = max(0, (_d0_base[0] - _u_span_x) / 2);
tray_req_end_x    = tray_handle_thickness + tray_clearance;
tray_avail_top_z  = max(0, _d0_base[2] - _u_span_z);
tray_req_bottom_z = tray_bottom_thickness + tray_clearance;
_tray_compatible  = (_eff_orient == 0) && (tray_avail_end_x >= tray_req_end_x) && (tray_avail_top_z >= tray_req_bottom_z);
_tray_valid       = _has_can && _tray_compatible;
_tray_active      = loading_tray_enable && _tray_valid;

_eff_span_z_with_tray   = _eff_span_z + (_tray_active ? tray_bottom_thickness : 0);
_eff_tray_handle_take_x = _tray_active ? 2 * (tray_handle_thickness + tray_clearance) : 0;

// Desiccant remaining space & winning placement evaluation
_des_c_extra = dessicant_stack_clearance;
_des_w       = dessicant_wall_thickness;
_des_seg_lim = dessicant_max_size;

// Candidate 1: Side X (along can length end)
_des_raw_x1 = max(0, _eff_can_x - _eff_span_x - _eff_tray_handle_take_x);
_des_raw_y1 = _eff_can_y;
_des_raw_z1 = _eff_can_z;
_des_cx1    = max(0, _des_raw_x1 - 2 * _des_c_extra);
_des_cy1    = max(0, _des_raw_y1 - 2 * _des_c_extra);
_des_cz1    = max(0, _des_raw_z1 - 2 * _des_c_extra);
_des_segy1  = max(1, ceil(_des_cy1 / _des_seg_lim));
_des_segz1  = max(1, ceil(_des_cz1 / _des_seg_lim));
_des_suby1  = (_des_cy1 - (_des_segy1 - 1) * 2 * _des_c_extra) / _des_segy1;
_des_subz1  = (_des_cz1 - (_des_segz1 - 1) * 2 * _des_c_extra) / _des_segz1;
_des_ix1    = max(0, _des_cx1 - 2 * _des_w);
_des_iy1    = max(0, _des_suby1 - 2 * _des_w);
_des_iz1    = max(0, _des_subz1 - 2 * _des_w);
_des_vol1   = (_des_ix1 >= 6 && _des_iy1 >= 6 && _des_iz1 >= 6) ? (_des_segy1 * _des_segz1 * _des_ix1 * _des_iy1 * _des_iz1) : 0;
_des_unit_dims1 = [_des_cx1, _des_suby1, _des_subz1];
_des_unit_cnt1  = _des_segy1 * _des_segz1;

// Candidate 2: Side Y (along can width side)
_des_raw_x2 = max(0, _eff_can_x - _eff_tray_handle_take_x);
_des_raw_y2 = max(0, _eff_can_y - _eff_span_y);
_des_raw_z2 = _eff_can_z;
_des_cx2    = max(0, _des_raw_x2 - 2 * _des_c_extra);
_des_cy2    = max(0, _des_raw_y2 - 2 * _des_c_extra);
_des_cz2    = max(0, _des_raw_z2 - 2 * _des_c_extra);
_des_segx2  = max(1, ceil(_des_cx2 / _des_seg_lim));
_des_segz2  = max(1, ceil(_des_cz2 / _des_seg_lim));
_des_subx2  = (_des_cx2 - (_des_segx2 - 1) * 2 * _des_c_extra) / _des_segx2;
_des_subz2  = (_des_cz2 - (_des_segz2 - 1) * 2 * _des_c_extra) / _des_segz2;
_des_ix2    = max(0, _des_subx2 - 2 * _des_w);
_des_iy2    = max(0, _des_cy2 - 2 * _des_w);
_des_iz2    = max(0, _des_subz2 - 2 * _des_w);
_des_vol2   = (_des_ix2 >= 6 && _des_iy2 >= 6 && _des_iz2 >= 6) ? (_des_segx2 * _des_segz2 * _des_ix2 * _des_iy2 * _des_iz2) : 0;
_des_unit_dims2 = [_des_subx2, _des_cy2, _des_subz2];
_des_unit_cnt2  = _des_segx2 * _des_segz2;

// Candidate 3: Top (resting on top of ammo boxes, within stacking lip)
_des_raw_z3 = max(0, _eff_can_z - _eff_span_z_with_tray);
_des_cz3    = max(0, _des_raw_z3 - 2 * _des_c_extra);
_stag_top   = _square ? 0 : _stag_of(_use_rows);
_box_lip_w  = max(20.0, _box_width - 2 * _stag_top - 2 * (_lip_inset + stacking_lip_width));
_box_lip_d  = max(20.0, _box_depth - 2 * (_lip_inset + stacking_lip_width));
_des_lip_x  = (_eff_rot == 0) ? _box_lip_w : _box_lip_d;
_des_lip_y  = (_eff_rot == 0) ? _box_lip_d : _box_lip_w;
_des_cx3    = max(0, _des_lip_x - 2 * _des_c_extra);
_des_cy3    = max(0, _des_lip_y - 2 * _des_c_extra);
_des_segx3  = max(1, ceil(_des_cx3 / _des_seg_lim));
_des_segy3  = max(1, ceil(_des_cy3 / _des_seg_lim));
_des_subx3  = (_des_cx3 - (_des_segx3 - 1) * 2 * _des_c_extra) / _des_segx3;
_des_suby3  = (_des_cy3 - (_des_segy3 - 1) * 2 * _des_c_extra) / _des_segy3;
_des_ix3    = max(0, _des_subx3 - 2 * _des_w);
_des_iy3    = max(0, _des_suby3 - 2 * _des_w);
_des_iz3    = max(0, _des_cz3 - 2 * _des_w);
_des_top_units_per_box = _des_segx3 * _des_segy3;
_des_unit_cnt3  = max(1, _eff_nx * _eff_ny * _des_top_units_per_box);
_des_vol3   = (_des_ix3 >= 6 && _des_iy3 >= 6 && _des_iz3 >= 6 && _eff_nx * _eff_ny > 0) ? (_des_unit_cnt3 * _des_ix3 * _des_iy3 * _des_iz3) : 0;
_des_unit_dims3 = [_des_subx3, _des_suby3, _des_cz3];

// Winning desiccant candidate
_max_des_vol = max(_des_vol1, max(_des_vol2, _des_vol3));
_des_winner  = (_max_des_vol <= 0) ? "none"
             : ((_max_des_vol == _des_vol3) ? "top"
             : ((_max_des_vol == _des_vol1) ? "side_x" : "side_y"));

_des_has_custom = (dessicant_custom_dims[0] > 0 && dessicant_custom_dims[1] > 0 && dessicant_custom_dims[2] > 0);
_des_valid = _des_has_custom || (_has_can && _des_winner != "none");

_des_dims = _des_has_custom
    ? dessicant_custom_dims
    : ((_des_winner == "top") ? _des_unit_dims3
    : ((_des_winner == "side_x") ? _des_unit_dims1
    : ((_des_winner == "side_y") ? _des_unit_dims2 : [35, 45, 60])));

_des_count = (_des_winner == "top") ? _des_unit_cnt3
           : ((_des_winner == "side_x") ? _des_unit_cnt1
           : ((_des_winner == "side_y") ? _des_unit_cnt2 : 1));

// -- Multi-Orientation Container Fitment Calculations --
function _dyn_row_pitch(pat) =
    (pat == "hex") ? (1.5 * (_cell_insc_r / cos(30))) : (2 * _cell_insc_r);
function _dyn_nest_depth(pat) =
    (pat == "hex") ? _nest_depth : 0;
function _dyn_share_run(L, n, pat)   = (L - (n - 1) * container_gap + (n - 1) * _dyn_nest_depth(pat)) / n;
function _dyn_share_cross(L, m, pat) = (L - (m - 1) * container_gap) / m;

function _dyn_rows(d, pat) =
    let(max_r = min(container_max_rows, 40))
    (d < 2 * _halo_y) ? 0 : min(max_r, floor((d - 2 * _halo_y) / _dyn_row_pitch(pat)) + 1);

function _dyn_cols(w, r, pat) =
    let(max_c = min(container_max_columns, 40),
        s = (pat == "hex" && r >= 2) ? _cell_insc_r : 0)
    (w < 2 * _halo_x + s + 2 * _clip_wall_gap_x) ? 0 : min(max_c, floor((w - s - 2 * _halo_x - 2 * _clip_wall_gap_x) / (2 * _cell_insc_r)) + 1);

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
      ? [tot_rds, orient_name, r, c, nx, ny, lvls, pat, rds_per_box, o, orient_idx]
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
        match = [for (a = acc) if (a[0] == cur[0] && a[1] == cur[1] && a[7] == cur[7] && a[4] == cur[4] && a[5] == cur[5] && a[6] == cur[6]) 1])
    (len(match) > 0) ? _dedup_fit(v, i + 1, acc) : _dedup_fit(v, i + 1, concat(acc, [cur]));

_fit_ranked = _dedup_fit(_sort_fit(_fit_all_raw));

// ============================================================
//  SECTION 2: CHECKS AND DIAGNOSTICS
// ============================================================

module _warn(ok, msg) {
    if (_ready && !ok) {
        if (strict_checks) assert(false, str("STRICT: ", msg));
        else echo(str("WARNING: ", msg));
    }
}

if (render_part != "assembly_preview") {
    assert(_has_cart, "Please select a valid cartridge from the dropdown before exporting.");
    assert(_has_rows, "box_rows must be greater than 0.");
    assert(_has_cols, "box_columns must be greater than 0.");
    assert(!is_undef(_CART), str("\n\n  !! CARTRIDGE NOT FOUND: '", selected_cartridge_name, "'\n  Must match name[0] in cartridge_db.scad.\n"));
    assert(percent_cartridge_exposed > 0 && percent_cartridge_exposed < 100, "percent_cartridge_exposed must be 0-100 (exclusive).");
    assert(_seam_z > box_bottom_thickness, "Pocket depth <= 0 -- reduce percent_cartridge_exposed.");
    assert(!_bottleneck || _body_l > 0.5, str("Bottleneck geometry does not close: neck (", _neck_l, ") + shoulder cone (", _shld_axial, ") >= case length (", _case_len, "). The case polygon would self-intersect."));
}

// -- Height stack --
_is_shotshell = (cart_headspace_type(_CART) == "rimmed" && cart_bullet_nose(_CART) == "FP" && _case_len == _cart_col && _bullet_r > 5);
_warn(_is_shotshell || _bullet_h > 0.5, str("Exposed bullet length is ", _bullet_h, " mm -- check col vs case_length in the DB."));
_warn(_pocket_depth < _cart_col + _length_clearance - _rim_t, str("Rim buried in pocket block (depth ", _pocket_depth, " vs rim seat ", _cart_col + _length_clearance - _rim_t, ")."));
_warn(_lid_wall_height > lid_rail_height + lid_rail_clearance, str("Lid wall (", _lid_wall_height, ") shorter than rail (", lid_rail_height + lid_rail_clearance, ") -- groove will breach the ceiling."));

// -- Rail joint --
_warn(lid_rail_flare > 0, "lid_rail_flare = 0: the lid will lift straight off.");
_warn(min(_skin_lid, _skin_base) >= lid_rail_skin, str("Joint leaves only ", min(_skin_lid, _skin_base), " mm (want ", lid_rail_skin, "). lid skin=", _skin_lid, " base tongue=", _skin_base, "."));
_warn(lid_rail_style != "half" || atan(lid_rail_flare / lid_rail_height) <= 45, str("Tongue overhang ", atan(lid_rail_flare / lid_rail_height), " deg from vertical."));

// -- Lid pre-tension / inward cant advisory for long or tall boxes --
if (_ready && (_box_width >= 180 || _lid_wall_height >= 20 || _is_shotshell) && lid_flex_pretension < 0.15) {
    echo(str("ADVISORY: Long box span (", round(_box_width * 10) / 10, " mm) or tall lid walls (", round(_lid_wall_height * 10) / 10, " mm) are prone to cooling shrinkage/splay. Consider increasing lid_flex_pretension to 0.15 - 0.25 mm for a snug lid fit."));
}

// -- Printability & Feature Size Checks (0.38mm minimum, 0.76mm strength recommendation) --
_pocket_web_min = box_inner_wall_thickness;
_warn(_pocket_web_min >= 0.76, str("Inter-pocket web thickness (", round(_pocket_web_min * 100) / 100, " mm) is below 0.76 mm strength recommendation."));
_warn(_pocket_web_min >= 0.38, str("Inter-pocket web thickness (", round(_pocket_web_min * 100) / 100, " mm) is below 0.38 mm minimum printable size."));

_warn(lid_detent_diameter >= 0.76, str("Lid detent diameter (", lid_detent_diameter, " mm) is below 0.76 mm strength recommendation."));
_warn(lid_detent_diameter >= 0.38, str("Lid detent diameter (", lid_detent_diameter, " mm) is below 0.38 mm minimum printable size."));

_warn(stacking_lip_width >= 0.76, str("Stacking lip width (", stacking_lip_width, " mm) is below 0.76 mm strength recommendation."));
_warn(stacking_lip_width >= 0.38, str("Stacking lip width (", stacking_lip_width, " mm) is below 0.38 mm minimum printable size."));
_warn(_lip_inset >= 0.76, str("Outer wall rim past stacking lip groove (", round(_lip_inset * 100) / 100, " mm) is below 0.76 mm strength recommendation."));

if (locking_latch_enable) {
    _warn(locking_latch_detent_diameter >= 0.76, str("Latch detent diameter (", locking_latch_detent_diameter, " mm) is below 0.76 mm strength recommendation."));
    _warn(locking_latch_detent_diameter >= 0.38, str("Latch detent diameter (", locking_latch_detent_diameter, " mm) is below 0.38 mm minimum printable size."));
    _warn(_remaining_web >= 0.76, str("Remaining rail/web thickness behind latch (", round(_remaining_web * 100) / 100, " mm) is below 0.76 mm printable strength limit. Increase box_outer_side_wall_thickness or decrease locking_latch_thickness."));

    // Latch dovetail engagement in lid sidewall
    _latch_lip = (_latch_t - _latch_c_y) * tan(_latch_ang);
    _warn(_latch_lip >= 0.60, str("Latch dovetail retaining undercut (", round(_latch_lip * 100) / 100, " mm) is below 0.60 mm strength recommendation for lid wall engagement. Increase locking_latch_thickness or locking_latch_angle."));
    _warn(_latch_lip >= 0.38, str("Latch dovetail retaining undercut (", round(_latch_lip * 100) / 100, " mm) is below 0.38 mm minimum printable feature size -- latch risks pulling free from lid wall."));
    _warn(_latch_t >= 1.0, str("Latch penetration depth into lid wall (", round(_latch_t * 100) / 100, " mm) is insufficient for secure engagement."));

    // Print-in-place latch thickness checks
    _latch_eff_t  = _latch_t - _latch_c_y;
    _latch_core_t = _latch_eff_t - (grip_pattern_enable ? grip_pattern_depth : 0);
    _warn(_latch_eff_t >= 1.14, str("Effective printed latch thickness (", round(_latch_eff_t * 100) / 100, " mm after Y clearance) is below 1.14 mm recommended for print-in-place reliability. Increase box_outer_side_wall_thickness, increase locking_latch_thickness, or select plated printing."));
    _warn(_latch_eff_t >= 0.80, str("Effective printed latch thickness (", round(_latch_eff_t * 100) / 100, " mm) is too thin for a print-in-place slider (minimum 0.8 mm required)."));
    if (grip_pattern_enable) {
        _warn(_latch_core_t >= 0.76, str("Latch core thickness behind grip texture (", round(_latch_core_t * 100) / 100, " mm) is below 0.76 mm strength recommendation. Decrease grip_pattern_depth or increase locking_latch_thickness."));
        _warn(_latch_core_t >= 0.38, str("Latch core thickness behind grip texture (", round(_latch_core_t * 100) / 100, " mm) is below 0.38 mm minimum printable size."));
    }
}

module _print_diagnostics() {
    if (_ready) {
        // -- Summary --
        echo("========================================");
        echo("Cartridge:", cart_name(_CART), " Base dia:", cart_base_diameter(_CART), " Rim dia:", _rim_r * 2, " Case:", _case_len, " COL:", _cart_col);
        if (_clip_active) echo("Stripper clip mode:", stripper_clip_mode, " Preset:", stripper_clip_preset, " Col gap:", stripper_clip_col_gap);
        echo("Packing:", packing_pattern, str(_use_rows, "rx", _use_cols, "c"), "=", _num_rnds, " Pitch X:", _col_pitch_x, " Y:", _row_pitch_y, " stagger:", _row_stagger_x);
        echo("Box WxDxH:", _box_width, "x", _box_depth, "x", _box_total_height, " Halo r:", _halo_r);
        echo("Seam z:", _seam_z, "(", _seam_z / layer_height, "layers)  Ceiling z:", _ceiling_z, " Lid wall h:", _lid_wall_height, " Exposed:", _exposed_height);
        echo("Rail:", lid_rail_style, " lid skin:", _skin_lid, " base tongue:", _skin_base, " detents:", len(_detent_x_list), " pre-tension bow:", lid_flex_pretension, "mm");
        if (locking_latch_enable) echo("Active locking latch: dovetail slider width", locking_latch_width, "travel", locking_latch_travel, "clearance X:", _latch_c_x, "Y:", _latch_c_y);
        if (rail_end_interlock_enable) echo("Horizontal anti-lift interlock: forward (+X) pin dia", rail_end_interlock_diameter, "len", rail_end_interlock_length);
        if (rear_interlock_enable) echo("Horizontal anti-lift interlock: rear (-X) pin dia", rear_interlock_diameter, "len", rear_interlock_length);
        echo("---------------- PRINT BED REQUIRED ----------------");
        echo(str("  BOX BODY only:  ", _box_bed_x, " x ", _box_bed_y, " mm  (diagonal: ", round(_box_bed_diag * 10) / 10, " mm)"));
        echo(str("  LID only:       ", _lid_bed_x, " x ", _lid_bed_y, " mm  (diagonal: ", round(_lid_bed_diag * 10) / 10, " mm)"));
        echo(str("  Plated combined (", _pl_a ? "rows_y" : "rows_x", "): ", _pl_a ? _pl_a_x : _pl_b_x, " x ", _pl_a ? _pl_a_y : _pl_b_y, " mm"));
        echo("========================================");

        if (container_check && _has_can) {
            echo(str("-------- Container: ", container_preset, " (As-Built Best: ", can_orientation_name(_eff_orient), ") --------"));
            echo(str("  Interior envelope: ", _eff_can_x, " x ", _eff_can_y, " x ", _eff_can_z, " mm  (usable: ", _eff_can_x - 2 * container_gap, " x ", _eff_can_y - 2 * container_gap, " x ", _eff_can_z - container_gap, " mm)"));
            if (can_is_trapezoidal(_ctr_can) && _eff_orient == 0) {
                echo(str("  Trapezoidal drafted can: top expands to ", _ctr_can_tx, " x ", _ctr_can_ty, " mm"));
                echo(str("  Trapezoidal draft angles: length end = ", can_draft_angle_x(_ctr_can), " deg, width side = ", can_draft_angle_y(_ctr_can), " deg"));
            }
            echo(str("  AS BUILT CONFIGURATION (Most Efficient: ", can_orientation_name(_eff_orient), "): ", _eff_fit[0], " boxes (", box_rows, "rx", box_columns, "c pockets each = ", _num_rnds, " rds/box), ", _eff_fit[1], " rounds total across ", _eff_fit[4], " level(s) (", _eff_fit[2], "x", _eff_fit[3], " boxes/level, rot ", _eff_fit[5], " deg)."));

            if (_as_built_f0[0] == _best_as_built_boxes && _eff_orient != 0 && _as_built_f0[0] > 0)
                echo(str("  Alternative orientation (Upright): ", _as_built_f0[0], " boxes, ", _as_built_f0[1], " rounds total across ", _as_built_f0[4], " level(s) (", _as_built_f0[2], "x", _as_built_f0[3], " boxes/level, rot ", _as_built_f0[5], " deg)."));

            if (_as_built_f1[0] == _best_as_built_boxes && _eff_orient != 1 && _as_built_f1[0] > 0)
                echo(str("  Alternative orientation (On Side): ", _as_built_f1[0], " boxes, ", _as_built_f1[1], " rounds total across ", _as_built_f1[4], " level(s) (", _as_built_f1[2], "x", _as_built_f1[3], " boxes/level, rot ", _as_built_f1[5], " deg)."));

            if (_as_built_f2[0] == _best_as_built_boxes && _eff_orient != 2 && _as_built_f2[0] > 0)
                echo(str("  Alternative orientation (On End): ", _as_built_f2[0], " boxes, ", _as_built_f2[0] * _num_rnds, " rounds total across ", _as_built_f2[4], " level(s) (", _as_built_f2[2], "x", _as_built_f2[3], " boxes/level, rot ", _as_built_f2[5], " deg)."));

            if (_eff_orient == 0) {
                if (_tray_compatible) {
                    echo(str("  Loading Tray Fit: COMPATIBLE in upright can (End gap: ", round(tray_avail_end_x * 10) / 10, " mm >= ", tray_req_end_x, " mm; Top gap: ", round(tray_avail_top_z * 10) / 10, " mm >= ", tray_req_bottom_z, " mm).", _tray_active ? " [ACTIVE]" : " [Set loading_tray_enable to Enabled to generate]"));
                } else {
                    echo(str("  Loading Tray Fit: INSUFFICIENT SPACE in upright can.",
                             tray_avail_end_x < tray_req_end_x ? str(" End gap (", round(tray_avail_end_x * 10) / 10, " mm) < ", tray_req_end_x, " mm required for handles.") : "",
                             tray_avail_top_z < tray_req_bottom_z ? str(" Top gap (", round(tray_avail_top_z * 10) / 10, " mm) < ", tray_req_bottom_z, " mm required for base.") : ""));
                }
            }

            echo("------ DESICCANT CONTAINER PLACEMENT ANALYSIS ------");
            echo(str("  Candidate Side X (End space):  raw ", round(_des_raw_x1 * 10) / 10, "x", round(_des_raw_y1 * 10) / 10, "x", round(_des_raw_z1 * 10) / 10, " mm -> internal vol: ", round(_des_vol1 / 100) / 10, " cm3 (", _des_unit_cnt1, " unit(s) of ", round(_des_unit_dims1[0] * 10) / 10, "x", round(_des_unit_dims1[1] * 10) / 10, "x", round(_des_unit_dims1[2] * 10) / 10, " mm)"));
            echo(str("  Candidate Side Y (Side space): raw ", round(_des_raw_x2 * 10) / 10, "x", round(_des_raw_y2 * 10) / 10, "x", round(_des_raw_z2 * 10) / 10, " mm -> internal vol: ", round(_des_vol2 / 100) / 10, " cm3 (", _des_unit_cnt2, " unit(s) of ", round(_des_unit_dims2[0] * 10) / 10, "x", round(_des_unit_dims2[1] * 10) / 10, "x", round(_des_unit_dims2[2] * 10) / 10, " mm)"));
            echo(str("  Candidate Top (Above boxes):   raw ", round(_des_lip_x * 10) / 10, "x", round(_des_lip_y * 10) / 10, "x", round(_des_raw_z3 * 10) / 10, " mm -> internal vol: ", round(_des_vol3 / 100) / 10, " cm3 (", _des_unit_cnt3, " unit(s) of ", round(_des_unit_dims3[0] * 10) / 10, "x", round(_des_unit_dims3[1] * 10) / 10, "x", round(_des_unit_dims3[2] * 10) / 10, " mm)"));
            if (_des_winner != "none") {
                echo(str("  WINNING DESICCANT FIT: ", (_des_winner == "top" ? "TOP (on upper ammo box lids)" : (_des_winner == "side_x" ? "SIDE X (can end wall)" : "SIDE Y (can side wall)")), " -> Total internal volume: ", round(_max_des_vol / 100) / 10, " cm3 across ", _des_count, " canister(s)."));
                echo(str("  CANISTER DIMENSIONS: ", round(_des_dims[0] * 10) / 10, " x ", round(_des_dims[1] * 10) / 10, " x ", round(_des_dims[2] * 10) / 10, " mm (WxDxH). Render part: 'dessicant_holder' or 'dessicant_funnel'."));
            } else {
                echo("  DESICCANT FIT: Ammo boxes occupy entire usable interior envelope with insufficient clearance for desiccant holder (<6mm interior).");
            }
            echo("---------------------------------------------------");

            if (container_ideal_fill_enable && container_orientation == 0 && can_is_trapezoidal(_ctr_can)) {
                echo("------ IDEAL TRAPEZOIDAL FILL TIER BREAKDOWN ------");
                for (k = [0 : _ctr_levels - 1]) {
                    t_rc = _ideal_tier_rc(k);
                    t_rds = t_rc[0] * t_rc[1];
                    t_bx = _pk_main[0] * _pk_main[1];
                    t_tot = t_bx * t_rds;
                    echo(str("  Tier ", k, " (Z = ", k * _box_total_height, " mm): ", t_rc[0], "rx", t_rc[1], "c pockets = ", t_rds, " rds/box, ", t_bx, " boxes = ", t_tot, " rounds"));
                }
                echo(str("  Base capacity (Tier 0 only): ", _pk_base_total_rds, " rounds"));
                echo(str("  Ideal Tiered capacity:       ", _pk_ideal_total_rds, " rounds"));
                echo(str("  Capacity gained:             +", _pk_ideal_gain, " rounds (+", (_pk_base_total_rds > 0 ? round(_pk_ideal_gain * 1000 / _pk_base_total_rds) / 10 : 0), "%)"));
                echo(str("  ACTIVE GENERATION: Producing TIER ", _tier_sel, " box (", _use_rows, "rx", _use_cols, "c pockets = ", _use_rows * _use_cols, " rds/box)"));
                if (_use_rows != _below_rows || _use_cols != _below_cols) {
                    echo(str("  Stacking base recess: compatible with ", _use_rows, "rx", _use_cols, "c and lower tier ", _below_rows, "rx", _below_cols, "c (", len(_stack_x_offsets) * len(_stack_y_offsets), " position(s))"));
                }
                if (_pk_main[0] * _pk_main[1] == 0) {
                    echo("  WARNING: Box footprint exceeds usable container floor at Tier 0 (Z=0). Adjust box_outer_end_wall_thickness, cavity clearances, or arrangement to fit the can floor.");
                }
                echo("---------------------------------------------------");
            }

            echo("------ TOP AMMO CAN FITMENT LEADERBOARD (by capacity) ------");
            max_rank_idx = min(container_top_results_count - 1, len(_fit_ranked) - 1);
            if (max_rank_idx >= 0) for (idx = [0 : max_rank_idx]) {
                res = _fit_ranked[idx];
                echo(str("  ", res[0], " rds = ", res[1], " ", res[4], "x", res[5], "x", res[6], " ", res[7], " boxes (", res[2], "rx", res[3], "c pockets = ", res[8], " rds/box)"));
            }
            echo("------------------------------------------------------------");
        }
    }
}
_print_diagnostics();

//  SECTION 3: PURE FUNCTIONS
// ============================================================

function pocket_x(col, row) = _halo_x + _clip_wall_gap_x + col * _col_pitch_x + ((row % 2 == 1) ? _row_stagger_x : 0);
function pocket_y(row) = _halo_y + _clip_first_row_gap + row * _row_pitch_y;
function _label_lines(v) = is_string(v) ? [v] : v;
function _sum(v, i = 0, e = undef) = let (n = is_undef(e) ? len(v) : e) i >= n ? 0 : v[i] + _sum(v, i + 1, n);
function _cart_label_lines() = concat(_label_lines(cart_name(_CART)), label_show_count ? [str(_num_rnds, label_count_suffix)] : []);
function _face_size(face) = (face == "lid_top") ? label_size_lid : label_size_side;
_line_width = 0.42;
function _is_box_face(face) = (face == "box_front" || face == "box_back");
_inset_tb_lid = !is_undef(inset_text_backing_lid) ? inset_text_backing_lid : (!is_undef(text_backing_inset_lid) ? text_backing_inset_lid : (!is_undef(text_backing_lid_inset) ? text_backing_lid_inset : true));
_inset_tb_box = !is_undef(inset_text_backing_box) ? inset_text_backing_box : (!is_undef(text_backing_inset_box) ? text_backing_inset_box : (!is_undef(text_backing_box_inset) ? text_backing_box_inset : true));
function _tb_is_inset(face) = _is_box_face(face) ? _inset_tb_box : _inset_tb_lid;
function _tb_inset(face) = !_tb_is_inset(face) ? 0 : (_is_box_face(face) ? max(text_backing_inset, _line_width) : text_backing_inset);
function _face_avail(face) = (face == "lid_top") ? lid_panel_thickness : _wall_side;
function _tb_req_t(face) = _is_box_face(face) ? max(text_backing_thickness, 2 * _line_width) : text_backing_thickness;
function _tb_t(face) = min(_tb_req_t(face), _face_avail(face) - _tb_inset(face) - _line_width);
function _label_t(face) = max(label_depth, _tb_inset(face) + _tb_t(face));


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
    else if (type == "rn_pistol")                            _ogive(r, h, 1.5);
    else if (type == "rn_rifle" || type == "spire_point")   _ogive(r, h, 4);
    else if (type == "hp_pistol")                            _nose_hp(r, h, 1.5, cavity);
    else if (type == "hp_rifle")                             _nose_hp(r, h, 4, cavity);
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
    for (row = [0 : _use_rows - 1], col = [0 : _use_cols - 1])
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
        // Individual rows
        for (row = [0 : rows - 1]) hull() for (col = [0, cols - 1])
            translate([_halo_x + col * _col_pitch_x + ((row % 2 == 1) ? s : 0), _halo_y + row * _row_pitch_y]) circle(r = _halo_x);
        // Connect adjacent rows smoothly without flat-edge punchouts
        if (rows > 1) {
            for (row = [0 : rows - 2]) {
                hull() {
                    for (col = [0, cols - 1])
                        translate([_halo_x + col * _col_pitch_x + ((row % 2 == 1) ? s : 0), _halo_y + row * _row_pitch_y]) circle(r = _halo_x);
                    for (col = [0, cols - 1])
                        translate([_halo_x + col * _col_pitch_x + (((row + 1) % 2 == 1) ? s : 0), _halo_y + (row + 1) * _row_pitch_y]) circle(r = _halo_x);
                }
            }
        }
        // Smooth tangent radius corner extension at flat sidewall transitions
        // Row 0 transitions smoothly into flat side Y=0 with solid rail support
        hull() {
            for (col = [0, cols - 1]) {
                translate([_halo_x + col * _col_pitch_x, _halo_y]) circle(r = _halo_x);
                translate([_halo_x + col * _col_pitch_x, _halo_x]) circle(r = _halo_x);
            }
        }
        // Last row transitions smoothly into flat side Y=D with solid rail support
        s_last = ((rows - 1) % 2 == 1) ? s : 0;
        hull() {
            for (col = [0, cols - 1]) {
                translate([_halo_x + col * _col_pitch_x + s_last, _halo_y + (rows - 1) * _row_pitch_y]) circle(r = _halo_x);
                translate([_halo_x + col * _col_pitch_x + s_last, D - _halo_x]) circle(r = _halo_x);
            }
        }
        // Squared and rounded corner at +Y / -X when last row is offset (even row count)
        // Anchored at pocket center (X_p, Y_p) to ensure consistent end and side wall thicknesses
        // Flat face at X=s preserves tight end-to-end nesting without protruding into valley
        if (s_last > 0) {
            cr = min(box_corner_radius, _wall_end);
            X_p = _halo_x + s_last;
            Y_p = _halo_y + (rows - 1) * _row_pitch_y;
            hull() {
                translate([s_last + cr, D - cr]) circle(r = cr);
                polygon([[s_last, Y_p], [X_p, Y_p], [X_p, D], [s_last + cr, D]]);
            }
        }
    }
}

module profile_outer_2d() { profile_outer_gen(_use_cols, _use_rows); }

module profile_cavity_2d() {
    if (_square) {
        W = _bw_of(_use_cols, _use_rows);
        D = _bd_of(_use_rows);
        cr_in = max(0, _corner_r - min(_wall_end, _wall_side));
        if (cr_in > 0.1) {
            translate([_wall_end + cr_in, _wall_side + cr_in])
                offset(r = cr_in)
                    square([W - 2 * (_wall_end + cr_in), D - 2 * (_wall_side + cr_in)]);
        } else {
            translate([_wall_end, _wall_side])
                square([W - 2 * _wall_end, D - 2 * _wall_side]);
        }
    } else {
        r_c = _governing_r + cavity_side_clearance;
        s = _stag_of(_use_rows);
        for (row = [0 : _use_rows - 1]) hull() for (col = [0, _use_cols - 1])
            translate([_halo_x + col * _col_pitch_x + ((row % 2 == 1) ? s : 0), _halo_y + row * _row_pitch_y])
                circle(r = r_c);
        if (_use_rows > 1) {
            for (row = [0 : _use_rows - 2]) {
                hull() {
                    for (col = [0, _use_cols - 1])
                        translate([_halo_x + col * _col_pitch_x + ((row % 2 == 1) ? s : 0), _halo_y + row * _row_pitch_y])
                            circle(r = r_c);
                    for (col = [0, _use_cols - 1])
                        translate([_halo_x + col * _col_pitch_x + (((row + 1) % 2 == 1) ? s : 0), _halo_y + (row + 1) * _row_pitch_y])
                            circle(r = r_c);
                }
            }
        }
        // Squared and rounded inner corner at +Y / -X when last row is offset (even row count)
        // Matches profile_outer_gen squaring so side wall maintains uniform _wall_side thickness
        // and remains flat on the inside so lid can slide freely over rails and cartridges
        s_last = ((_use_rows - 1) % 2 == 1) ? s : 0;
        if (s_last > 0) {
            D = _bd_of(_use_rows);
            cr = min(box_corner_radius, _wall_end);
            cr_in = max(0, cr - min(_wall_end, _wall_side));
            X_p = _halo_x + s_last;
            Y_p = _halo_y + (_use_rows - 1) * _row_pitch_y;
            X_in = s_last + _wall_end;
            Y_in = D - _wall_side;
            if (cr_in > 0.1) {
                hull() {
                    translate([X_in + cr_in, Y_in - cr_in]) circle(r = cr_in);
                    polygon([[X_in, Y_p], [X_p, Y_p], [X_p, Y_in], [X_in + cr_in, Y_in]]);
                }
            } else {
                polygon([[X_in, Y_p], [X_p, Y_p], [X_p, Y_in], [X_in, Y_in]]);
            }
        }
    }
}

module profile_lip_gen(cols, rows, inset, width) {
    difference() {
        offset(delta = -inset) profile_outer_gen(cols, rows);
        offset(delta = -(inset + width)) profile_outer_gen(cols, rows);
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

module base_closure_chamfer() {
    c = max(0.8, closure_chamfer);
    zt = _ceiling_z - box_lid_clearance;
    if (closure_chamfer > 0)
        _xz_bar([[_seam_x + 0.01, zt + 0.01], [_seam_x + 0.01, zt - c], [_seam_x - c, zt + 0.01]]);
    
    // Scalloped inner edge chamfer along the back wall contour
    // Provides a lead-in ramp when lid flexes/bows inward during closure
    n = 6;
    dz = c / n;
    intersection() {
        translate([-1, -1, zt - c - 0.01])
            cube([_seam_x + 1.1, _box_depth + 2, c + 0.05]);
        union() for (i = [0 : n - 1]) {
            z_curr = zt - c + i * dz;
            expansion = c * ((i + 1) / n);
            translate([0, 0, z_curr])
                linear_extrude(dz + 0.02)
                    difference() {
                        offset(delta = expansion) profile_cavity_2d();
                        profile_cavity_2d();
                    }
        }
    }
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

// 45 deg Printable Horizontal Anti-Lift Pin
// Flat base resting at z=0, 45 deg gable roof at the top, and 45 deg lead-in wedge nose.
// Completely self-supporting in FDM without supports.
// Conical horizontal anti-lift pin for printable self-centering engagement
module _conical_interlock_pin(L, r_base, r_tip = 0.4) {
    rotate([0, 90, 0])
        cylinder(r1 = r_base, r2 = max(0.1, r_tip), h = L, $fn = 24);
}

module closure_detents(grow = 0) {
    if (closure_detent_enable) {
        r_eff = _cd_r + grow;
        for (y = _cd_ys) {
            translate([_cd_x, y, _cd_z])
                sphere(r = r_eff, $fn = 24);
            // Solid reinforcing cylinder below sphere for solid contact with wall surface
            z_anchor = _ceiling_z - max(0.8, closure_chamfer) - 1.0;
            h_cyl = max(0.1, _cd_z - z_anchor);
            translate([_cd_x, y, z_anchor])
                cylinder(r = r_eff, h = h_cyl, $fn = 24);
        }
    }
}

// Rear horizontal anti-lift conical studs on box wall placed halfway between rail top and wall top
module rear_interlocks(grow = 0) {
    if (rear_interlock_enable) {
        z_rail_top = _seam_z + lid_rail_height;
        z_wall_top = _ceiling_z - box_lid_clearance;
        zc = (z_rail_top + z_wall_top) / 2;
        avail_h = z_wall_top - z_rail_top;
        rb = min(rear_interlock_diameter / 2, avail_h * 0.35) + grow;
        rt = max(0.15, (rb - grow) * 0.25 + grow);
        L  = rear_interlock_length;
        for (y = _el_ys) translate([_seam_x - 0.01, y, zc]) {
            _conical_interlock_pin(L, rb, rt);
        }
    }
}

// Effective clearances accounting for tolerances
_latch_c_x = locking_latch_clearance_x;
_latch_c_y = locking_latch_clearance_y;
_latch_c_v = locking_latch_vert_clearance;

function _dovetail_poly(w, t, ang, grow_x = 0, grow_y = 0) =
    let(w_out = w + 2 * grow_x,
        tt    = t + grow_y,
        w_in  = w_out + 2 * tt * tan(ang))
    [ [-w_out / 2, -grow_y], [w_out / 2, -grow_y], [w_in / 2, tt], [-w_in / 2, tt] ];

// Cutout track in lid sidewalls with internal travel stops (retains captive slider)
module locking_latch_track(grow = 0) {
    if (locking_latch_enable) {
        c_x = _latch_c_x + grow;
        c_y = _latch_c_y + grow;
        c_v = _latch_c_v;
        c_poly = _dovetail_poly(_latch_w, _latch_t, _latch_ang, c_x, c_y);
        c_sh_poly = _dovetail_poly(_latch_w + 2 * _latch_sh_w, _latch_t, _latch_ang, c_x, c_y);
        
        z_start = _seam_z + box_lid_clearance - _latch_travel - c_v - 0.2;
        z_len = _latch_h + _latch_travel + 2 * c_v + 0.4;
        
        // Stop ledge height: positioned c_v below shoulder in locked position for PIP separability
        z_locked_sh_bottom = (_seam_z + box_lid_clearance - _latch_travel + c_v) + (_latch_h - 2 * c_v - _latch_sh_h);
        z_stop = z_locked_sh_bottom - c_v;
        z_sh_len = (_seam_z + box_lid_clearance + _latch_h + c_v + 0.2) - z_stop;
        
        // Detents dimples in lid track:
        // Upper dimple at UP/open position, lower dimple at DOWN/locked position
        dz_open = _seam_z + box_lid_clearance + _latch_h * 0.5;
        dz_lock = dz_open - _latch_travel;

        // Assembly insertion notch for plated latch installation
        // Cuts open outer retaining dovetail lips so wide shoulder can be pressed into the track
        notch_w = _latch_w + 2 * _latch_sh_w + 2 * (_latch_t + c_y) * tan(_latch_ang) + 0.2;
        notch_h = _latch_sh_h + 2 * c_v + 0.3;
        z_notch = z_stop + _latch_travel * 0.65;
        
        for (side = [0, 1]) {
            y_tr = (side == 0) ? 0 : _box_depth;
            m_vec = (side == 0) ? [1, 1, 1] : [1, -1, 1];
            
            translate([_latch_x, y_tr, 0]) scale(m_vec) {
                // Main sliding channel
                translate([0, 0, z_start])
                    linear_extrude(z_len) polygon(c_poly);
                // Upper widened shoulder track (stops at z_stop ledge)
                translate([0, 0, z_stop])
                    linear_extrude(z_sh_len) polygon(c_sh_poly);
                // Assembly insertion notch through outer retaining wall
                translate([-notch_w / 2, -1.0, z_notch])
                    cube([notch_w, _latch_t + c_y + 1.2, notch_h]);
                // Open and closed position detent dimples on side walls bounded to track thickness
                // Centered on dovetail flank based on latch thickness
                t_det = _latch_t - _latch_c_y;
                w_det = _latch_w - 2 * _latch_c_x;
                y_det = c_y + t_det * 0.5;
                x_det = w_det / 2 + (t_det * 0.5) * tan(_latch_ang);
                r_dimple = locking_latch_detent_diameter / 2 + c_x;
                x_bound = _latch_w + 2 * _latch_sh_w + 2 * (_latch_t + c_y) * tan(_latch_ang) + 5;
                intersection() {
                    union() {
                        for (dz = [dz_open, dz_lock])
                            for (sx = [-x_det, x_det])
                                translate([sx, y_det, dz])
                                    sphere(r = r_dimple, $fn = 16);
                    }
                    translate([-x_bound, 0, -50])
                        cube([x_bound * 2, _latch_t + c_y, 200]);
                }
            }
        }
    }
}

// Cutout notch in box body sidewalls (engages slider when lowered in closed position)
// Cuts through side wall and rail tongue so slider dovetail drops cleanly into locked engagement
module locking_latch_recess(grow = 0) {
    if (locking_latch_enable) {
        c_x = _latch_c_x + grow + 0.05;
        c_y = _latch_c_y + grow + 0.05;
        c_poly = _dovetail_poly(_latch_w, _latch_t, _latch_ang, c_x, c_y);
        z_start = _seam_z - _latch_travel - _latch_c_v - 0.2;
        z_len = (lid_rail_height + _latch_travel + _latch_c_v + 0.5);
        for (side = [0, 1]) {
            y_tr = (side == 0) ? 0 : _box_depth;
            m_vec = (side == 0) ? [1, 1, 1] : [1, -1, 1];
            translate([_latch_x, y_tr, z_start]) scale(m_vec)
                linear_extrude(z_len) polygon(c_poly);
        }
    }
}

// -- Hexagonal Honeycomb Grip Texture Modules --
module hex_grip_panel(w, h, s = grip_pattern_size, d = grip_pattern_depth, lw = grip_pattern_line_width) {
    e_len = max(0.8, (s > 0 ? s : grip_pattern_size) / sqrt(3));
    min_w = 2 * e_len;
    min_h = e_len * sqrt(3);
    if (grip_pattern_enable && w >= min_w && h >= min_h && d > 0.05) {
        // Invert pattern so webbing between cells is debossed/cut into sides, leaving cells protruding
        difference() {
            translate([0, 0, -0.01])
                cube([w, h, d + 0.02]);
            honeycomb_pattern(
                width = w,
                depth = h,
                height = d + 0.04,
                edge_length = e_len,
                wall_thickness = lw,
                tolerance = 0.02
            );
        }
    }
}

// Single dovetail slider panel with captive retention shoulders, hexagonal grip texture, and detents
module _single_latch_panel() {
    c_x = _latch_c_x;
    c_y = _latch_c_y;
    c_v = _latch_c_v;
    h = _latch_h - 2 * c_v;
    sh_h = _latch_sh_h;
    sh_z0 = h - sh_h;
    w_det = _latch_w - 2 * c_x;
    t_det = _latch_t - c_y;
    poly_body = _dovetail_poly(w_det, t_det, _latch_ang, 0, 0);
    poly_sh   = _dovetail_poly(_latch_w + 2 * _latch_sh_w - 2 * c_x, t_det, _latch_ang, 0, 0);
    
    difference() {
        union() {
            // Lower body (standard width to drop into box recess)
            linear_extrude(sh_z0) polygon(poly_body);
            // Upper captive shoulder section (catches lid stop ledge)
            translate([0, 0, sh_z0])
                linear_extrude(sh_h) polygon(poly_sh);
            // Detent retention beads centered on side dovetail faces based on latch thickness
            y_det = t_det * 0.5;
            x_det = w_det / 2 + y_det * tan(_latch_ang);
            r_det = max(0.2, locking_latch_detent_diameter / 2 - 0.08);
            x_bound = _latch_w + 2 * _latch_sh_w + 2 * _latch_t * tan(_latch_ang) + 5;
            intersection() {
                union() {
                    for (sx = [-x_det, x_det])
                        translate([sx, y_det, h * 0.5])
                            sphere(r = r_det, $fn = 16);
                }
                translate([-x_bound, 0, h * 0.5 - locking_latch_detent_diameter])
                    cube([x_bound * 2, t_det, locking_latch_detent_diameter * 2]);
            }
        }
        // In open (UP) position, latch rides on rail along with lid
        // Subtract rail tongue profile with sliding clearance from inner wall
        z_off_up = _seam_z + box_lid_clearance + c_v;
        translate([-_latch_x, -c_y, -z_off_up])
            _rail_bar(0, max(lid_rail_clearance, c_y), false, _latch_x - _latch_w - 5, _latch_x + _latch_w + 5);
        
        // Debossed hexagonal honeycomb grip texture on outer face (Z-centered)
        if (grip_pattern_enable) {
            gw = (_latch_w - 2 * c_x) - 1.6;
            gh = h - 2.4;
            if (gw >= 2.0 && gh >= 2.0) {
                translate([-gw / 2, -0.01, 1.2]) rotate([90, 0, 0]) mirror([0, 0, 1])
                    hex_grip_panel(gw, gh);
            }
        }
        // Chamfer top and bottom outer edges for smooth entry
        translate([0, 0, -0.01]) rotate([45, 0, 0]) cube([_latch_w * 2 + 4, 1, 1], center = true);
        translate([0, 0, h + 0.01]) rotate([45, 0, 0]) cube([_latch_w * 2 + 4, 1, 1], center = true);
        
        // Lead-in chamfers on bottom dovetail flanks to smoothly guide latch into box recess without acting as shear ramp
        c_ch = 0.55;
        l_flk = (t_det + 2) / cos(_latch_ang);
        translate([w_det / 2, 0, 0]) rotate([0, 0, -_latch_ang])
            translate([0, l_flk / 2 - 0.5, 0]) rotate([0, 45, 0])
                cube([c_ch, l_flk, c_ch], center = true);
        translate([-w_det / 2, 0, 0]) rotate([0, 0, _latch_ang])
            translate([0, l_flk / 2 - 0.5, 0]) rotate([0, -45, 0])
                cube([c_ch, l_flk, c_ch], center = true);
    }
}

// Latch sliders in position (assembly preview, PIP, or locked)
module locking_latch(pos = "preview") {
    c_y = _latch_c_y;
    c_v = _latch_c_v;
    // When lid is open in preview, render in UP / unlocked position!
    // When pos=="pip" or "locked", render in DOWN / locked position with vertical clearance
    z_off = (pos == "pip" || pos == "locked")
        ? (_seam_z + box_lid_clearance - _latch_travel + c_v)
        : (_seam_z + box_lid_clearance + c_v); // UP / unlocked (default for open preview)
    
    color("Crimson") {
        translate([_latch_x, c_y, z_off])
            _single_latch_panel();
        translate([_latch_x, _box_depth - c_y, z_off])
            mirror([0, 1, 0]) _single_latch_panel();
    }
}

// Plated standalone latches (both panels flat on the build plate at Z=0)
module plate_latches_flat() {
    c_x = _latch_c_x;
    c_y = _latch_c_y;
    c_v = _latch_c_v;
    t_eff = _latch_t - c_y;
    h_eff = _latch_h - 2 * c_v;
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
    t = _wall_side;
    if (lid_rail_style == "half") polygon([[t - w, 0], [t, 0], [t, h], [t - w - ff, h]]);
    else polygon([[t / 2 - w / 2, 0], [t / 2 + w / 2, 0], [t / 2 + w / 2 + ff, h], [t / 2 - w / 2 - ff, h]]);
}

module _rail_bar(y_face, grow, flip, x0, x1, f = undef) {
    translate([x0, y_face, _seam_z]) rotate([90, 0, 90]) linear_extrude(x1 - x0) offset(delta = grow) mirror([flip ? 1 : 0, 0]) rail_profile_2d(f);
}

module lid_rails(grow = 0, cutter = false) {
    x0 = cutter ? _seam_x - 1 : _seam_x;
    x1 = cutter
        ? (_end_cap_on
            ? _rail_x_limit + lid_end_cap_gap
            : (rail_end_interlock_enable ? _rail_x_limit + rail_end_interlock_clearance : _box_width + 1))
        : _rail_x_limit;
    dy_pretension = cutter ? lid_flex_pretension : 0;
    if (cutter) {
        _rail_bar(0 + dy_pretension, grow, false, x0, x1);
        _rail_bar(_box_depth - dy_pretension, grow, true, x0, x1);
    } else intersection() {
        for (yf = [[0, false], [_box_depth, true]]) {
            _rail_bar(yf[0], grow, yf[1], x0, x1);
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

// Forward horizontal anti-lift conical studs (+X) engaging sockets in lid end wall
// Centered at incenter of rail profile triangle (equidistant from wall, rail top, and sloped dovetail face)
// Intersected with rail profile bar so interlock pin/socket slides smoothly through rail channel without protruding
module rail_end_interlocks(grow = 0) {
    if (rail_end_interlock_enable) {
        a = (lid_rail_style == "half") ? (lid_rail_width + lid_rail_flare) : (lid_rail_width / 2 + lid_rail_flare);
        b = lid_rail_height;
        c = sqrt(a * a + b * b);
        r_in = (a + b - c) / 2;
        u_c = (lid_rail_style == "half") ? (_wall_side - r_in) : (_wall_side / 2);
        v_c = (lid_rail_style == "half") ? (b - r_in) : (b / 2);
        
        rb = min(rail_end_interlock_diameter / 2, max(r_in, lid_rail_height * 0.42)) + grow;
        rt = max(0.15, (rb - grow) * 0.25 + grow);
        L  = rail_end_interlock_length;
        zc = _seam_z + v_c;
        for (edge = [0, 1]) {
            yc = (edge == 0) ? u_c : (_box_depth - u_c);
            intersection() {
                translate([_rail_x_limit - 0.02, yc, zc]) {
                    _conical_interlock_pin(L + 0.05, rb, rt);
                }
                _rail_bar(edge == 0 ? 0 : _box_depth, grow, edge == 1, _rail_x_limit - 0.1, _rail_x_limit + L + 0.2);
            }
        }
    }
}

module _shore_profile_2d() {
    t = _wall_side;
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
        translate([0, 0, _seam_z - 1]) linear_extrude(_shore_r + rail_shore_land + 2) profile_outer_2d();
    }
}


// ============================================================
//  SECTION 9: STACKING INTERFACE
// ============================================================

module _lip_recess_gen(cols, rows) {
    c = stacking_lip_clearance;
    n = max(1, stacking_lip_lead_steps);
    s = stacking_lip_height / n;
    for (i = [0 : n - 1]) {
        k  = 1 - i / n;
        to = _lip_lead_out * k;
        ti = _lip_lead_in * k;
        translate([0, 0, i * s - (i == 0 ? 0.02 : 0)])
            linear_extrude(s + 0.01 + (i == 0 ? 0.02 : 0))
                profile_lip_gen(cols, rows, _lip_inset - c - to, stacking_lip_width + 2 * c + to + ti);
    }
}

module stacking_recess_bottom() {
    _lip_recess_gen(_use_cols, _use_rows);
    if (container_ideal_fill_enable && (_use_cols != _below_cols || _use_rows != _below_rows)) {
        for (dx = _stack_x_offsets, dy = _stack_y_offsets) {
            translate([dx, dy, 0])
                _lip_recess_gen(_below_cols, _below_rows);
        }
    }
}

module stacking_recess_top() {
    translate([0, 0, _box_total_height]) mirror([0, 0, 1]) _lip_recess_gen(_use_cols, _use_rows);
}

module _lip_ring_gen(cols, rows) {
    h  = stacking_lip_height;
    c  = stacking_lip_clearance;
    tg = stacking_lip_glue_clearance;
    linear_extrude(h) profile_lip_gen(cols, rows, _lip_inset - c + tg, stacking_lip_width + 2 * (c - tg));
    translate([0, 0, h]) linear_extrude(h) profile_lip_gen(cols, rows, _lip_inset, stacking_lip_width);
}

module stacking_lip_insert() {
    h = stacking_lip_height;
    if (stacking_lip_side == "top") translate([0, 0, _box_total_height - h]) _lip_ring_gen(_use_cols, _use_rows);
    else translate([0, 0, h]) mirror([0, 0, 1]) _lip_ring_gen(_use_cols, _use_rows);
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
    label_auto_fit ? max(2.8, base_sz * scale_fit) : base_sz;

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
    lt = _label_t(face);
    is_inset = _tb_is_inset(face);
    has_backing = (face == "lid_top") ? text_backing_lid : text_backing_box;
    // When backing is on surface (not inset) and proud preview, stand lettering 0.01 above plaque (0.02 above substrate)
    e_extra = (!is_inset && has_backing && proud) ? 0.02 : (proud ? 0.01 : 0);
    hz = lt + e_extra;
    _face_xform(face) translate([0, 0, -lt]) linear_extrude(hz) _label_stack(lines, eff_sz, label_show_count ? label_count_scale : 1);
}

module side_labels(proud = true) {
    label_solid(_cart_label_lines(), "box_front", proud);
    label_solid(_cart_label_lines(), "box_back", proud);
}

module lid_label(proud = true) { label_solid(_cart_label_lines(), "lid_top", proud); }

// Automatic text bounding dimensions for neat plaque backing
function _text_stack_dims(lines, sz, last_scale = 1) =
    let(n = len(lines),
        ss = [for (i = [0 : n - 1]) sz * ((i == n - 1 && n > 1) ? last_scale : 1)],
        line_ws = [for (i = [0 : n - 1]) len(str(lines[i])) * ss[i] * 0.68],
        tot_w = max(line_ws),
        tot_h = _sum([for (s = ss) s * 1.4]))
    [tot_w, tot_h];

// Neat rounded rectangle text backing plaque scaling with text stack
module _text_backing_2d(lines, sz) {
    dims = _text_stack_dims(lines, sz, label_show_count ? label_count_scale : 1);
    bw = (dims[0] * text_backing_width_scale) + 2 * text_backing_margin_x;
    bh = dims[1] + 2 * text_backing_margin;
    cr = min(2.0, min(bw, bh) / 4);
    if (cr > 0.1) {
        offset(r = cr) square([max(0.1, bw - 2 * cr), max(0.1, bh - 2 * cr)], center = true);
    } else {
        square([bw, bh], center = true);
    }
}

module text_backing_pocket(face) {
    lines = _cart_label_lines();
    sz = _auto_label_size(lines, _face_size(face), face);
    t = _tb_t(face);
    inset = _tb_inset(face);
    is_inset = _tb_is_inset(face);
    if (t > 0.1) _face_xform(face) {
        if (is_inset) {
            translate([0, 0, -(inset + t)]) linear_extrude(t) _text_backing_2d(lines, sz);
        } else {
            // Cut through exterior surface to express backing on surface
            translate([0, 0, -t]) linear_extrude(t + 0.02) _text_backing_2d(lines, sz);
        }
    }
}

module box_backing_pockets() { if (text_backing_box) { text_backing_pocket("box_front"); text_backing_pocket("box_back"); } }
module lid_backing_pockets() { if (text_backing_lid) text_backing_pocket("lid_top"); }

module text_backing_solid(face, proud = false) {
    lines = _cart_label_lines();
    sz = _auto_label_size(lines, _face_size(face), face);
    t = _tb_t(face);
    inset = _tb_inset(face);
    is_inset = _tb_is_inset(face);
    e = (!is_inset && proud) ? 0.01 : 0;
    if (t > 0.1) render(convexity = 4) _face_xform(face) difference() {
        translate([0, 0, -(inset + t)]) linear_extrude(t + e) _text_backing_2d(lines, sz);
        if (text_backing_punch) translate([0, 0, -(inset + t) - 0.01]) linear_extrude(inset + t + e + 0.02) _label_stack(lines, sz, label_show_count ? label_count_scale : 1);
    }
}

module box_backings(proud = false) { if (text_backing_box) { text_backing_solid("box_front", proud); text_backing_solid("box_back", proud); } }
module lid_backings(proud = false) { if (text_backing_lid) text_backing_solid("lid_top", proud); }

// Built-in Digital Front Vector Logo
module digital_front_logo_2d(sz = 30) {
    r = sz / 2;
    polys = [
        [[0.6441, 0.3033], [0.7243, 0.2982], [0.7794, 0.2531], [0.7995, 0.203], [0.7895, 0.1429], [0.7694, 0.1078], [0.7293, 0.0727], [0.6892, 0.0576], [0.609, 0.0526], [0.4887, -0.0677], [-0.183, -0.2331], [-0.3283, -0.3784], [-0.3383, -0.4085], [-0.3083, -0.4386], [-0.3083, -0.4536], [-0.5338, -0.5238], [-0.5388, -0.5038], [-0.4987, -0.3584], [-0.4837, -0.2732], [-0.4336, -0.3183], [-0.4185, -0.3233], [-0.2431, -0.1378], [0.4336, 0.0276], [0.5539, 0.1479], [0.5539, 0.213], [0.5689, 0.2481], [0.604, 0.2832], [0.6391, 0.2982]],
        [[0.3985, 0.5539], [0.4737, 0.5489], [0.4937, 0.5388], [0.5338, 0.4987], [0.5489, 0.4586], [0.5489, 0.4286], [0.5338, 0.3784], [0.4887, 0.3283], [0.4687, 0.3183], [0.4336, 0.3083], [0.3634, 0.3083], [0.2381, 0.183], [0.1178, 0.1479], [-0.4336, 0.0175], [-0.4586, 0.0025], [-0.589, -0.1328], [-0.594, -0.1579], [-0.5589, -0.193], [-0.5689, -0.208], [-0.7945, -0.2732], [-0.7343, -0.0326], [-0.6742, -0.0727], [-0.5288, 0.0827], [-0.4887, 0.1128], [0.183, 0.2782], [0.3033, 0.3985], [0.3033, 0.4637], [0.3183, 0.4987], [0.3534, 0.5338], [0.3935, 0.5489]],
        [[0.0326, -0.3835], [0.0827, -0.3885], [0.1028, -0.4085], [0.1028, -0.4486], [0.0927, -0.4687], [-0.0727, -0.6391], [-0.0777, -0.6642], [-0.0426, -0.7043], [-0.0727, -0.7243], [-0.2632, -0.7794], [-0.2732, -0.7794], [-0.2682, -0.7293], [-0.218, -0.5388], [-0.208, -0.5388], [-0.1629, -0.5789], [0.0075, -0.3985], [0.0276, -0.3885]],
        [[0.1579, 0.8195], [0.213, 0.8095], [0.2682, 0.7644], [0.2832, 0.7343], [0.2832, 0.6742], [0.2632, 0.6291], [0.2231, 0.589], [0.203, 0.5789], [0.1679, 0.5689], [0.1078, 0.5689], [-0.0326, 0.4286], [-0.0827, 0.4236], [-0.1028, 0.4386], [-0.1128, 0.4586], [-0.1028, 0.5088], [0.0426, 0.6541], [0.0426, 0.7293], [0.0677, 0.7744], [0.1178, 0.8095], [0.1529, 0.8145]]
    ];
    vias = [[0.1647, 0.6903], [0.4289, 0.4285], [0.679, 0.1781]];
    scale([r, r]) {
        difference() {
            circle(r = 1.0, $fn = 64);
            circle(r = 0.885, $fn = 64);
        }
        difference() {
            union() {
                for (p = polys) polygon(p);
            }
            for (v = vias) translate(v) circle(r = 0.045, $fn = 20);
        }
    }
}

module _watermark_art_2d() {
    mirror([1, 0, 0]) {
        if (watermark_art == "logo")
            translate([0, (_wm_art_h - _wm_gfx_h) / 2]) digital_front_logo_2d(_wm_gfx_h);
        translate([0, -(_wm_art_h - watermark_text_size) / 2])
            text(watermark_text, size = watermark_text_size, font = label_font, halign = "center", valign = "center");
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

module box_body(cut_backing = undef) {
    do_cut = is_undef(cut_backing) ? text_backing_box : cut_backing;
    union() {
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
                rear_interlocks(0);
            }
            pocket_array();
            side_labels(true);
            watermark_solid(true);
            stacking_recess_bottom();
            base_closure_chamfer();
            if (do_cut) box_backing_pockets();
            locking_latch_recess(0);
        }
        // Top-of-wall closure detents added after subtractions so chamfer cannot clip them
        if (closure_detent_enable) closure_detents(0);
    }
}

module lid_body(cut_backing = undef) {
    do_cut = is_undef(cut_backing) ? text_backing_lid : cut_backing;
    difference() {
        intersection() { box_shell_monolithic(); split_lid_keep(); }
        lid_rails(lid_rail_clearance, true);
        lid_detents(lid_detent_clearance);
        rail_end_interlocks(rail_end_interlock_clearance);
        rear_interlocks(rear_interlock_clearance);
        lid_label(true);
        stacking_recess_top();
        closure_detents(closure_detent_clearance);
        lid_closure_chamfer();
        if (do_cut) lid_backing_pockets();
        locking_latch_track(0);
        // Debossed hexagonal grip pattern on lid outer sidewalls
        if (grip_pattern_enable) {
            gx_min = _seam_x + box_lid_clearance + 3.0;
            gx = locking_latch_enable ? max(gx_min, _latch_footprint_max + 3.0) : gx_min;
            gw = max(0, (_box_width - 3.0) - gx);
            gh = max(0, (_ceiling_z - 0.8) - (_seam_z + box_lid_clearance + 1.2));
            gz = _seam_z + box_lid_clearance + 1.2;
            if (gw >= 4.0 && gh >= 3.0) {
                // Side 0 (Y=0 face)
                translate([gx, -0.01, gz]) rotate([90, 0, 0]) mirror([0, 0, 1])
                    hex_grip_panel(gw, gh);
                // Side 1 (Y=_box_depth face)
                translate([gx, _box_depth + 0.01, gz]) rotate([90, 0, 0])
                    hex_grip_panel(gw, gh);
            }
        }
    }
}

module lid_without_latches() {
    lid_body(false);
}

module lid_with_latches() {
    lid_body(false);
    if (locking_latch_enable) {
        locking_latch("pip");
    }
}

module lid() {
    if (locking_latch_enable && render_part != "assembly_preview") {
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

// Box plate targets
module plate_box_with_backing() {
    assert(text_backing_box, "Render dispatch error: 'box_with_backing' requires text_backing_box to be Enabled. Enable text_backing_box in parameters or select 'box_no_backing'.");
    box_body(true);
}
module plate_box_no_backing() {
    if (text_backing_box) echo("Notice: box_no_backing selected while text_backing_box is enabled. Cavity is omitted.");
    box_body(false);
}
module plate_box() {
    if (text_backing_box) plate_box_with_backing();
    else plate_box_no_backing();
}
module plate_box_backed() { plate_box_with_backing(); }

// Lid plate targets
module plate_lid_with_backing() {
    assert(text_backing_lid, "Render dispatch error: 'lid_with_backing' requires text_backing_lid to be Enabled. Enable text_backing_lid in parameters or select 'lid_no_backing'.");
    _lid_plate_xform() lid_body(true);
}
module plate_lid_no_backing() {
    if (text_backing_lid) echo("Notice: lid_no_backing selected while text_backing_lid is enabled. Cavity is omitted.");
    _lid_plate_xform() lid_body(false);
}
module plate_lid_pip() {
    assert(locking_latch_enable, "Render dispatch error: 'lid_pip' requires locking_latch_enable to be Enabled. To export a latchless lid, select 'lid_no_backing' or 'lid_without_latches'.");
    _lid_plate_xform() {
        lid_body(false);
        locking_latch("pip");
    }
}
module plate_lid() { _lid_plate_xform() lid(); }
// Latch plate targets
module plate_latches_only() {
    assert(locking_latch_enable, "Render dispatch error: 'latches_only' / 'latches_plated' requires locking_latch_enable to be Enabled. Enable locking_latch_enable in parameters.");
    plate_latches_flat();
}
module plate_latches_in_lid_position() {
    assert(locking_latch_enable, "Render dispatch error: 'latches_in_lid_position' requires locking_latch_enable to be Enabled. Enable locking_latch_enable in parameters.");
    _lid_plate_xform() locking_latch("pip");
}

module plate_lip() {
    h = stacking_lip_height;
    if (stacking_lip_side == "top") translate([0, 0, -(_box_total_height - h)]) stacking_lip_insert();
    else translate([0, _box_depth, h]) rotate([180, 0, 0]) stacking_lip_insert();
}

module plate_box_labels() { box_labels(); }
module plate_lid_labels() { _lid_plate_xform() lid_labels(); }
module plate_box_backing() {
    assert(text_backing_box, "Render dispatch error: 'box_backing' plaque requires text_backing_box to be Enabled. Enable text_backing_box in parameters.");
    box_backings();
}
module plate_lid_backing() {
    assert(text_backing_lid, "Render dispatch error: 'lid_backing' plaque requires text_backing_lid to be Enabled. Enable text_backing_lid in parameters.");
    _lid_plate_xform() lid_backings();
}

// Legacy combined plates (deprecated in favor of individual slicer arrangement)
module plate_main() { box_body(); _pl_lid() lid(); }
module plate_main_labels() { box_labels(); _pl_lid() lid_labels(); }
module plate_main_backing() {
    assert(text_backing_lid || text_backing_box, "Render dispatch error: 'plated_main_backing' requires at least text_backing_lid or text_backing_box to be Enabled.");
    box_backings(); _pl_lid() lid_backings();
}
module plate_all() { plate_main(); _pl_lip() plate_lip(); }
module plate_all_labels() { plate_main_labels(); }

function _top_fits_for_orient(idx, max_count = 2) =
    let(filtered = [for (f = _fit_ranked) if (f[10] == idx) f])
    [for (i = [0 : min(max_count - 1, len(filtered) - 1)]) filtered[i]];

function _tier_run_end(k, target, max_k) =
    (k + 1 >= max_k) ? k :
    let(next_rc = _ideal_tier_rc(k + 1))
    (next_rc[0] == target[0] && next_rc[1] == target[1])
    ? _tier_run_end(k + 1, target, max_k)
    : k;

function _tier_summary_runs(k = 0, max_k = _ctr_levels) =
    (k >= max_k) ? "" :
    let(
        rc = _ideal_tier_rc(k),
        end_k = _tier_run_end(k, rc, max_k),
        part = (k == end_k)
            ? str("T", k, ":", rc[0], "x", rc[1])
            : str("T", k, "..", end_k, ":", rc[0], "x", rc[1]),
        rest = _tier_summary_runs(end_k + 1, max_k)
    )
    (rest == "") ? part : str(part, " ", rest);

module _render_text_block(lines, line_height = 8.5, font_size = 5.5, fn_val = 5) {
    n = len(lines);
    color("Black")
        for (i = [0 : n - 1])
            translate([0, -(i * line_height), 0])
                linear_extrude(height = 0.4, convexity = 1)
                    text(lines[i], size = font_size, font = "Liberation Sans:style=Bold", halign = "center", valign = "center", $fn = fn_val);
}

module preview_unready_text() {
    lines = [
        "AMMO BOX GENERATOR (Thingiverse Customizer)",
        "Please read instructions for how to use this customizer.",
        "",
        "STATUS / REQUIRED INPUTS:",
        (!_has_cart ? "--> Please select a Cartridge from the menu <--" : str("Cartridge: ", _clean_cart_name, " [OK]")),
        (!_has_rows ? "--> Please select Number of Rows (> 0) <--" : str("Rows: ", box_rows, " [OK]")),
        (!_has_cols ? "--> Please select Number of Columns (> 0) <--" : str("Columns: ", box_columns, " [OK]")),
        "",
        "Set Cartridge, Rows, and Columns in the right panel to begin!"
    ];
    rotate([62, 0, 45])
        _render_text_block(lines, line_height = 10.5, font_size = 7.0, fn_val = 5);
}

module _label_stack_preview(lines, sz, last_scale = 1, fn_val = 5) {
    n   = len(lines);
    ss  = [for (i = [0 : n - 1]) sz * ((i == n - 1 && n > 1) ? last_scale : 1)];
    hs  = [for (s = ss) s * 1.4];
    tot = _sum(hs);
    for (i = [0 : n - 1]) translate([0, tot / 2 - _sum(hs, 0, i) - hs[i] / 2])
        text(lines[i], size = ss[i], font = label_font, halign = "center", valign = "center", $fn = fn_val);
}

module preview_assembly_low_poly() {
    lines   = _cart_label_lines();
    lid_sz  = _auto_label_size(lines, label_size_lid, "lid_top");
    side_sz = _auto_label_size(lines, label_size_side, "box_front");

    // 1. Box Body Mockup (Hexagonal prism hull)
    color("SaddleBrown", 0.85) {
        hull() {
            translate([_halo_x, _halo_y, 0]) cylinder(r = _halo_x, h = _seam_z, $fn = 6);
            translate([_box_width - _halo_x, _halo_y, 0]) cylinder(r = _halo_x, h = _seam_z, $fn = 6);
            translate([_halo_x + _row_stagger_x, _box_depth - _halo_y, 0]) cylinder(r = _halo_x, h = _seam_z, $fn = 6);
            translate([_box_width - _halo_x + _row_stagger_x, _box_depth - _halo_y, 0]) cylinder(r = _halo_x, h = _seam_z, $fn = 6);
        }
    }

    // 1a. Box Front Face Text & Backing Mockup
    if (text_backing_box) {
        color("Ivory") {
            translate([_box_width / 2, -0.05, _seam_z / 2])
                rotate([90, 0, 0])
                    linear_extrude(height = 0.25, convexity = 1)
                        _text_backing_2d(lines, side_sz);
        }
        color("Black") {
            translate([_box_width / 2, -0.32, _seam_z / 2])
                rotate([90, 0, 0])
                    linear_extrude(height = 0.35, convexity = 1)
                        _label_stack_preview(lines, side_sz, label_show_count ? label_count_scale : 1, 5);
        }
    } else {
        color("White") {
            translate([_box_width / 2, -0.05, _seam_z / 2])
                rotate([90, 0, 0])
                    linear_extrude(height = 0.35, convexity = 1)
                        _label_stack_preview(lines, side_sz, label_show_count ? label_count_scale : 1, 5);
        }
    }

    // 2. Sample Cartridge Mockups
    n_r = min(3, _use_rows);
    n_c = min(3, _use_cols);
    color("Gold", 0.9) {
        for (r = [0 : n_r - 1], c = [0 : n_c - 1]) {
            translate([pocket_x(c, r), pocket_y(r), _seam_z])
                cylinder(r = _hole_r, h = _cart_col * percent_cartridge_exposed / 100, $fn = 6);
        }
    }

    // 3. Exploded / Slid Open Lid Mockup
    translate([_lid_travel, 0, _seam_z + 8]) {
        color("Peru", 0.75) {
            hull() {
                translate([_halo_x, _halo_y, 0]) cylinder(r = _halo_x, h = _lid_wall_height + lid_panel_thickness, $fn = 6);
                translate([_box_width - _halo_x, _halo_y, 0]) cylinder(r = _halo_x, h = _lid_wall_height + lid_panel_thickness, $fn = 6);
                translate([_halo_x + _row_stagger_x, _box_depth - _halo_y, 0]) cylinder(r = _halo_x, h = _lid_wall_height + lid_panel_thickness, $fn = 6);
                translate([_box_width - _halo_x + _row_stagger_x, _box_depth - _halo_y, 0]) cylinder(r = _halo_x, h = _lid_wall_height + lid_panel_thickness, $fn = 6);
            }
        }

        // 3a. Lid Top Face Text and Backing Mockup
        lid_top_z = _lid_wall_height + lid_panel_thickness;
        if (text_backing_lid) {
            color("Ivory") {
                translate([_box_width / 2, _box_depth / 2, lid_top_z + 0.05])
                    rotate([0, 0, label_rotation_lid])
                        linear_extrude(height = 0.25, convexity = 1)
                            _text_backing_2d(lines, lid_sz);
            }
            color("Black") {
                translate([_box_width / 2, _box_depth / 2, lid_top_z + 0.32])
                    rotate([0, 0, label_rotation_lid])
                        linear_extrude(height = 0.35, convexity = 1)
                            _label_stack_preview(lines, lid_sz, label_show_count ? label_count_scale : 1, 5);
            }
        } else {
            color("White") {
                translate([_box_width / 2, _box_depth / 2, lid_top_z + 0.05])
                    rotate([0, 0, label_rotation_lid])
                        linear_extrude(height = 0.35, convexity = 1)
                            _label_stack_preview(lines, lid_sz, label_show_count ? label_count_scale : 1, 5);
            }
        }

        if (locking_latch_enable) {
            color("DarkOrange") {
                translate([_latch_x, -locking_latch_thickness * 0.8, 2])
                    cube([locking_latch_width, locking_latch_thickness, locking_latch_travel + 4]);
                translate([_latch_x, _box_depth - locking_latch_thickness * 0.2, 2])
                    cube([locking_latch_width, locking_latch_thickness, locking_latch_travel + 4]);
            }
        }
    }
}

module preview_ready_text() {
    _is_ideal = container_ideal_fill_enable && container_orientation == 0 && can_is_trapezoidal(_ctr_can);
    _can_is_trap = _has_can && can_is_trapezoidal(_ctr_can) && container_orientation == 0;

    dim_str = _is_ideal
        ? str(_use_rows * _use_cols, " RDS (Tier ", _tier_sel, ": ", _use_rows, "rx", _use_cols, "c ", packing_pattern, ")  ", round(_box_width), "x", round(_box_depth), "x", round(_box_total_height), "mm")
        : str(box_rows * box_columns, " RDS (", box_rows, "rx", box_columns, "c ", packing_pattern, ")  ", round(_box_width), "x", round(_box_depth), "x", round(_box_total_height), "mm");

    feat_str = str("Latches: ", locking_latch_enable ? "ON" : "OFF", " | Backing: Box=", text_backing_box ? "ON" : "OFF", " Lid=", text_backing_lid ? "ON" : "OFF", _can_is_trap ? str(" | Ideal: ", container_ideal_fill_enable ? str("ON(T", _tier_sel, ")") : "OFF") : "");

    can_lines = !_has_can ? [
        "Select Ammo Can to Enable Packing Leaderboard"
    ] : let(
        u_fits = _top_fits_for_orient(0, 2),
        s_fits = _top_fits_for_orient(1, 2),
        e_fits = _top_fits_for_orient(2, 2),

        u1 = (len(u_fits) > 0) ? str(u_fits[0][0], "rds (", u_fits[0][2], "rx", u_fits[0][3], "c, ", u_fits[0][5], "x", u_fits[0][4], "x", u_fits[0][6], ")") : "None",
        u2 = (len(u_fits) > 1) ? str(u_fits[1][0], "rds (", u_fits[1][2], "rx", u_fits[1][3], "c, ", u_fits[1][5], "x", u_fits[1][4], "x", u_fits[1][6], ")") : "",
        u_line = (u2 != "") ? str("Upright: ", u1, " | ", u2) : str("Upright: ", u1),

        s1 = (len(s_fits) > 0) ? str(s_fits[0][0], "rds (", s_fits[0][2], "rx", s_fits[0][3], "c, ", s_fits[0][5], "x", s_fits[0][4], "x", s_fits[0][6], ")") : "None",
        s2 = (len(s_fits) > 1) ? str(s_fits[1][0], "rds (", s_fits[1][2], "rx", s_fits[1][3], "c, ", s_fits[1][5], "x", s_fits[1][4], "x", s_fits[1][6], ")") : "",
        s_line = (s2 != "") ? str("Side: ", s1, " | ", s2) : str("Side: ", s1),

        e1 = (len(e_fits) > 0) ? str(e_fits[0][0], "rds (", e_fits[0][2], "rx", e_fits[0][3], "c, ", e_fits[0][5], "x", e_fits[0][4], "x", e_fits[0][6], ")") : "None",
        e2 = (len(e_fits) > 1) ? str(e_fits[1][0], "rds (", e_fits[1][2], "rx", e_fits[1][3], "c, ", e_fits[1][5], "x", e_fits[1][4], "x", e_fits[1][6], ")") : "",
        e_line = (e2 != "") ? str("End: ", e1, " | ", e2) : str("End: ", e1),

        eff_name = (_eff_orient == 0) ? "Upright" : ((_eff_orient == 1) ? "Side" : "End"),
        best_fit = str("Fit: ", _pk_boxes, "bxs, ", _pk_rounds, "rds (", eff_name, " ", _eff_ny, "x", _eff_nx, "x", _eff_lvls, ") | Des:", (_des_winner == "none") ? "None" : (_des_winner == "top" ? "Top" : "Side"), " | Tray:", _tray_compatible ? "OK" : "No"),

        ideal_gain_str = (_pk_ideal_gain >= 0) ? str("+", _pk_ideal_gain) : str(_pk_ideal_gain),
        ideal_line = !_can_is_trap ? "" : (
            container_ideal_fill_enable
            ? str("Ideal Fill (Tier ", _tier_sel, "): ", _pk_ideal_total_rds, "rds (", ideal_gain_str, "rds) | ", _tier_summary_runs())
            : "Ideal Fill: OFF (trapezoidal can; enable in params to tier)"
        )
    ) concat(
        [
            str("CAN: ", _clean_can_name),
            u_line,
            s_line,
            e_line,
            best_fit
        ],
        (ideal_line != "") ? [ideal_line] : []
    );

    footer_lines = [
        "MOCKUP ONLY - Select export part and generate"
    ];

    all_lines = concat([dim_str, feat_str], can_lines, footer_lines);

    _render_text_block(all_lines, line_height = 9.8, font_size = 6.8, fn_val = 5);
}

module assembly_preview() {
    if (!_ready) {
        preview_unready_text();
    } else {
        preview_assembly_low_poly();
        translate([_box_width * 1.2, -70, 0])
            rotate([62, 0, 40])
                preview_ready_text();
    }
}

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
//function _lc_slot_d(r) = min(lapping_slot_depth, max(0.4, r - _lc_hex_cr - 0.3));
function _lc_slot_d(r) = lapping_slot_depth;

module _lc_kerf(z0, z1, r, angles) {
    d = _lc_slot_d(r);
    for (a = angles) rotate([0, 0, a])
        translate([r - d, -lapping_slot_width / 2, z0])
            cube([d + 1, lapping_slot_width, z1 - z0]);
}

module lapping_cartridge() {
    _warn(_lc_eff_hex_depth <= _case_len - 4, str("hex_socket_depth (", _lc_eff_hex_depth, ") leaves under 4 mm of solid ahead of the socket in a ", _case_len, " mm case."));
    _warn(_lc_body_r - _lc_hex_cr >= 0.6, "Small caliber cartridge leaves thin wall between hex socket and outer radius -- consider hand sanding or smaller shank.");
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
//  SECTION 13.1: DESICCANT CANISTER & FUNNEL
// ============================================================

function _sort3(v) =
    let(a = v[0], b = v[1], c = v[2],
        s0 = min(a, min(b, c)),
        s2 = max(a, max(b, c)),
        s1 = a + b + c - s0 - s2)
    [s0, s1, s2];

module dessicant_canister_body(dims = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        s = _sort3(raw_d);
        s0 = max(10.0, s[0]);
        s1 = max(20.0, s[1]);
        s2 = max(25.0, s[2]);
        w = dessicant_wall_thickness;
        t_lid = 2.4;
        d_g = 1.2;
        t_stop = 2.0;
        t_floor = 1.6;
        w_ledge = 1.2;
        r_c = min(2.5, min(s0, s1) / 6);
        
        // Usable vent area dimensions
        vent_h = max(4.0, s2 - t_lid - t_floor - 6.0);
        vent_y = max(6.0, s1 - 2 * w - 6.0);
        vent_x = max(6.0, s0 - 2 * w - 6.0);
        
        difference() {
            // Outer solid canister block with rounded vertical corners
            hull() {
                translate([r_c, r_c, 0]) cylinder(r = r_c, h = s2, $fn = 20);
                translate([s0 - r_c, r_c, 0]) cylinder(r = r_c, h = s2, $fn = 20);
                translate([s0 - r_c, s1 - r_c, 0]) cylinder(r = r_c, h = s2, $fn = 20);
                translate([r_c, s1 - r_c, 0]) cylinder(r = r_c, h = s2, $fn = 20);
            }
            
            // Inner cavity with supporting ledges at top (lid cannot drop into cavity)
            translate([w + w_ledge, w, t_floor])
                cube([s0 - 2 * (w + w_ledge), s1 - 2 * w, s2 - t_lid - t_floor + 0.01]);
                
            // Cavity floor recess
            translate([w, w, t_floor])
                cube([s0 - 2 * w, s1 - 2 * w, max(1.0, s2 - t_lid - t_floor - 2.0)]);
                
            // Top female dovetail track along Y:
            // Opens at Y = -1.0, stops at Y = s1 - t_stop
            // Starts at Z = s2 - t_lid and cuts all the way through top surface Z = s2 + 1.0
            translate([0, s1 - t_stop, s2 - t_lid])
                rotate([90, 0, 0])
                    linear_extrude(s1 - t_stop + 1.0)
                        polygon([
                            [w - 0.01, -0.01],
                            [s0 - w + 0.01, -0.01],
                            [s0 - (w + d_g), t_lid + 1.0],
                            [w + d_g, t_lid + 1.0]
                        ]);
            
            // Retention detent dimples in female track sidewalls near closed position
            translate([w + 0.1, s1 - t_stop - 3.5, s2 - t_lid / 2])
                sphere(r = 0.6, $fn = 12);
            translate([s0 - w - 0.1, s1 - t_stop - 3.5, s2 - t_lid / 2])
                sphere(r = 0.6, $fn = 12);
                
            // Honeycomb ventilation on left wall (-X) and right wall (+X)
            if (vent_h >= 6.0 && vent_y >= 6.0) {
                translate([-0.1 + w + 0.2, (s1 - vent_y) / 2, t_floor + 3.0])
                    rotate([0, -90, 0])
                        honeycomb_pattern(width = vent_h, depth = vent_y, height = w + 0.2, edge_length = 1.1, wall_thickness = 0.8);
                        
                translate([s0 - w - 0.1 + w + 0.2, (s1 - vent_y) / 2, t_floor + 3.0])
                    rotate([0, -90, 0])
                        honeycomb_pattern(width = vent_h, depth = vent_y, height = w + 0.2, edge_length = 1.1, wall_thickness = 0.8);
            }
            
            // Honeycomb ventilation on front wall (-Y) and back wall (+Y)
            if (vent_h >= 6.0 && vent_x >= 6.0) {
                translate([(s0 - vent_x) / 2, w + 0.1, t_floor + 3.0])
                    rotate([90, 0, 0])
                        honeycomb_pattern(width = vent_x, depth = vent_h, height = w + 0.2, edge_length = 1.1, wall_thickness = 0.8);
                        
                translate([(s0 - vent_x) / 2, s1 + 0.1, t_floor + 3.0])
                    rotate([90, 0, 0])
                        honeycomb_pattern(width = vent_x, depth = vent_h, height = w + 0.2, edge_length = 1.1, wall_thickness = 0.8);
            }
            
            // Honeycomb ventilation on floor (-Z)
            if (vent_x >= 6.0 && vent_y >= 6.0) {
                translate([(s0 - vent_x) / 2, (s1 - vent_y) / 2, -0.1])
                    honeycomb_pattern(width = vent_x, depth = vent_y, height = t_floor + 0.2, edge_length = 1.1, wall_thickness = 0.8);
            }
        }
    }
}

module dessicant_lid(dims = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        s = _sort3(raw_d);
        s0 = max(10.0, s[0]);
        s1 = max(20.0, s[1]);
        w = dessicant_wall_thickness;
        t_lid = 2.4;
        d_g = 1.2;
        t_stop = 2.0;
        c = dessicant_lid_clearance;
        
        len_lid = s1 - t_stop - c;
        w_bot = s0 - 2 * w - 2 * c;
        w_top = s0 - 2 * (w + d_g) - 2 * c;
        h_lid = t_lid - c;
        
        difference() {
            // Dovetail sliding plate prism with positive Z in [0, h_lid]
            translate([s0 / 2, len_lid, 0])
                rotate([90, 0, 0])
                    linear_extrude(len_lid)
                        polygon([
                            [-w_bot / 2, 0],
                            [ w_bot / 2, 0],
                            [ w_top / 2, h_lid],
                            [-w_top / 2, h_lid]
                        ]);
            
            // Recessed sawtooth thumb grip depression
            grip_w = max(6.0, w_top - 6.0);
            grip_l = min(14.0, max(6.0, len_lid - 10.0));
            grip_d = 0.8;
            if (grip_l >= 6.0 && grip_w >= 4.0) {
                translate([s0 / 2 - grip_w / 2, 4.0, h_lid - grip_d]) {
                    cube([grip_w, grip_l, grip_d + 0.1]);
                }
                n_teeth = 4;
                t_pitch = grip_l / n_teeth;
                for (t = [0 : n_teeth - 1]) {
                    ty = 4.0 + t * t_pitch;
                    // Sawtooth ramp: vertical face at -Y, ramp up towards +Y
                    translate([s0 / 2 - grip_w / 2, ty, h_lid - grip_d - 0.01]) {
                        linear_extrude(grip_d) {
                            polygon([[0, 0], [grip_w, 0], [grip_w, t_pitch * 0.75], [0, t_pitch * 0.75]]);
                        }
                    }
                }
            }
        }
        
        // Retention detent bumps on lid edges to lock into canister tracks (at Z = h_lid / 2)
        translate([s0 / 2 - w_bot / 2 + 0.2, len_lid - 3.5, h_lid / 2])
            sphere(r = 0.55, $fn = 12);
        translate([s0 / 2 + w_bot / 2 - 0.2, len_lid - 3.5, h_lid / 2])
            sphere(r = 0.55, $fn = 12);
    }
}

module dessicant_canister_assembled(dims = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        s = _sort3(raw_d);
        s2 = max(25.0, s[2]);
        t_lid = 2.4;
        dessicant_canister_body(raw_d);
        translate([0, 0, s2 - t_lid])
            dessicant_lid(raw_d);
    }
}

module _place_desiccant_canister(cand, dims = undef) {
    raw_d = is_undef(dims) ? _des_dims : dims;
    s = _sort3(raw_d);
    s0 = max(10.0, s[0]);
    s1 = max(20.0, s[1]);
    s2 = max(25.0, s[2]);

    if (cand == "top") {
        // Lay flat: Z is thickness s0 in [0, s0], X is length s2 in [0, s2], Y is width s1 in [0, s1]
        if (raw_d[0] < raw_d[1]) {
            translate([s1, 0, s0]) rotate([0, 90, 90])
                dessicant_canister_assembled(raw_d);
        } else {
            translate([0, 0, s0]) rotate([0, 90, 0])
                dessicant_canister_assembled(raw_d);
        }
    } else if (cand == "side_y") {
        // Stand upright along side wall: Y is thickness s0 in [0, s0], X is length s1 in [0, s1], Z is height s2 in [0, s2]
        if (raw_d[0] > raw_d[2]) {
            translate([s2, s0, 0]) rotate([90, 0, -90])
                dessicant_canister_assembled(raw_d);
        } else {
            translate([s1, 0, 0]) rotate([0, 0, 90])
                dessicant_canister_assembled(raw_d);
        }
    } else {
        // Stand upright along end wall (side_x): X is thickness s0 in [0, s0], Y is width s1 in [0, s1], Z is height s2 in [0, s2]
        if (raw_d[1] > raw_d[2]) {
            translate([0, s2, 0]) rotate([90, 0, 0])
                dessicant_canister_assembled(raw_d);
        } else {
            dessicant_canister_assembled(raw_d);
        }
    }
}

module plate_dessicant_holder(dims = undef, count = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        cnt = !is_undef(count) ? count : (_des_has_custom ? 1 : max(1, _des_count));
        s = _sort3(raw_d);
        gap_x = 10.0;
        unit_w = 2 * s[0] + gap_x;
        unit_d = s[1];
        gap_set_x = 12.0;
        gap_set_y = 12.0;
        pitch_x = unit_w + gap_set_x;
        pitch_y = unit_d + gap_set_y;
        
        cols = (cnt <= 1) ? 1 :
               (cnt == 2) ? ((2 * pitch_x <= 260.0) ? 2 : 1) :
               (cnt == 3) ? ((3 * pitch_x <= 260.0) ? 3 : 2) :
               (cnt == 4) ? 2 : ceil(sqrt(cnt));
               
        for (i = [0 : cnt - 1]) {
            col = i % cols;
            row = floor(i / cols);
            translate([col * pitch_x, row * pitch_y, 0]) {
                dessicant_canister_body(s);
                translate([s[0] + gap_x, 0, 0])
                    dessicant_lid(s);
            }
        }
    }
}

module plate_dessicant_bodies(dims = undef, count = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        cnt = !is_undef(count) ? count : (_des_has_custom ? 1 : max(1, _des_count));
        s = _sort3(raw_d);
        gap = 12.0;
        pitch_x = s[0] + gap;
        pitch_y = s[1] + gap;
        cols = (cnt <= 1) ? 1 :
               (cnt == 2) ? ((2 * pitch_x <= 260.0) ? 2 : 1) :
               (cnt == 4) ? 2 : ceil(sqrt(cnt));
        for (i = [0 : cnt - 1]) {
            col = i % cols;
            row = floor(i / cols);
            translate([col * pitch_x, row * pitch_y, 0])
                dessicant_canister_body(s);
        }
    }
}

module plate_dessicant_lids(dims = undef, count = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        cnt = !is_undef(count) ? count : (_des_has_custom ? 1 : max(1, _des_count));
        s = _sort3(raw_d);
        gap = 12.0;
        pitch_x = s[0] + gap;
        pitch_y = s[1] + gap;
        cols = (cnt <= 1) ? 1 :
               (cnt == 2) ? ((2 * pitch_x <= 260.0) ? 2 : 1) :
               (cnt == 4) ? 2 : ceil(sqrt(cnt));
        for (i = [0 : cnt - 1]) {
            col = i % cols;
            row = floor(i / cols);
            translate([col * pitch_x, row * pitch_y, 0])
                dessicant_lid(s);
        }
    }
}

module dessicant_funnel(dims = undef) {
    if (!is_undef(dims) || _des_valid) {
        raw_d = is_undef(dims) ? _des_dims : dims;
        s = _sort3(raw_d);
        s0 = max(10.0, s[0]);
        s1 = max(20.0, s[1]);
        s2 = max(25.0, s[2]);
        w = dessicant_wall_thickness;
        d_g = 1.2;
        t_stop = 2.0;
        c = 0.25;
        wf = 1.2;
        
        open_w = s0 - 2 * (w + d_g);
        open_d = s1 - w - t_stop;
        
        // Mode selection:
        // Thin containers (open_w < 18.0 mm): collar fits OVER the top of the canister
        // with an inner guide lip directing beads past the wall thickness without bottlenecking.
        // Wider containers (open_w >= 18.0 mm): spout inserts directly INTO the slot.
        is_thin = (open_w < 18.0);
        
        cone_h = 32.0;
        rim_h = 5.0;
        
        if (is_thin) {
            collar_h = 7.0;
            lip_h = 1.4;
            
            c_ix = s0 + 2 * c;
            c_iy = s1 + 2 * c;
            c_ox = c_ix + 2 * wf;
            c_oy = c_iy + 2 * wf;
            r_in = min(2.5, min(s0, s1) / 6) + c;
            r_out = r_in + wf;
            
            dia_top = max(55.0, min(95.0, max(c_ox, c_oy) + 12.0));
            y_shift = (w - t_stop) / 2;
            
            lip_ox = max(3.0, open_w - 2 * c);
            lip_oy = max(6.0, open_d - 2 * c);
            lip_ix = max(2.5, open_w - 2 * c - 2 * 0.6);
            lip_iy = max(5.0, open_d - 2 * c - 2 * 0.6);
            
            difference() {
                union() {
                    // Outer collar shroud slipping over canister top
                    hull() {
                        translate([c_ox/2 - r_out, c_oy/2 - r_out, 0]) cylinder(r = r_out, h = collar_h, $fn = 20);
                        translate([-c_ox/2 + r_out, c_oy/2 - r_out, 0]) cylinder(r = r_out, h = collar_h, $fn = 20);
                        translate([-c_ox/2 + r_out, -c_oy/2 + r_out, 0]) cylinder(r = r_out, h = collar_h, $fn = 20);
                        translate([c_ox/2 - r_out, -c_oy/2 + r_out, 0]) cylinder(r = r_out, h = collar_h, $fn = 20);
                    }
                    // Transition cone to circular mouth
                    hull() {
                        translate([-c_ox/2, -c_oy/2, collar_h - 0.1]) cube([c_ox, c_oy, 0.2]);
                        translate([0, 0, collar_h + cone_h]) cylinder(d = dia_top, h = 0.2, $fn = 48);
                    }
                    // Cylindrical top rim
                    translate([0, 0, collar_h + cone_h]) cylinder(d = dia_top, h = rim_h, $fn = 48);
                    
                    // Downward inner guide lip
                    translate([-lip_ox / 2, y_shift - lip_oy / 2, collar_h - lip_h])
                        cube([lip_ox, lip_oy, lip_h + 0.01]);
                }
                
                // Pocket for canister top inside collar
                hull() {
                    translate([c_ix/2 - r_in, c_iy/2 - r_in, -0.1]) cylinder(r = r_in, h = collar_h + 0.1, $fn = 20);
                    translate([-c_ix/2 + r_in, c_iy/2 - r_in, -0.1]) cylinder(r = r_in, h = collar_h + 0.1, $fn = 20);
                    translate([-c_ix/2 + r_in, -c_iy/2 + r_in, -0.1]) cylinder(r = r_in, h = collar_h + 0.1, $fn = 20);
                    translate([c_ix/2 - r_in, -c_iy/2 + r_in, -0.1]) cylinder(r = r_in, h = collar_h + 0.1, $fn = 20);
                }
                
                // Through-bore inside lip
                translate([-lip_ix/2, y_shift - lip_iy/2, collar_h - lip_h - 0.2])
                    cube([lip_ix, lip_iy, lip_h + 0.4]);
                
                // Inner funnel hollow
                hull() {
                    translate([-open_w/2, y_shift - open_d/2, collar_h - 0.01]) cube([open_w, open_d, 0.2]);
                    translate([0, 0, collar_h + cone_h + 0.01]) cylinder(d = dia_top - 2 * wf, h = 0.2, $fn = 48);
                }
                translate([0, 0, collar_h + cone_h]) cylinder(d = dia_top - 2 * wf, h = rim_h + 1.0, $fn = 48);
            }
        } else {
            // Wider containers: spout fits directly INTO the dovetail opening
            spout_h = 8.0;
            spout_ox = open_w - 2 * c;
            spout_oy = open_d - 2 * c;
            spout_ix = spout_ox - 2 * wf;
            spout_iy = spout_oy - 2 * wf;
            
            flange_w = max(spout_ox + 6.0, s0);
            flange_d = spout_oy + 6.0;
            flange_h = 2.0;
            
            dia_top = max(55.0, min(100.0, max(flange_w, flange_d) + 16.0));
            
            difference() {
                union() {
                    translate([-spout_ox / 2, -spout_oy / 2, 0])
                        cube([spout_ox, spout_oy, spout_h]);
                    translate([-flange_w / 2, -flange_d / 2, spout_h - flange_h])
                        cube([flange_w, flange_d, flange_h]);
                    hull() {
                        translate([-flange_w / 2, -flange_d / 2, spout_h - 0.1])
                            cube([flange_w, flange_d, 0.2]);
                        translate([0, 0, spout_h + cone_h])
                            cylinder(d = dia_top, h = 0.2, $fn = 48);
                    }
                    translate([0, 0, spout_h + cone_h])
                        cylinder(d = dia_top, h = rim_h, $fn = 48);
                }
                
                translate([-spout_ix / 2, -spout_iy / 2, -0.5])
                    cube([spout_ix, spout_iy, spout_h + 0.6]);
                    
                hull() {
                    translate([-spout_ix / 2, -spout_iy / 2, spout_h - 0.1])
                        cube([spout_ix, spout_iy, 0.2]);
                    translate([0, 0, spout_h + cone_h])
                        cylinder(d = dia_top - 2 * wf, h = 0.2, $fn = 48);
                }
                
                translate([0, 0, spout_h + cone_h - 0.1])
                    cylinder(d = dia_top - 2 * wf, h = rim_h + 1.0, $fn = 48);
            }
        }
    }
}


// ============================================================
//  SECTION 13.2: LOADING TRAY (UPRIGHT AMMO CANS)
// ============================================================

module _pack_place(x, y, z, rot, d) {
    translate([x + (rot == 0 ? 0 : d), y, z]) rotate([0, 0, rot]) children();
}

module loading_tray_base() {
    if (_tray_valid) {
        t_base = tray_bottom_thickness;
        nx = max(1, _as_built_f0[2]);
        ny = max(1, _as_built_f0[3]);
        rot = _as_built_f0[5];
        bw = _box_width;
        bd = _box_depth;
        nd = _square ? 0 : _nest_depth;
        
        px = (rot == 0) ? bw - nd + container_gap : bd + container_gap;
        py = (rot == 0) ? bd + container_gap : bw - nd + container_gap;
        fx = (rot == 0) ? bw : bd;
        fy = (rot == 0) ? bd : bw;
        
        span_x = fx + (nx - 1) * px;
        span_y = fy + (ny - 1) * py;
        
        n_tabs = (span_y > 110) ? 4 : 3;
        tab_w = min(10.0, max(6.0, span_y / (n_tabs * 2.5)));
        tab_l = tray_handle_thickness + 0.2;
        pitch_y = span_y / (n_tabs + 1);
        
        difference() {
            union() {
                // Flat tray base plate with rounded corners
                hull() {
                    r = 3.0;
                    translate([r, r, 0]) cylinder(r = r, h = t_base, $fn = 16);
                    translate([span_x - r, r, 0]) cylinder(r = r, h = t_base, $fn = 16);
                    translate([span_x - r, span_y - r, 0]) cylinder(r = r, h = t_base, $fn = 16);
                    translate([r, span_y - r, 0]) cylinder(r = r, h = t_base, $fn = 16);
                }
                
                // Multiple smaller mortise tabs extending from -X and +X ends for strength
                for (i = [1 : n_tabs]) {
                    yc = i * pitch_y;
                    translate([-tab_l, yc - tab_w / 2, 0])
                        cube([tab_l + 0.05, tab_w, t_base]);
                    translate([span_x - 0.05, yc - tab_w / 2, 0])
                        cube([tab_l + 0.05, tab_w, t_base]);
                }
                
                // Embossed stacking rings for each ammo box on the tray
                for (i = [0 : nx - 1], j = [0 : ny - 1]) {
                    _pack_place(i * px, j * py, t_base, rot, bd)
                        linear_extrude(stacking_lip_height)
                            profile_lip_gen(_use_cols, _use_rows, _lip_inset, stacking_lip_width);
                }
            }
            
            // Skeletonized weight-relief cutouts inside each box footprint to save material
            for (i = [0 : nx - 1], j = [0 : ny - 1]) {
                _pack_place(i * px, j * py, -0.5, rot, bd) {
                    inset_cut = _lip_inset + stacking_lip_width + 4.0;
                    w_cut = _box_width - 2 * inset_cut;
                    d_cut = _box_depth - 2 * inset_cut;
                    if (w_cut > 14.0 && d_cut > 14.0) {
                        translate([inset_cut, inset_cut, 0])
                            cube([w_cut, d_cut, t_base + 1.0]);
                    }
                }
            }
        }
        
        // Thick diagonal truss supports inside skeletonized base pockets for greater strength
        d_diag = 4.5;
        for (i = [0 : nx - 1], j = [0 : ny - 1]) {
            _pack_place(i * px, j * py, 0, rot, bd) {
                inset_cut = _lip_inset + stacking_lip_width + 4.0;
                w_cut = _box_width - 2 * inset_cut;
                d_cut = _box_depth - 2 * inset_cut;
                if (w_cut > 14.0 && d_cut > 14.0) {
                    translate([inset_cut, inset_cut, 0]) {
                        hull() {
                            translate([2, 2, 0]) cylinder(d = d_diag, h = t_base, $fn = 16);
                            translate([w_cut - 2, d_cut - 2, 0]) cylinder(d = d_diag, h = t_base, $fn = 16);
                        }
                        hull() {
                            translate([2, d_cut - 2, 0]) cylinder(d = d_diag, h = t_base, $fn = 16);
                            translate([w_cut - 2, 2, 0]) cylinder(d = d_diag, h = t_base, $fn = 16);
                        }
                    }
                }
            }
        }
    }
}

module _single_loading_handle() {
    t_h = tray_handle_thickness;
    t_base = tray_bottom_thickness;
    c = 0.2; // slot fit clearance
    
    ny = max(1, _as_built_f0[3]);
    rot = _as_built_f0[5];
    span_y = (rot == 0) ? _box_depth + (ny - 1) * (_box_depth + container_gap) : _box_width + (ny - 1) * (_box_width - _nest_depth + container_gap);
    
    handle_h = min(_d0_base[2] - 5.0, _as_built_f0[4] * _box_total_height + 25.0);
    handle_w = span_y; // Full width handle
    
    n_tabs = (span_y > 110) ? 4 : 3;
    tab_w = min(10.0, max(6.0, span_y / (n_tabs * 2.5)));
    pitch_y = span_y / (n_tabs + 1);
    
    // Bottom perimeter wall below slot: exceptionally thin (1.6mm)
    bot_perim = 1.6;
    
    skel_y0 = bot_perim + t_base + 2 * c + 5.0;
    skel_y1 = handle_h - 32.0;
    skel_h = skel_y1 - skel_y0;
    n_win = (handle_w > 90.0) ? 3 : 2;
    win_w = (handle_w - 16.0 - (n_win - 1) * 4.0) / n_win;
    
    union() {
        difference() {
            // Flat handle plate
            hull() {
                r = 4.0;
                translate([r, r, 0]) cylinder(r = r, h = t_h, $fn = 16);
                translate([handle_w - r, r, 0]) cylinder(r = r, h = t_h, $fn = 16);
                translate([handle_w - r, handle_h - r, 0]) cylinder(r = r, h = t_h, $fn = 16);
                translate([r, handle_h - r, 0]) cylinder(r = r, h = t_h, $fn = 16);
            }
            
            // Full-width ergonomic top finger grip cutout
            grip_w = max(40.0, handle_w - 24.0);
            translate([handle_w / 2, handle_h - 18, -0.5]) {
                hull() {
                    translate([-grip_w / 2 + 7, 0, 0]) cylinder(r = 7, h = t_h + 1.0, $fn = 20);
                    translate([ grip_w / 2 - 7, 0, 0]) cylinder(r = 7, h = t_h + 1.0, $fn = 20);
                }
            }
            
            // Mortise slots near bottom for base tabs (bottom wall is 1.6mm)
            for (i = [1 : n_tabs]) {
                yc = i * pitch_y;
                translate([yc - tab_w / 2 - c, bot_perim, -0.5])
                    cube([tab_w + 2 * c, t_base + 2 * c, t_h + 1.0]);
            }
            
            // Skeletonized weight-relief truss cutouts along upright body
            if (skel_h > 15.0 && handle_w > 30.0) {
                for (w_i = [0 : n_win - 1]) {
                    wx = 8.0 + w_i * (win_w + 4.0);
                    translate([wx, skel_y0, -0.5]) {
                        hull() {
                            r_w = 3.0;
                            translate([r_w, r_w, 0]) cylinder(r = r_w, h = t_h + 1.0, $fn = 16);
                            translate([win_w - r_w, r_w, 0]) cylinder(r = r_w, h = t_h + 1.0, $fn = 16);
                            translate([win_w - r_w, skel_h - r_w, 0]) cylinder(r = r_w, h = t_h + 1.0, $fn = 16);
                            translate([r_w, skel_h - r_w, 0]) cylinder(r = r_w, h = t_h + 1.0, $fn = 16);
                        }
                    }
                }
            }
        }
        
        // Thin bottom support lip (1.6mm thick, 4 perimeters) matching outer perimeter below slots
        lip_t = 1.6;
        translate([2.0, 0, t_h])
            cube([handle_w - 4.0, bot_perim, lip_t]);
            
        // Thick diagonal truss supports in window bays for greater strength
        if (skel_h > 15.0 && handle_w > 30.0) {
            d_diag = 4.5;
            for (w_i = [0 : n_win - 1]) {
                wx = 8.0 + w_i * (win_w + 4.0);
                hull() {
                    translate([wx + 2, skel_y0 + 2, 0]) cylinder(d = d_diag, h = t_h, $fn = 16);
                    translate([wx + win_w - 2, skel_y0 + skel_h - 2, 0]) cylinder(d = d_diag, h = t_h, $fn = 16);
                }
                hull() {
                    translate([wx + 2, skel_y0 + skel_h - 2, 0]) cylinder(d = d_diag, h = t_h, $fn = 16);
                    translate([wx + win_w - 2, skel_y0 + 2, 0]) cylinder(d = d_diag, h = t_h, $fn = 16);
                }
            }
        }
    }
}

module loading_tray_handles() {
    if (_tray_valid) {
        ny = max(1, _as_built_f0[3]);
        rot = _as_built_f0[5];
        span_y = (rot == 0) ? _box_depth + (ny - 1) * (_box_depth + container_gap) : _box_width + (ny - 1) * (_box_width - _nest_depth + container_gap);
        
        _single_loading_handle();
        translate([span_y + 12, 0, 0]) _single_loading_handle();
    }
}

module plate_loading_tray() {
    if (_tray_valid) {
        loading_tray_base();
        
        ny = max(1, _as_built_f0[3]);
        rot = _as_built_f0[5];
        span_y = (rot == 0) ? _box_depth + (ny - 1) * (_box_depth + container_gap) : _box_width + (ny - 1) * (_box_width - _nest_depth + container_gap);
        
        translate([0, span_y + 12, 0])
            loading_tray_handles();
    }
}



// ============================================================
//  SECTION 14: DISPATCH
// ============================================================

// Previews
if      (render_part == "assembly_preview")        assembly_preview();

// Lid options
else if (render_part == "lid_pip")                 plate_lid_pip();
else if (render_part == "lid_with_backing")        plate_lid_with_backing();
else if (render_part == "lid_no_backing")          plate_lid_no_backing();
else if (render_part == "lid_labels")              plate_lid_labels();
else if (render_part == "lid_backing")             plate_lid_backing();

// Latch options
else if (render_part == "latches_multimaterial")   plate_latches_in_lid_position();
else if (render_part == "latches_plated")          plate_latches_only();

// Box options
else if (render_part == "box_with_backing")        plate_box_with_backing();
else if (render_part == "box_no_backing")          plate_box_no_backing();
else if (render_part == "box_labels")              plate_box_labels();
else if (render_part == "box_backing")             plate_box_backing();

// Accessories & Tools
else if (render_part == "stacking_lip")            plate_lip();
else if (render_part == "lapping_cartridge")       lapping_cartridge();
else if (render_part == "dessicant_holder" || render_part == "dessicant_can") {
    if (_des_valid) plate_dessicant_holder();
    else echo("No valid desiccant canister fits in current configuration (fitment is none).");
}
else if (render_part == "dessicant_body") {
    if (_des_valid) {
        if (_des_count > 1 && !_des_has_custom) plate_dessicant_bodies();
        else dessicant_canister_body();
    } else echo("No valid desiccant canister fits in current configuration (fitment is none).");
}
else if (render_part == "dessicant_lid") {
    if (_des_valid) {
        if (_des_count > 1 && !_des_has_custom) plate_dessicant_lids();
        else dessicant_lid();
    } else echo("No valid desiccant canister fits in current configuration (fitment is none).");
}
else if (render_part == "dessicant_funnel" || render_part == "funnel") {
    if (_des_valid) dessicant_funnel();
    else echo("No valid desiccant canister fits in current configuration (fitment is none).");
}
else if (render_part == "loading_tray" || render_part == "tray_plated") {
    if (_tray_valid) plate_loading_tray();
    else echo("Loading tray is not compatible with current configuration or container.");
}
else if (render_part == "tray_base") {
    if (_tray_valid) loading_tray_base();
    else echo("Loading tray is not compatible with current configuration or container.");
}
else if (render_part == "tray_handles" || render_part == "tray_handle") {
    if (_tray_valid) loading_tray_handles();
    else echo("Loading tray is not compatible with current configuration or container.");
}

// Diagnostics & Checks

// Legacy aliases (fully preserved for CLI & workflow backwards compatibility)
else if (render_part == "lid")                     plate_lid();
else if (render_part == "lid_with_latches")        plate_lid_pip();
else if (render_part == "lid_only")                plate_lid_no_backing();
else if (render_part == "lid_without_latches")     plate_lid_no_backing();
else if (render_part == "lid_backed")              plate_lid_with_backing();
else if (render_part == "lid_only_backed")         plate_lid_with_backing();
else if (render_part == "box" || render_part == "box_body") plate_box();
else if (render_part == "box_backed")              plate_box_backed();
else if (render_part == "latches_only" || render_part == "locking_latch") plate_latches_only();
else if (render_part == "latches_in_lid_position") plate_latches_in_lid_position();
else if (render_part == "lip" || render_part == "stacking_lip_insert") plate_lip();
else if (render_part == "plated_main")             { echo("Warning: plated_main is deprecated; arrange individual parts in your slicer."); plate_main(); }
else if (render_part == "plated_main_labels")      plate_main_labels();
else if (render_part == "plated_main_backing")     plate_main_backing();
else if (render_part == "plated_all")              { echo("Warning: plated_all is deprecated; arrange individual parts in your slicer."); plate_all(); }
else if (render_part == "plated_all_labels")       plate_all_labels();
else assert(false, str("Unknown render_part: '", render_part, "'"));
