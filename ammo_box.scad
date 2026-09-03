// ============================================================
//  ammo_box.scad — parametric ammunition box with sliding lid
//
//  X = width (lid slides +X)   Y = depth (label faces)   Z = height
//  Origin at the -X / -Y / bottom outer corner.
//
//  Packing:  hex    = staggered rows, scalloped ±X ends that nest
//            square = plain grid, rectangular footprint
//
//  base = floor + pocket block + fixed X=0 wall + lower side walls
//  lid  = ceiling panel + upper walls, riding dovetail rails
//
//  The footprint is decided once in 2D (Section 6) as a margin halo
//  around the pocket centres; cavity, lip, rails and splits derive from it.
// ============================================================

include <cartridge_db.scad>
use <qr.scad>

$fa = $preview ? 12  : 4;
$fs = $preview ? 1.0 : 0.3;

/* [Part] */

// Piece to render, already oriented for the print bed
render_part = "assembly_preview"; // [assembly_preview, box_body, lid, stacking_lip_insert, box_labels, lid_labels, plated_main, plated_main_labels, plated_all, plated_all_labels]
//nest_check,test also available

/* [Cartridge] */

// Chambering; must match name[0] in cartridge_db.scad
selected_cartridge_name = "9x19mm"; // [".17 HM2", ".17 HMR", ".17 Remington", ".204 Ruger", ".218 Bee", ".22 Hornet", ".22 LR", ".22 Short", ".22 WMR", ".22 WRF", ".22-250 Remington", ".220 Swift", ".222 Remington", ".223 Remington", ".224 Valkyrie", ".243 Winchester", ".25 ACP", ".25-06 Remington", ".25-20 Winchester", ".270 Winchester", ".277 SIG Fury", ".30 Carbine", ".30 Luger", ".30 Super Carry", ".30-06 Springfield", ".30-30 Winchester", ".30-40 Krag", ".300 Blackout", ".300 PRC", ".300 Win Mag", ".303 British", ".308 Winchester", ".32 ACP", ".32 H&R Magnum", ".32 S&W Long", ".32 Winchester Special", ".32-20 Winchester", ".327 Federal Magnum", ".338 Lapua Magnum", ".338 Win Mag", ".348 Winchester", ".35 Remington", ".35 Whelen", ".350 Legend", ".357 Magnum", ".357 Maximum", ".357 SIG", ".375 H&H Magnum", ".38 S&W", ".38 Special", ".38 Super Auto", ".38-40 Winchester", ".38-55 Winchester", ".380 ACP", ".40 S&W", ".400 Legend", ".405 Winchester", ".41 Remington Magnum", ".416 Rigby", ".44 Magnum", ".44 Special", ".44-40 Winchester", ".444 Marlin", ".45 ACP", ".45 Auto Rim", ".45 Colt", ".45 GAP", ".45 Schofield", ".45 Win Mag", ".45-70 Government", ".450 Bushmaster", ".454 Casull", ".458 SOCOM", ".458 Win Mag", ".460 S&W Magnum", ".470 Nitro Express", ".475 Linebaugh", ".480 Ruger", ".50 AE", ".50 Beowulf", ".50-70 Government", ".50-140 Sharps", ".500 Linebaugh", ".500 S&W Magnum", ".577 Nitro Express", "4.6x30mm", "5.56x45mm", "5.7x28mm", "6mm ARC", "6mm Creedmoor", "6.5 Creedmoor", "6.5 Grendel", "6.5 PRC", "6.5x52 Carcano", "6.5x55 Swedish", "6.8 SPC", "7mm Rem Mag", "7mm-08 Remington", "7x57mm Mauser", "7.5x55mm Swiss", "7.62x25 Tokarev", "7.62x39mm", "7.62x54mmR", "7.65x53mm Argentine", "7.92x33mm Kurz", "8mm Lebel", "8x57mm IS", "9x18 Makarov", "9x19mm", "10mm Auto", "12.7x99mm"]


// Pocket follows the real case profile; only affects bottleneck cartridges
pocket_case_profile = "profiled"; // [profiled, straight]
// Extra radial air over the shoulder and neck, on top of cartridge_hole_clearance
neck_extra_clearance = 0.10; // [0:0.01:1]

// Nose shape; auto maps the database token (RN/FMJ/SP/BT/FP/HP/WC/SWC)
bullet_profile = "auto"; // [auto, rn_pistol, rn_rifle, fn, wc, swc, hp_pistol, hp_rifle]

// Add round-nose pistol clearance to every pocket
include_rn_pistol = false;
// Add spire-point rifle clearance to every pocket
include_rn_rifle = false;
// Add flat-nose clearance to every pocket
include_fn = false;
// Add wadcutter clearance to every pocket; maximal envelope, no nose support
include_wc = false;
// Add semi-wadcutter clearance to every pocket
include_swc = false;
// Add pistol hollow-point clearance to every pocket
include_hp_pistol = false;
// Add rifle hollow-point clearance to every pocket
include_hp_rifle = false;

/* [Layout] */

// hex staggers rows for density; square is a plain grid in a plain box
packing_pattern = "hex"; // [hex, square]

// Pockets along Y
box_rows = 10; // [1:1:40]
// Pockets along X
box_columns = 10; // [1:1:40]

// Material between neighbouring pockets; 0 leaves a knife edge -- must override printer minimum feature width to 85%
box_inner_wall_thickness = 0.0; // [0:0.1:5]

// Percent of cartridge length standing above the pocket block
percent_cartridge_exposed = 33; // [5:1:95]

// Outer corner fillet, square pattern only; capped at the wall thickness
box_corner_radius = 2.0; // [0:0.5:10]

/* [Walls] */

