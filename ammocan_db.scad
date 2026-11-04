// ============================================================
//  ammocan_db.scad — ammunition can interior dimension database
//  include<> this file; the parent script sees AMMOCAN_DB and
//  the ammocan() constructor / accessor functions.
//
//  All linear dimensions in mm, INTERIOR usable envelope
//  (wall thickness, gasket lip and weld radii already removed).
//  Sources: ANSI/MIL-spec surplus data, pdmeasurements.com,
//  ammoman.com, manufacturer specs, and physical caliper measurements.
//
//  Standard Measurement Nomenclature (Trapezoidal / Drafted Cans):
//    bottom_length          Floor length from wall to wall along long axis (X)
//    bottom_width           Floor width from wall to wall along short axis (Y)
//    top_length             Top lip/rim length from wall to wall along long axis (X)
//    top_width              Top lip/rim width from wall to wall along short axis (Y)
//    height_wall_length_end Slant height (hypotenuse) measured along the inside
//                           face of the length end wall from floor to rim lip
//    height_wall_width_side Slant height (hypotenuse) measured along the inside
//                           face of the width side wall from floor to rim lip
//    height                 True vertical interior height (perpendicular floor to rim).
//                           If omitted, calculated automatically from slant heights:
//                             hx = sqrt(H_end^2 - ((top_len - bot_len)/2)^2)
//                             hy = sqrt(H_side^2 - ((top_wid - bot_wid)/2)^2)
//                             height = (hx + hy) / 2
//    draft_angle_x          Wall draft angle (deg) on length end walls: atan(delta_x / (2*H))
//    draft_angle_y          Wall draft angle (deg) on width side walls: atan(delta_y / (2*H))
//    wall                   Nominal steel/plastic wall thickness, mm (mockup only)
//    hinge_edge             Lid hinge edge: "short_back" (-X edge) or "long_back" (-Y edge)
//    notes                  Source / SKU / confidence annotation
//
//  Legacy parameter aliases (fully supported for backward compatibility):
//    interior_x, interior_y, interior_z, trapezoid_x_top, trapezoid_y_top,
//    height_wall_length_side (= height_wall_length_end)
//
//  To add a can: copy any trapezoidal ammocan() call below as a template.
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

// ── Accessor indices ─────────────────────────────────────────
_AC_NAME    = 0;
_AC_IX      = 1;
_AC_IY      = 2;
_AC_IZ      = 3;
_AC_TRAP_X  = 4;   // trapezoid top width along X; undef = rectangular
_AC_TRAP_Y  = 5;   // trapezoid top width along Y; undef = rectangular
_AC_WALL    = 6;
_AC_HINGE   = 7;   // "short_back", "long_back"
_AC_NOTES   = 8;

// ── Accessor functions ────────────────────────────────────────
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

// ── Orientation helpers ───────────────────────────────────────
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

function _has_str(needle, haystack, idx = 0) =
    idx >= len(haystack) ? false :
    (haystack[idx] == needle ? true : _has_str(needle, haystack, idx + 1));

// Database lookup by name[0] or any alias in name vector.
function ammocan_get(search_name, db = AMMOCAN_DB, i = 0) =
    i >= len(db) ? undef :
    (db[i][_AC_NAME][0] == search_name || _has_str(search_name, db[i][_AC_NAME])) ? db[i] :
    ammocan_get(search_name, db, i + 1);

// ============================================================
//  MASTER DATABASE
//  Sorted: steel military cans in size order, then plastic/civilian.
// ============================================================

AMMOCAN_DB = [

// ── Steel military (US MIL-SPEC) ────────────────────────────
//
//  Interior dimensions verified against:
//    pdmeasurements.com (6286d0) and ammoman.com (25dec2).
//  All values rounded to nearest mm from inch originals.

ammocan(
    name  = [".30 Cal (M19A1)", "M19A1", "30 Cal"],
    // Interior 10" x 3.5" x 6.5" — pdmeasurements, ammoman
    interior_x = 254, interior_y = 89, interior_z = 165,
    wall  = 1.5,
    hinge_edge = "short_back",
    notes = "MILSPEC M19A1; pdmeasurements+ammoman verified"
),

ammocan(
    name  = [".50 Cal (M2A1)", "M2A1", "50 Cal"],
    // Interior 11" x 5.5" x 7.0" — pdmeasurements, ammoman
    interior_x = 279, interior_y = 140, interior_z = 178,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M2A1; pdmeasurements+ammoman verified"
),

ammocan(
    name  = [".50 Cal Tall (M2A2)", "M2A2", "50 Cal Tall"],
    // Interior 11" x 5.5" x 7.5" — 0.5" taller than M2A1
    interior_x = 279, interior_y = 140, interior_z = 190,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M2A2; ~0.5\" taller than M2A1"
),

ammocan(
    name  = ["Fat 50 (PA-108)", "PA-108", "Fat 50", "SAW Can"],
    // Interior 11.75" x 6.75" x 8.25" — pdmeasurements
    interior_x = 298, interior_y = 171, interior_z = 210,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC PA-108; pdmeasurements verified"
),

ammocan(
    name  = ["40mm (M116A2)", "M116A2", "40mm"],
    // Interior 17.25" x 5.5" x 9.5" — pdmeasurements, ammoman
    interior_x = 438, interior_y = 140, interior_z = 241,
    wall  = 2.0,
    hinge_edge = "short_back",
    notes = "MILSPEC M116A2; pdmeasurements+ammoman verified"
),

ammocan(
    name  = ["20mm (M548)", "M548", "20mm"],
    // Interior 17.25" x 7.5" x 14.0" — pdmeasurements, ammoman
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

// ── Plastic / civilian (with trapezoidal taper specifications) ────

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

// ── Add new entries above this line ──
];
