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
//  Field notes
//    interior_x       longest interior dimension (run axis at floor)
//    interior_y       shorter interior dimension (cross axis at floor)
//    interior_z       interior height; 0 means "no defined height /
//                     open-top tray" — packing treats it as single-layer.
//    trapezoid_x_top  if > interior_x, the can tapers wider towards the
//                     top along X. Leave undef (or 0) for rectangular cans.
//    trapezoid_y_top  if > interior_y, the can tapers wider towards the
//                     top along Y. Leave undef (or 0) for rectangular cans.
//    wall             nominal steel/plastic wall thickness, mm (mockup only)
//    hinge_edge       where the lid hinges: "short_back" (-X edge) or
//                     "long_back" (-Y edge) or "none".
//    notes            source / confidence annotation
//
//  To add a can: copy an ammocan() call into AMMOCAN_DB. No other step.
//  To use a can in ammo_box.scad: set container_preset to the can's name[0].
// ============================================================

function ammocan(
    name,
    interior_x, interior_y, interior_z = 0,
    trapezoid_x_top = undef, trapezoid_y_top = undef,
    wall = 2.0,
    hinge_edge = "short_back",
    notes = ""
) = [
    name,
    interior_x, interior_y, interior_z,
    trapezoid_x_top, trapezoid_y_top,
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
    name  = ["Plastic 50 Cal", "MTM 50 Cal", "MTM AC50C"],
    // Slightly less interior at floor than steel M2A1 due to thicker plastic walls & draft
    interior_x = 270, interior_y = 130, interior_z = 168,
    trapezoid_x_top = 285, trapezoid_y_top = 142,
    wall  = 3.5,
    hinge_edge = "short_back",
    notes = "MTM/Plano style plastic 50 cal; tapers wider towards top"
),

ammocan(
    name  = ["Sportsman Dry Box", "Plano 1312"],
    // Common Plano/MTM sportsman box; hinges along the long back side
    interior_x = 330, interior_y = 165, interior_z = 140,
    trapezoid_x_top = 348, trapezoid_y_top = 180,
    wall  = 3.5,
    hinge_edge = "long_back",
    notes = "Plano 1312 style dry box; long-side hinge; tapers wider at top"
),

ammocan(
    name  = ["HF Plastic 30 Cal", "Harbor Freight 30 Cal"],
    // Harbor Freight item #63135: 80x225 floor, 92x235 top, 150h
    interior_x = 225, interior_y = 80, interior_z = 150,
    trapezoid_x_top = 235, trapezoid_y_top = 92,
    wall  = 3.5,
    hinge_edge = "short_back",
    notes = "Harbor Freight #63135 30 Cal plastic; floor 225x80, top 235x92"
),

ammocan(
    name  = ["HF Plastic 30 Cal (on its side)", "Harbor Freight 30 Cal Side"],
    // Same box resting on its side
    interior_x = 225, interior_y = 150, interior_z = 80,
    trapezoid_x_top = 235, trapezoid_y_top = 150,
    wall  = 3.5,
    hinge_edge = "short_back",
    notes = "Harbor Freight #63135 rotated onto side"
),

ammocan(
    name  = ["HF Plastic 50 Cal", "Harbor Freight 50 Cal"],
    // Harbor Freight item #63136: floor 275x130, top 295x145, height 180
    interior_x = 275, interior_y = 130, interior_z = 180,
    trapezoid_x_top = 295, trapezoid_y_top = 145,
    wall  = 3.5,
    hinge_edge = "short_back",
    notes = "Harbor Freight #63136 50 Cal plastic can"
)

// ── Add new entries above this line ──
];