// Perimeter wall
box_outer_wall_thickness = 2.4; // [1:0.1:6]
// Floor under the pockets
box_bottom_thickness = 2.0; // [0.8:0.1:6]
// Ceiling panel carried by the lid
lid_panel_thickness = 1.6; // [0.8:0.1:6]

/* [Clearances] */

// Added to the pocket radius
cartridge_hole_clearance = 0.12; // [0:0.01:0.5]
// Added to the rim counterbore radius
rim_counterbore_clearance = 0.12; // [0:0.01:0.5]
// Extra fudge folded into every fit
global_print_clearance = 0.0; // [0:0.01:0.5]
// Air above the rim, under the ceiling; raise to ~1.0 with a conforming nose socket
cartridge_headroom = 0.5; // [0:0.1:5]
// Extra height so the sliding lid clears every rim
box_cavity_overhead_clearance = 0.5; // [0:0.1:5]
// Sliding gap at the base/lid seam
box_lid_clearance = 0.15; // [0:0.01:0.5]
// Air between the outermost pocket and the wall
cavity_side_clearance = 0.3; // [0:0.05:2]

/* [Lid rail] */

// full = symmetric dovetail inside the wall; half = lid wraps a base tongue
lid_rail_style = "half"; // [full, half]

// full: dovetail root width. half: tongue root thickness
lid_rail_width = 0.8; // [0.3:0.05:4]
// full: extra half-width per side. half: outboard growth at the top
lid_rail_flare = 0.60; // [0.1:0.05:3]
// Rail height above the seam
lid_rail_height = 1.2; // [0.4:0.1:4]
// Rail-to-groove sliding fit
lid_rail_clearance = 0.1; // [0:0.01:0.4]
// Thinnest wall the joint is allowed to leave
lid_rail_skin = 0.5; // [0.2:0.05:2]

// Snap bump sphere diameter
lid_detent_diameter = 1.4; // [0.4:0.05:3]
// Interference the lid flexes over to snap home
lid_detent_engagement = 0.1; // [0:0.05:1]
// Open travel as a fraction of box width
lid_open_fraction = 0.40; // [0.1:0.05:0.9]

/* [Stacking and nesting] */

// inset: male ring on the lid. outset: male ring under the base
stacking_lip_type = "inset"; // [inset, outset]
// Ring wall thickness
stacking_lip_width = 1.2; // [0.4:0.1:5]
// Ring height
stacking_lip_height = 1.2; // [0.4:0.1:6]
// Male-to-female stacking fit
stacking_lip_clearance = 0.2; // [0:0.01:0.6]
// Depth the insert tab sinks into the lid channel
stacking_lip_tab_depth = 0.6; // [0.1:0.05:2]
// Insert tab fit in its channel
stacking_lip_tab_clearance = 0.15; // [0:0.01:0.5]

// Slide gap between end-to-end nested boxes; hex pattern only
nest_clearance = 0.3; // [0:0.05:2]

/* [Labels] */

// Any font installed on this machine
label_font = "Overpass:style=Bold";
// Deboss depth; label-only renders emit matching positives
label_depth = 0.6; // [0.2:0.1:3]
// Lid text height
label_size_lid = 6.0; // [2:0.5:20]
// Side text height
label_size_side = 4.0; // [2:0.5:20]

/* [Plating] */

// Gap between parts on the plated_* layouts
plate_gap = 5.0; // [0:0.5:30]
// auto picks whichever arrangement has the smaller longest edge
plate_layout = "auto"; // [auto, rows_y, rows_x]

/* [Printer] */

// Slicer layer height; the seam and ceiling snap to it so rail and detent land on layer boundaries
layer_height = 0.2; // [0:0.01:0.4]
// First layer height; set equal to layer_height for exact alignment
first_layer_height = 0.2; // [0:0.01:0.5]


/* [Preview] */

// Cartridges drawn per axis in assembly_preview
preview_cartridge_count = 3; // [0:1:20]

/* [Hidden] */


// Deboss a QR code and maker text into the bottom of the base
watermark_enable = true;
// URL encoded in the QR
watermark_qr_url = "https://tinyurl.com/yr83tyw5";
// Error correction: L ~7%, M ~15%, Q ~25%, H ~30%
watermark_qr_ecc = "M"; // [L, M, Q, H]
// QR patch size, square
watermark_qr_size = 23.2; // [8:0.1:80]
// Skip the watermark if scaling drops the QR below this
watermark_qr_min_size = 20.0; // [8:0.5:40]
// Maker text under the QR
watermark_text = "SimplifyAndAddCoffee";
// Maker text cap height
watermark_text_size = 3.2; // [1:0.1:10]
// Gap between QR and text
watermark_gap = 1.6; // [0:0.1:10]
// Deboss depth into the floor
watermark_depth = 0.4; // [0.2:0.05:2]
// Clear space kept inside the wall
watermark_margin = 2.0; // [0:0.5:10]

// ============================================================
//  SECTION 1: DERIVED VALUES
// ============================================================

_CART = cart_get(selected_cartridge_name);
assert(!is_undef(_CART), str(
    "\n\n  !! CARTRIDGE NOT FOUND: '", selected_cartridge_name, "'\n",
    "  Must match name[0] in cartridge_db.scad.\n"));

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

// ── 1a2. Nose profile ──
// Rifle class picks the long ogive; bottleneck or a long straight case.
_rifle = cart_is_bottleneck(_CART) || _case_len >= 40;

// DB tokens are RN FMJ SP BT FP HP (WC/SWC accepted); unknown falls back to
// round nose, never a wadcutter, which would leave the nose unsupported.
function _nose_of(t) =
      t == "WC"  ? "wc"
    : t == "SWC" ? "swc"
    : t == "FP"  ? "fn"
    : t == "HP"  ? (_rifle ? "hp_rifle" : "hp_pistol")
    : _rifle     ? "rn_rifle"
    : "rn_pistol";

_nose = (bullet_profile == "auto") ? _nose_of(cart_bullet_nose(_CART)) : bullet_profile;
_nose_extra = [for (n = [["rn_pistol", include_rn_pistol], ["rn_rifle", include_rn_rifle],
                         ["fn", include_fn], ["wc", include_wc], ["swc", include_swc],
                         ["hp_pistol", include_hp_pistol], ["hp_rifle", include_hp_rifle]])
               if (n[1]) n[0]];
_noses = concat([_nose], _nose_extra);

// ── 1a3. Case profile (bottleneck) ──
// shoulder_diameter / shoulder_angle / neck_diameter are the SAAMI-controlled
// trio and fully determine the cone; the DB's shoulder_length is documentation.
_bottleneck = cart_is_bottleneck(_CART);
_neck_d = cart_neck_diameter(_CART);
_neck_l = cart_neck_length(_CART);
_shld_d = cart_shoulder_diameter(_CART);
_shld_a = cart_shoulder_angle(_CART);

_shld_axial = _bottleneck ? (_shld_d - _neck_d) / 2 / tan(_shld_a) : 0;
_body_l     = _bottleneck ? _case_len - _neck_l - _shld_axial : _case_len;
_neck_wall  = _bottleneck ? (_neck_d - cart_bullet_diameter(_CART)) / 2 : undef;

// ── 1b. Governing radius ──
_hole_r      = cart_base_diameter(_CART) / 2 + _pocket_clearance;
_rim_r       = cart_is_rimmed(_CART) ? cart_rim_diameter(_CART) / 2 + _rim_clearance : _hole_r;
_governing_r = max(_hole_r, _rim_r);

// ── 1c. Grid ──
_square      = (packing_pattern == "square");
_cell_insc_r = max(_governing_r, _hole_r + box_inner_wall_thickness / 2);
_cell_circ_r = _cell_insc_r / cos(30);
_col_pitch_x   = 2 * _cell_insc_r;
_row_pitch_y   = _square ? _col_pitch_x : 1.5 * _cell_circ_r;
_row_stagger_x = (_square || box_rows < 2) ? 0 : _col_pitch_x / 2;
_grid_span_x = (box_columns - 1) * _col_pitch_x + _row_stagger_x;
_grid_span_y = (box_rows    - 1) * _row_pitch_y;

// ── 1d. Footprint ──
// Halo radius = pocket centre to outer skin; isotropic, so the margin holds
// on flats, scallops and corners alike.
_halo_r   = _governing_r + cavity_side_clearance + box_outer_wall_thickness;
_corner_r = _square ? min(box_corner_radius, box_outer_wall_thickness) : 0;
_box_width = _grid_span_x + 2 * _halo_r;
_box_depth = _grid_span_y + 2 * _halo_r;

// ── 1e. End-to-end nesting (hex only) ──
function _nest_limit(dy) = 2 * _halo_r - sqrt(max(0, 4 * _halo_r * _halo_r - dy * dy));
_nest_depth = _square ? 0 : max(0, min(_row_stagger_x, _nest_limit(_row_pitch_y),
                                       _nest_limit(2 * _row_pitch_y)) - nest_clearance);
_nest_pitch = _box_width - _nest_depth;

function _snap(z) = layer_height <= 0 ? z
    : first_layer_height + ceil((z - first_layer_height) / layer_height - 1e-6) * layer_height;

// ── 1f. Height stack ──
_seam_z       = _snap(box_bottom_thickness + _cart_col * (1 - percent_cartridge_exposed / 100));
_pocket_depth = _seam_z - box_bottom_thickness;
_rim_z        = box_bottom_thickness + _cart_col + _length_clearance;
_ceiling_z    = _snap(_rim_z + cartridge_headroom + box_cavity_overhead_clearance);

_box_total_height = _ceiling_z + lid_panel_thickness;
_exposed_height   = _cart_col - _pocket_depth;
_lid_wall_height  = _ceiling_z - _seam_z - box_lid_clearance;
_shld_z_hi        = _rim_z - _body_l;   // body/shoulder junction, world Z

// ── 1g. Part split ──
// The seam lands where the wall ring has reached constant cross-section:
// hex is full-depth only from _halo_r (outer) and _halo_r + wall (eroded
// cavity); cutting earlier leaves the lid scalloped webs and a step.
_seam_x = _square ? box_outer_wall_thickness
                  : max(_halo_r + box_outer_wall_thickness,
                        box_outer_wall_thickness + _row_stagger_x);
_lid_travel = _box_width * lid_open_fraction;

// ── 1h. Rail geometry ──
// Profiles drawn in (u,z): u = distance inboard from the wall's outer face.
_wall = box_outer_wall_thickness;

_skin_lid  = (lid_rail_style == "half")
    ? _wall - lid_rail_width - lid_rail_flare - lid_rail_clearance
    : (_wall - lid_rail_width) / 2 - lid_rail_flare - lid_rail_clearance;
_skin_base = (lid_rail_style == "half") ? lid_rail_width : _skin_lid;

// Detent rides the flat top of the tongue / rail.
_rail_u = (lid_rail_style == "half")
    ? _wall - (lid_rail_width + lid_rail_flare) / 2 : _wall / 2;
_detent_band = (lid_rail_style == "half") ? lid_rail_width + lid_rail_flare : lid_rail_width;
_detent_y_front = _rail_u;
_detent_y_back  = _box_depth - _rail_u;

_rail_x_limit = _box_width - _seam_x;   // end of the constant-section band
_detent_r     = lid_detent_diameter / 2;
_detent_x_closed = _seam_x + _wall + lid_detent_diameter;
_detent_x_open   = _detent_x_closed + _lid_travel;
//_detent_z = _seam_z + lid_rail_height + lid_rail_clearance     + lid_detent_engagement - _detent_r;
_detent_z = _seam_z + lid_rail_height / 2;
_detent_u = _wall - lid_rail_width - lid_rail_clearance - lid_detent_engagement + _detent_r;


// ── 1i. Misc ──
_lip_inset = box_outer_wall_thickness - stacking_lip_width;
_label_t   = abs(label_depth);
_cart_fn   = $preview ? 16 : 48;

// ── 1j. Bottom watermark ──
// OpenSCAD has no portable text metric, so estimate generously and auto-scale.
function _est_text_w(s, sz) = len(s) * sz * 0.62;
_wm_art_w = max(watermark_qr_size, _est_text_w(watermark_text, watermark_text_size));
_wm_art_h = watermark_qr_size + watermark_gap + watermark_text_size;
_wm_fit_x = _box_width - 2 * (box_outer_wall_thickness + watermark_margin);
_wm_fit_y = _box_depth - 2 * (box_outer_wall_thickness + watermark_margin);
_wm_scale = min(1, _wm_fit_x / _wm_art_w, _wm_fit_y / _wm_art_h);
_wm_on    = watermark_enable && _wm_scale * watermark_qr_size >= watermark_qr_min_size;

// ── 1k. Plate layout ──
_pl_lift = (stacking_lip_type == "outset") ? stacking_lip_height : 0;
_pl_a_x = _box_width + plate_gap + _box_depth;
_pl_a_y = max(2 * _box_depth + plate_gap, _box_width);
_pl_b_x = max(2 * _box_width + plate_gap, _box_depth);
_pl_b_y = _box_depth + plate_gap + _box_width;
_pl_a = (plate_layout == "rows_y") ? true
      : (plate_layout == "rows_x") ? false
      : max(_pl_a_x, _pl_a_y) <= max(_pl_b_x, _pl_b_y);

// ============================================================
//  SECTION 2: ASSERTS AND DIAGNOSTICS
// ============================================================

assert(percent_cartridge_exposed > 0 && percent_cartridge_exposed < 100,
    "percent_cartridge_exposed must be 0-100 (exclusive).");
assert(_seam_z > box_bottom_thickness,
    "Pocket depth <= 0 — reduce percent_cartridge_exposed.");
assert(_bullet_h > 0.5, str(
    "Exposed bullet length is ", _bullet_h, " mm — check col vs case_length in the DB."));
assert(_pocket_depth < _cart_col + _length_clearance - _rim_t, str(
    "Rim buried in pocket block (depth ", _pocket_depth, " vs rim seat ",
    _cart_col + _length_clearance - _rim_t, "). Increase exposure."));
assert(_lid_wall_height > lid_rail_height + lid_rail_clearance, str(
    "Lid wall (", _lid_wall_height, ") shorter than rail (",
    lid_rail_height + lid_rail_clearance, "). Increase headroom or exposure."));

assert(lid_rail_flare > 0, "lid_rail_flare must be > 0 or the lid lifts off.");
assert(min(_skin_lid, _skin_base) >= lid_rail_skin, str(
    "Joint leaves only ", min(_skin_lid, _skin_base), " mm (need ", lid_rail_skin,
    ").  lid skin=", _skin_lid, "  base tongue=", _skin_base,
    ".  Shrink lid_rail_width/flare or thicken the wall."));
assert(lid_rail_style != "half" || atan(lid_rail_flare / lid_rail_height) <= 45, str(
    "Tongue overhang ", atan(lid_rail_flare / lid_rail_height),
    " deg from vertical. Raise lid_rail_height or cut lid_rail_flare."));
assert(_detent_r <= _detent_band / 2, str(
    "Detent (dia ", lid_detent_diameter, ") wider than the rail top (",
    _detent_band, "); it will gouge the channel wall."));
assert(_detent_x_open <= _rail_x_limit - lid_detent_diameter, str(
    "Open detent (", _detent_x_open, ") past the end of the straight rail band (",
    _rail_x_limit, "). Reduce lid_open_fraction."));

assert(_lip_inset >= 0, "stacking_lip_width exceeds box_outer_wall_thickness.");
assert(_label_t < box_outer_wall_thickness - lid_rail_skin,
    "label_depth leaves too little wall behind the engraving.");
assert(!watermark_enable || watermark_depth < box_bottom_thickness - 0.4, str(
    "watermark_depth (", watermark_depth, ") leaves under 0.4 mm of floor above it."));

assert(!_bottleneck || (_shld_a > 0 && _shld_a < 90), str(
    "shoulder_angle (", _shld_a, ") must be the half-angle from the case axis, 0-90 deg."));
assert(!_bottleneck || _neck_d < _shld_d, str(
    "neck_diameter (", _neck_d, ") must be smaller than shoulder_diameter (", _shld_d, ")."));
assert(!_bottleneck || _shld_d <= cart_base_diameter(_CART) + 1e-6, str(
    "shoulder_diameter (", _shld_d, ") exceeds base_diameter (",
    cart_base_diameter(_CART), "); it is the LARGE end of the cone."));
assert(!_bottleneck || _body_l > 0.5, str(
    "Bottleneck geometry does not close: neck (", _neck_l, ") + shoulder cone (",
    _shld_axial, ") >= case length (", _case_len, ")."));
    
    assert(stacking_lip_type != "inset" || box_bottom_thickness >= stacking_lip_height + 0.6, str(
    "Inset lip recess (", stacking_lip_height, ") leaves under 0.6 mm of floor above it (bottom ",
    box_bottom_thickness, "). Thicken the floor or shorten the lip."));
assert(max(stacking_lip_tab_depth, _label_t) < lid_panel_thickness - 0.4, str(
    "Tab channel / label recess too deep for a ", lid_panel_thickness, " mm lid panel."));

if (stacking_lip_type == "outset")
    echo("WARNING: outset lip makes the whole floor a bridge over a thin ring — needs full support.");


if (_bottleneck && (_neck_wall < 0.15 || _neck_wall > 0.7))
    echo("WARNING: implausible neck wall", _neck_wall,
         "mm — check neck_diameter vs bullet_diameter.");
if (_bottleneck && abs(cart_shoulder_length(_CART) - _shld_axial) > 0.25)
    echo("NOTE: stored shoulder_length", cart_shoulder_length(_CART),
         "vs cone derived from diameters and angle", _shld_axial, "— using derived.");
if (_bottleneck && _shld_z_hi > _seam_z)
    echo("NOTE: shoulder sits above the seam; the round is gripped on the case body.");
if (watermark_enable && !_wm_on)
    echo("WARNING: watermark suppressed — QR would scale to",
         _wm_scale * watermark_qr_size, "mm.");
if (_wm_on && stacking_lip_type == "outset")
    echo("WARNING: watermark sits inside an outset lip; its recess bridges internally.");

echo("════════════════════════════════════════");
echo("Cartridge:", cart_name(_CART), " Base dia:", cart_base_diameter(_CART),
     " Rim dia:", _rim_r * 2, " Case:", _case_len, " COL:", _cart_col);
echo("Nose:", _nose, " (db token", cart_bullet_nose(_CART), ") extras:", _nose_extra);
if (_bottleneck) echo("Bottleneck: body", _body_l, " cone", _shld_axial, "@", _shld_a,
                      "deg  neck", _neck_l, " neck wall", _neck_wall);
echo("Packing:", packing_pattern, box_columns, "x", box_rows,
     " Pitch X:", _col_pitch_x, " Y:", _row_pitch_y, " stagger:", _row_stagger_x);
echo("Box WxDxH:", _box_width, "x", _box_depth, "x", _box_total_height, " Halo r:", _halo_r);
echo("Seam z:", _seam_z, " Ceiling z:", _ceiling_z, " Lid wall h:", _lid_wall_height,
     " Exposed:", _exposed_height);
echo("Rail:", lid_rail_style, " lid skin:", _skin_lid, " base tongue:", _skin_base);
echo("Nesting: interlock", _nest_depth, " pitch", _nest_pitch, " saving",
     100 * _nest_depth / _box_width, "%");
echo("Plate:", _pl_a ? "rows_y" : "rows_x", " bed needed:",
     _pl_a ? _pl_a_x : _pl_b_x, "x", _pl_a ? _pl_a_y : _pl_b_y);
echo("════════════════════════════════════════");

// ============================================================
//  SECTION 3: PURE FUNCTIONS
// ============================================================

function pocket_x(col, row) =
    _halo_r + col * _col_pitch_x + ((row % 2 == 1) ? _row_stagger_x : 0);
function pocket_y(row) = _halo_r + row * _row_pitch_y;
function _label_lines(v) = is_string(v) ? [v] : v;


// ============================================================
//  SECTION 4: CARTRIDGE GEOMETRY
//  Every nose spans exactly z = 0 (shank base) to z = h (tip or meplat),
//  so pocket depth always matches COL.
// ============================================================

// Tangent ogive: shank, then a dome k*r long ending at the tip.
module _ogive(r, h, k) {
    nose = min(r * k, h);
    if (h > nose) cylinder(r = r, h = h - nose, $fn = _cart_fn);
    translate([0, 0, h - nose]) intersection() {
        scale([1, 1, nose / r]) sphere(r = r, $fn = _cart_fn);
        cylinder(r = r, h = nose, $fn = _cart_fn);
    }
}

// Ogive truncated to a flat meplat at z = h.
module _ogive_flat(r, h, k, over) {
    intersection() {
        _ogive(r, h + over, k);
        cylinder(r = r, h = h, $fn = _cart_fn);
    }
}

// Semi-wadcutter: full-diameter shank, sharp shoulder, conical nose.
module _nose_swc(r, h) {
    f = h * 0.35;
    cylinder(r = r, h = f, $fn = _cart_fn);
    translate([0, 0, f]) cylinder(r1 = r * 0.88, r2 = r * 0.55, h = h - f, $fn = _cart_fn);
}

// Hollow point. The cavity is preview-only: in a pocket it would stand up
// as an unsupported plastic spike and block any non-HP round.
module _nose_hp(r, h, k, cavity) {
    cav = min(h * 0.3, r);
    difference() {
        _ogive_flat(r, h, k, r * 0.3);
        if (cavity)
            translate([0, 0, h - cav])
                cylinder(r1 = r * 0.12, r2 = r * 0.5, h = cav + 0.01, $fn = _cart_fn);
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

// Case half-section in (r, z): head face at z = 0, mouth at z = _case_len,
// rim/belt below 0.  taper is preview-only — a tapered POCKET becomes a
// cone-in-cone taper lock and grips the round after a few mm.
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
            ? [[base_r, 0],
               [base_r - tap * _body_l, _body_l],
               [_shld_d / 2 + rc_neck,  _body_l],
               [_neck_d / 2 + rc_neck,  _body_l + _shld_axial],
               [_neck_d / 2 + rc_neck,  len]]
            : [[base_r, 0], [base_r - tap * len, len]]
    ) concat(head, body);

// Insertion envelope: pocket radius at any station is the largest radius
// anywhere ahead of it toward the mouth.  Guarantees the round goes in and
// out, and leaves no internal ceilings for the printer.
function _sfxmax(p, i) = i >= len(p) ? 0 : max(p[i][0], _sfxmax(p, i + 1));
function _sweep(p, seed) = [for (i = [0 : len(p) - 1]) [max(seed, _sfxmax(p, i)), p[i][1]]];

module _revolve(pts) {
    rotate_extrude($fn = _cart_fn)
        polygon(concat([[0, pts[0][1]]], pts, [[0, pts[len(pts) - 1][1]]]));
}

module case_solid(rc = 0, rc_rim = 0, rc_neck = 0, zc = 0, taper = false, swept = false) {
    p = _case_profile(rc, rc_rim, rc_neck, zc, taper);
    _revolve(swept ? _sweep(p, _bullet_r + rc) : p);
}

// Straight-cylinder case, for pocket_case_profile = "straight".
module case_solid_straight(rc = 0, rc_rim = 0, zc = 0) {
    base_r = cart_base_diameter(_CART) / 2 + rc;
    if (cart_is_rimmed(_CART))
        translate([0, 0, -(cart_rim_thickness(_CART) + zc)])
            // max(): a rebated rim must not choke the pocket mouth
            cylinder(r = max(cart_rim_diameter(_CART) / 2 + rc_rim, base_r),
                     h = cart_rim_thickness(_CART) + zc, $fn = _cart_fn);
    cylinder(r = base_r, h = _case_len + zc, $fn = _cart_fn);
}

// Upright cartridge for pocket use, rim base at Z = 0.
module cartridge_solid(clearance = 0, rim_clr = 0, len_clr = 0,
                       profiled = true, swept = false) {
    neck_rc = clearance + ((profiled && _bottleneck) ? neck_extra_clearance : 0);
    if (profiled) case_solid(clearance, rim_clr, neck_rc, len_clr, !swept, swept);
    else          case_solid_straight(clearance, rim_clr, len_clr);
    translate([0, 0, _case_len + len_clr])
        _cartridge_bullets(_bullet_r + clearance, _bullet_h + len_clr,
                           _seat_depth + clearance);
}

// Coloured preview: always the true profile, cavities included.
module cartridge_silhouette() {
    color("Goldenrod") case_solid(taper = true);
    color(_bottleneck ? "#B87333" : "#888888")
        translate([0, 0, _case_len])
            _cartridge_bullets(_bullet_r, _bullet_h, _seat_depth, true);
}

// ============================================================
//  SECTION 5: POCKETS
// ============================================================

// Cartridge flipped nose-down, tip at Z = 0.
module cartridge_pocket() {
    rotate([180, 0, 0]) translate([0, 0, -(_cart_col + _length_clearance)])
        cartridge_solid(_pocket_clearance, _rim_clearance, _length_clearance,
                        pocket_case_profile == "profiled", true);
}

module pocket_array() {
    for (row = [0 : box_rows - 1], col = [0 : box_columns - 1])
        translate([pocket_x(col, row), pocket_y(row), box_bottom_thickness])
            cartridge_pocket();
}

// ============================================================
//  SECTION 6: 2D PROFILE — single source of truth for the footprint
//  hex:    _halo_r halo round every pocket + a slab squaring off ±Y,
//          leaving the ±X ends scalloped so boxes interdigitate.
//  square: plain rectangle, optional corner fillet.
//  Either way the cavity is offset(-wall), which holds the margin exactly.
// ============================================================

module row_halo_2d(row) {
    hull() for (col = [0, box_columns - 1])
        translate([pocket_x(col, row), pocket_y(row)]) circle(r = _halo_r);
}

module profile_outer_2d() {
    if (_square)
        translate([_corner_r, _corner_r]) offset(r = _corner_r)
            square([_box_width - 2 * _corner_r, _box_depth - 2 * _corner_r]);
    else {
        for (row = [0 : box_rows - 1]) row_halo_2d(row);
        if (_grid_span_x > 0) translate([_halo_r, 0]) square([_grid_span_x, _box_depth]);
    }
}

module profile_cavity_2d() { offset(r = -box_outer_wall_thickness) profile_outer_2d(); }

// Closed ring following the outer contour.
module profile_lip_2d(inset, width) {
    difference() {
        offset(delta = -inset)           profile_outer_2d();
        offset(delta = -(inset + width)) profile_outer_2d();
    }
}

// ============================================================
//  SECTION 7: SHELL AND SPLIT
// ============================================================

module cavity_solid(h) { linear_extrude(h) profile_cavity_2d(); }

// Cavity prism up to the seam; pockets are cut at assembly level.
module pocket_block() { cavity_solid(_seam_z); }

module box_shell_monolithic() {
    difference() {
        linear_extrude(_box_total_height) profile_outer_2d();
        translate([0, 0, box_bottom_thickness])
            cavity_solid(_ceiling_z - box_bottom_thickness);
    }
}

// Base: everything below the seam, plus the fixed X=0 wall stopping
// box_lid_clearance short of the ceiling so the panel clears it.
module split_base_keep() {
    translate([-1, -1, -1]) cube([_box_width + 2, _box_depth + 2, _seam_z + 1]);
    translate([-1, -1, _seam_z])
        cube([_seam_x + 1, _box_depth + 2, _ceiling_z - _seam_z - box_lid_clearance]);
}

// Lid: walls clear of the fixed wall, plus the full-width ceiling panel.
module split_lid_keep() {
    translate([_seam_x + box_lid_clearance, -1, _seam_z + box_lid_clearance])
        cube([_box_width - _seam_x + 1, _box_depth + 2,
              _ceiling_z - _seam_z - box_lid_clearance + 1]);
    translate([-1, -1, _ceiling_z])
        cube([_box_width + 2, _box_depth + 2, _box_total_height - _ceiling_z + 1]);
}

// ============================================================
//  SECTION 8: LID RAIL INTERFACE
//  Cross-sections in (u,z), extruded along X and mirrored for the back wall.
//  grow=0 -> base solid;  grow=clearance -> lid cutter.
// ============================================================

module rail_profile_2d() {
    w = lid_rail_width; f = lid_rail_flare;
    h = lid_rail_height; t = box_outer_wall_thickness;
    if (lid_rail_style == "half")
        // Base tongue: inner slice of the wall leaning outboard as it rises,
        // so the lid's hook tucks under. Clamped at u = t (cavity face).
        polygon([[t - w, 0], [t, 0], [t, h], [t - w - f, h]]);
    else
        polygon([[t/2 - w/2, 0], [t/2 + w/2, 0], [t/2 + w/2 + f, h], [t/2 - w/2 - f, h]]);
}

module _rail_bar(y_face, grow, flip, x0, x1) {
    translate([x0, y_face, _seam_z]) rotate([90, 0, 90])
        linear_extrude(x1 - x0)
            offset(delta = grow) mirror([flip ? 1 : 0, 0]) rail_profile_2d();
}

// cutter=false -> base rail, clipped to the constant-section band.
// cutter=true  -> lid groove, overrunning both ends so it cannot bottom out.
module lid_rails(grow = 0, cutter = false) {
    x0 = cutter ? _seam_x - 1    : _seam_x;
    x1 = cutter ? _box_width + 1 : _rail_x_limit;
    if (cutter) {
        _rail_bar(0,          grow, false, x0, x1);
        _rail_bar(_box_depth, grow, true,  x0, x1);
    } else intersection() {
        union() {
            _rail_bar(0,          grow, false, x0, x1);
            _rail_bar(_box_depth, grow, true,  x0, x1);
        }
        translate([0, 0, _seam_z - 1])
            linear_extrude(lid_rail_height + 2) profile_outer_2d();
    }
}

// Clipped to the rail top width; a bare sphere is wider than the rail and
// would chew out the channel wall along the whole travel.
module lid_detents(grow = 0) {
    band = _detent_band + 2 * grow;
    for (y = [_detent_y_front, _detent_y_back], x = [_detent_x_closed, _detent_x_open])
        translate([x, y, _detent_z]) intersection() {
            sphere(r = _detent_r + grow, $fn = _cart_fn);
            cube([4 * _detent_r, band, 4 * _detent_r], center = true);
        }
}

// ============================================================
//  SECTION 9: STACKING INTERFACE
//  The lid's male ring is a separate glue-in insert so the lid prints flat.
// ============================================================

module _lip_male(z_base, downward) {
    translate([0, 0, downward ? z_base - stacking_lip_height : z_base])
        linear_extrude(stacking_lip_height) profile_lip_2d(_lip_inset, stacking_lip_width);
}

module _lip_female(z_base, downward) {
    c = stacking_lip_clearance;
    translate([0, 0, downward ? z_base - 0.01 : z_base - stacking_lip_height])
        linear_extrude(stacking_lip_height + 0.02)
            profile_lip_2d(_lip_inset - c, stacking_lip_width + 2 * c);
}

module stacking_lip_channel() {
    c = stacking_lip_tab_clearance;
    translate([0, 0, _box_total_height - stacking_lip_tab_depth - 0.01])
        linear_extrude(stacking_lip_tab_depth + 0.02)
            profile_lip_2d(_lip_inset - c, stacking_lip_width + 2 * c);
}

// Glue-in ring: tab sinks into the lid channel, ring sits proud.
module stacking_lip_insert() {
    linear_extrude(stacking_lip_height) profile_lip_2d(_lip_inset, stacking_lip_width);
    translate([0, 0, stacking_lip_height])
        linear_extrude(stacking_lip_tab_depth)
            profile_lip_2d(_lip_inset - stacking_lip_tab_clearance / 2,
                           stacking_lip_width + stacking_lip_tab_clearance);
}

module stacking_lip_bottom_male()   { _lip_male(0, true); }
module stacking_lip_bottom_female() { _lip_female(0, true); }
module stacking_lip_top_female()    { _lip_female(_box_total_height, false); }

// ============================================================
//  SECTION 10: LABELS AND WATERMARK
//  proud=true  -> overruns the face by 0.01: serves as both the cutter and
//                 the coloured preview plug.
//  proud=false -> flush plug that exactly fills the recess (label plates).
// ============================================================

module _label_stack(lines, sz) {
    line_h  = sz * 1.4;
    total_h = len(lines) * line_h;
    for (i = [0 : len(lines) - 1])
        translate([0, (len(lines) - 1 - i) * line_h - total_h / 2])
            text(lines[i], size = sz, font = label_font, halign = "center", valign = "center");
}

module label_solid(lines_in, face, proud = true) {
    lines = _label_lines(lines_in);
    hz = _label_t + (proud ? 0.01 : 0);
    if (face == "lid_top")
        translate([_box_width/2, _box_depth/2, _box_total_height]) rotate([0, 0, 90])
            translate([0, 0, -_label_t]) linear_extrude(hz) _label_stack(lines, label_size_lid);
    else if (face == "box_front")
        translate([_box_width/2, 0, _seam_z/2]) rotate([90, 0, 0])
            translate([0, 0, -_label_t]) linear_extrude(hz) _label_stack(lines, label_size_side);
    else if (face == "box_back")
        translate([_box_width/2, _box_depth, _seam_z/2]) rotate([90, 0, 180])
            translate([0, 0, -_label_t]) linear_extrude(hz) _label_stack(lines, label_size_side);
}

module side_labels(proud = true) {
    label_solid(cart_name(_CART), "box_front", proud);
    label_solid(cart_name(_CART), "box_back",  proud);
}

// Art is mirrored in X so QR and text read correctly from below; an
// unmirrored QR viewed through the floor will not scan.
module _watermark_art_2d() {
    mirror([1, 0, 0]) {
        translate([0, (_wm_art_h - watermark_qr_size) / 2])
            qr(watermark_qr_url, watermark_qr_ecc, width = watermark_qr_size,
               height = watermark_qr_size, thickness = 0, center = true);
        translate([0, -(_wm_art_h - watermark_text_size) / 2])
            text(watermark_text, size = watermark_text_size, font = label_font,
                 halign = "center", valign = "center");
    }
}

module watermark_solid(proud = true) {
    e = proud ? 0.01 : 0;
    if (_wm_on)
        translate([_box_width / 2, _box_depth / 2, -e])
            linear_extrude(watermark_depth + e) scale(_wm_scale) _watermark_art_2d();
}

module box_labels() { side_labels(false); watermark_solid(false); }
module lid_labels() { label_solid(cart_name(_CART), "lid_top", false); }

// ============================================================
//  SECTION 11: PART ASSEMBLIES (modelled CLOSED)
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
            if (stacking_lip_type == "outset") stacking_lip_bottom_male();
        }
        pocket_array();
        side_labels(true);
        watermark_solid(true);
        if (stacking_lip_type == "inset") stacking_lip_bottom_female();
    }
}

module lid() {
    difference() {
        intersection() { box_shell_monolithic(); split_lid_keep(); }
        lid_rails(lid_rail_clearance, true);
        lid_detents(lid_rail_clearance);
        label_solid(cart_name(_CART), "lid_top", true);
        if (stacking_lip_type == "outset") stacking_lip_top_female();
        stacking_lip_channel();
    }
}

// ============================================================
//  SECTION 12: PRINT PLATES AND PREVIEWS
//  Geometry and labels share the same placements, so multi-material
//  STLs are guaranteed to register.
// ============================================================

module _lid_plate_xform() {
    translate([0, _box_depth, _box_total_height]) rotate([180, 0, 0]) children();
}

module _pl_box() { translate([0, 0, _pl_lift]) children(); }

module _pl_lid() {
    if (_pl_a) translate([0, _box_depth + plate_gap, 0]) _lid_plate_xform() children();
    else       translate([_box_width + plate_gap, 0, 0]) _lid_plate_xform() children();
}

// Ring turned 90 deg and tucked against the end of the pair.
module _pl_lip() {
    if (_pl_a) translate([_pl_a_x, 0, 0]) rotate([0, 0,  90]) children();
    else       translate([0, _pl_b_y, 0]) rotate([0, 0, -90]) children();
}

module plate_box()        { _pl_box() box_body(); }
module plate_lid()        { _lid_plate_xform() lid(); }
module plate_box_labels() { box_labels(); }
module plate_lid_labels() { _lid_plate_xform() lid_labels(); }
module plate_lip()        { stacking_lip_insert(); }

module plate_main()        { _pl_box() box_body();   _pl_lid() lid(); }
module plate_main_labels() { _pl_box() box_labels(); _pl_lid() lid_labels(); }
module plate_all()         { plate_main(); _pl_lip() stacking_lip_insert(); }
module plate_all_labels()  { plate_main_labels(); }   // the lip carries no labels

// Three boxes at nesting pitch; any red is an interference.
module nest_check() {
    for (i = [0 : 2]) translate([i * _nest_pitch, 0]) profile_outer_2d();
    color("red") for (i = [0 : 1]) intersection() {
        translate([ i      * _nest_pitch, 0]) profile_outer_2d();
        translate([(i + 1) * _nest_pitch, 0]) profile_outer_2d();
    }
}

module assembly_preview() {
    n_col = min(preview_cartridge_count, box_columns);
    n_row = min(preview_cartridge_count, box_rows);

    color("SaddleBrown", 0.9)   box_body();
    color("RoyalBlue")          side_labels(true);
    color("DarkSlateGray")      watermark_solid(true);

    if (n_col > 0 && n_row > 0)
        for (row = [0 : n_row - 1], col = [0 : n_col - 1])
            translate([pocket_x(col, row), pocket_y(row), box_bottom_thickness])
                rotate([180, 0, 0]) translate([0, 0, -_cart_col])
                    cartridge_silhouette();

    translate([_lid_travel, 0, 0]) {
        color("Peru", 0.7)  lid();
        color("RoyalBlue")  label_solid(cart_name(_CART), "lid_top", true);
        color("Peru", 0.85)
            translate([0, 0, _box_total_height - stacking_lip_tab_depth])
                stacking_lip_insert();
    }
}

// Scratch pad: uncomment one line at a time.
module test_bench() {
    // % profile_outer_2d(); profile_cavity_2d();
    // box_shell_monolithic();
    // lid_rails(0); lid_detents(0);
    // _bullet_shape(_bullet_r, _bullet_h, _nose, _seat_depth, true);
}

// ============================================================
//  DISPATCH
// ============================================================

if      (render_part == "assembly_preview")    assembly_preview();
else if (render_part == "box_body")            plate_box();
else if (render_part == "lid")                 plate_lid();
else if (render_part == "stacking_lip_insert") plate_lip();
else if (render_part == "box_labels")          plate_box_labels();
else if (render_part == "lid_labels")          plate_lid_labels();
else if (render_part == "plated_main")         plate_main();
else if (render_part == "plated_main_labels")  plate_main_labels();
else if (render_part == "plated_all")          plate_all();
else if (render_part == "plated_all_labels")   plate_all_labels();
else if (render_part == "nest_check")          nest_check();
else if (render_part == "test")                test_bench();
else assert(false, str("Unknown render_part: '", render_part, "'"));
