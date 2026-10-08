+ // ============================================================
//  cartridge_db.scad — cartridge dimension database
//  include<> (not use<>) so the parent script sees CARTRIDGE_DB.
//
//  All linear dimensions in mm, nominal CARTRIDGE (not chamber).
//  Sources: SAAMI Z299.3/.4, McGowen Barrel and Shooter's Reference
//  dimension tables, cross-checked against each other.
//  Shotshell sources: ANSI/SAAMI Z299.2-2019 (approved 2025-09-23),
//  cross-checked against The Ballistic Assistant SAAMI catalog and
//  Dave Cushman shotshell load tables.
//
//  headspace_type: rimless | rimmed | semi_rimmed | belted | rebated | rimfire
//  bullet_nose:    RN FP HP FMJ SP BT WC SWC
//
//  Field notes
//    rim_diameter    omit for rimless cases (script falls back to base).
//                    Belted cases: give the BELT diameter; only the
//                    diameter matters, it sets grid pitch.
//    shoulder_length omit — derived from diameters + angle.
//    shoulder_angle  half-angle from the case axis. Steeper = safer:
//                    it shortens the cone and widens the pocket.
//    neck_length     err short: too long pushes the narrow bore down
//                    into the shoulder and jams the case.
//    // ~            value from general reference, not the source tables.
//    // SAAMI Z299.2 verified  shotshell entries confirmed against the standard.
//    case_head_thickness is informational; no module reads it.
//
//  #9 preview fields (all optional — fall back to geometric estimates if undef):
//    extraction_groove_depth  radial groove depth in mm (rimless/rebated only)
//    extraction_groove_width  axial groove width in mm
//    extraction_groove_z      mm from case base; default ~2 mm
//    cannelure_z              mm from case base; pistol/rifle crimp groove
//    primer_diameter          mm; default = bullet_diameter * 0.45
//    primer_depth             mm; how deep the primer sits proud into pocket
//    case_color               "Brass" | "Silver" (nickel) | "Black" | undef=Brass
//    bullet_color             "Copper" | "Silver" | "Black" | undef=Copper
//
//  To add a cartridge: copy a line into CARTRIDGE_DB. No second step.
// ============================================================

function cartridge(
    // ── identity ──────────────────────────────────────────────
    name, headspace_type,
    // ── case body ─────────────────────────────────────────────
    base_diameter, case_length,
    case_head_thickness = 1.27, body_taper = 0,
    // ── rim / belt ────────────────────────────────────────────
    rim_diameter = undef, rim_thickness = undef,
    // ── shoulder / neck (bottleneck only) ─────────────────────
    shoulder_diameter = undef, shoulder_length = undef, shoulder_angle = undef,
    neck_diameter = undef, neck_length = undef,
    // ── bullet ────────────────────────────────────────────────
    bullet_diameter, bullet_nose_profile = "RN", col,
    // ── #9 detail-preview fields (all optional) ───────────────
    extraction_groove_depth = undef,
    extraction_groove_width = undef,
    extraction_groove_z     = undef,
    cannelure_z             = undef,
    primer_diameter         = undef,
    primer_depth            = 0.7,
    case_color              = undef,
    bullet_color            = undef
) = [
    // positional slots 0-15: identical layout to original — existing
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

// ── Core accessor indices (unchanged from original) ──────────────────────
_C_NAME = 0; _C_HEADSPACE_TYPE = 1; _C_BASE_DIAM = 2; _C_CASE_LEN = 3;
_C_HEAD_THICKNESS = 4; _C_BODY_TAPER = 5; _C_RIM_DIAM = 6; _C_RIM_THICKNESS = 7;
_C_SHOULDER_DIAM = 8; _C_SHOULDER_LEN = 9; _C_SHOULDER_ANGLE = 10;
_C_NECK_DIAM = 11; _C_NECK_LEN = 12; _C_BULLET_DIAM = 13;
_C_BULLET_NOSE = 14; _C_COL = 15;

// ── Detail-preview accessor indices (new, slots 16-23) ───────────────────
_C_EG_DEPTH  = 16;   // extraction_groove_depth
_C_EG_WIDTH  = 17;   // extraction_groove_width
_C_EG_Z      = 18;   // extraction_groove_z
_C_CANN_Z    = 19;   // cannelure_z
_C_PRIMER_D  = 20;   // primer_diameter
_C_PRIMER_DEP= 21;   // primer_depth
_C_CASE_COL  = 22;   // case_color
_C_BULL_COL  = 23;   // bullet_color

// ── Core accessors (unchanged) ───────────────────────────────────────────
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

// ── Detail-preview accessors (new) ───────────────────────────────────────
function cart_eg_depth(c)    = c[_C_EG_DEPTH];
function cart_eg_width(c)    = c[_C_EG_WIDTH];
function cart_eg_z(c)        = c[_C_EG_Z];
function cart_cannelure_z(c) = c[_C_CANN_Z];
function cart_primer_d(c)    = c[_C_PRIMER_D];
function cart_primer_dep(c)  = c[_C_PRIMER_DEP];
function cart_case_color(c)  = c[_C_CASE_COL];
function cart_bullet_color(c)= c[_C_BULL_COL];

// ── Derived helpers (unchanged) ───────────────────────────────────────────
function cart_is_bottleneck(c) = !is_undef(cart_neck_diameter(c));
function cart_is_rimmed(c)     = !is_undef(cart_rim_diameter(c));

// ── Fallback accessors for #9 (safe even when fields are undef) ───────────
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

function cart_get(search_name, db = CARTRIDGE_DB, i = 0) =
    i >= len(db)                     ? undef :
    db[i][_C_NAME][0] == search_name ? db[i] :
    cart_get(search_name, db, i + 1);

// ============================================================
//  MASTER DATABASE — cart_get() searches by name[0]
//  Order: .NNN names ASCII, then metric names by bore. Keep it.
// ============================================================

CARTRIDGE_DB = [

// ── .17 ─────────────────────────────────────────────────────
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

// ── .20 / .21 ───────────────────────────────────────────────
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

// ── .22 ─────────────────────────────────────────────────────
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

// ── .24 / .25 ───────────────────────────────────────────────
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

// ── .27 ─────────────────────────────────────────────────────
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

// ── .30 ─────────────────────────────────────────────────────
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

// ── .32 ─────────────────────────────────────────────────────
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

// ── .33 / .34 ───────────────────────────────────────────────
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

// ── .35 ─────────────────────────────────────────────────────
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

// ── .37 / .38 ───────────────────────────────────────────────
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

// ── .40 / .41 ───────────────────────────────────────────────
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

// ── .44 ─────────────────────────────────────────────────────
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

// ── .45 ─────────────────────────────────────────────────────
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

// ── .47 / .48 ───────────────────────────────────────────────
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

// ── .50 and up ──────────────────────────────────────────────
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

// ── metric ──────────────────────────────────────────────────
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

// ── shotshell ────────────────────────────────────────────────────────────
//
//  Source: ANSI/SAAMI Z299.2-2019 (approved 2025-09-23), cross-checked
//  against The Ballistic Assistant SAAMI Shotshell Catalog and Dave
//  Cushman shotshell load tables.
//
//  Dimensional conventions (different from metallic cartridges):
//    base_diameter  = SAAMI headspace dimension (brass head OD), NOT the
//                     plastic hull body tube diameter. The two differ by
//                     ~1-2 mm because the brass head is always wider.
//    rim_diameter   = head flange OD (SAAMI "Head Diameter").
//    rim_thickness  = rim recess depth, midpoint of SAAMI headspace range.
//    case_length    = col = FOLDED COAL (shell overall length with crimp
//                     folded; this is what governs pocket depth, not the
//                     nominal chamber length stamped on the hull).
//    bullet_diameter= nominal bore diameter (SAAMI smooth-bore standard).
//    body_taper     = 0: plastic hull body is dimensionally straight above
//                     the brass for pocket purposes.
//    case_head_thickness = 1.52 mm (standard for all plastic-hulled gauges);
//                     informational only, no module reads it.

cartridge(name = ["10 Gauge 3.5in", "10ga 3-1/2"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.8900" = 22.61 mm
    // OLD DB had 21.70 mm (hull body tube, not head) — corrected.
    base_diameter = 22.61, case_length = 78.99, case_head_thickness = 1.78,
    rim_diameter = 23.70, rim_thickness = 1.78,
    bullet_diameter = 19.69, bullet_nose_profile = "FP", col = 78.99),

cartridge(name = ["12 Gauge 2.75in", "12ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.8500" = 21.59 mm
    // OLD DB had 20.50 mm (hull body tube) — corrected.
    // bullet_diameter: SAAMI bore 0.725" = 18.42 mm (was 18.52 mm, within noise — kept)
    // col: folded COAL 2.405" = 61.09 mm — confirmed correct.
    base_diameter = 21.59, case_length = 61.09, case_head_thickness = 1.52,
    rim_diameter = 22.50, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 61.09),

cartridge(name = ["12 Gauge 3in", "12ga 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 20.50 -> 21.59 mm.
    // rim_diameter corrected 22.59 -> 22.50 mm (3" and 3.5" shared same flange
    //   diameter as 2.75"; prior DB had inconsistent value on 3" and 3.5").
    // col: folded COAL 2.655" = 67.44 mm — confirmed correct.
    base_diameter = 21.59, case_length = 67.44, case_head_thickness = 1.52,
    rim_diameter = 22.50, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 67.44),

cartridge(name = ["12 Gauge 3.5in", "12ga 3-1/2"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 20.50 -> 21.59 mm.
    // rim_diameter corrected 22.59 -> 22.50 mm.
    // col: folded COAL 3.155" = 80.14 mm — confirmed correct.
    base_diameter = 21.59, case_length = 80.14, case_head_thickness = 1.52,
    rim_diameter = 22.50, rim_thickness = 1.68,
    bullet_diameter = 18.42, bullet_nose_profile = "FP", col = 80.14),

cartridge(name = ["16 Gauge 2.75in", "16ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.7850" = 19.94 mm
    // OLD DB had 20.80 mm — that is the RIM diameter, not the base. Corrected.
    // rim_diameter: SAAMI head diameter 0.819" = 20.80 mm
    // OLD DB had 22.80 mm — was significantly overstated. Corrected.
    // bullet_diameter: SAAMI bore 0.665" = 16.89 mm (was 16.82 mm — corrected)
    base_diameter = 19.94, case_length = 61.98, case_head_thickness = 1.52,
    rim_diameter = 20.80, rim_thickness = 1.57,
    bullet_diameter = 16.89, bullet_nose_profile = "FP", col = 61.98),

cartridge(name = ["20 Gauge 2.75in", "20ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.7300" = 18.54 mm
    // OLD DB had 17.46 mm (hull body tube) — corrected.
    // col: folded COAL 2.445" = 62.10 mm — confirmed correct.
    base_diameter = 18.54, case_length = 62.10, case_head_thickness = 1.52,
    rim_diameter = 19.46, rim_thickness = 1.47,
    bullet_diameter = 15.62, bullet_nose_profile = "FP", col = 62.10),

cartridge(name = ["20 Gauge 3in", "20ga 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 17.46 -> 18.54 mm.
    // col: folded COAL 2.695" = 68.45 mm — confirmed correct.
    base_diameter = 18.54, case_length = 68.45, case_head_thickness = 1.52,
    rim_diameter = 19.46, rim_thickness = 1.47,
    bullet_diameter = 15.62, bullet_nose_profile = "FP", col = 68.45),

cartridge(name = ["28 Gauge 2.75in", "28ga 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.6550" = 16.64 mm
    // OLD DB had 15.45 mm (hull body tube) — corrected.
    // bullet_diameter: SAAMI bore 0.545" = 13.84 mm (was 13.97 mm — corrected)
    // col: folded COAL 2.500" = 63.50 mm — confirmed correct.
    base_diameter = 16.64, case_length = 63.50, case_head_thickness = 1.52,
    rim_diameter = 17.45, rim_thickness = 1.55,
    bullet_diameter = 13.84, bullet_nose_profile = "FP", col = 63.50),

cartridge(name = [".410 Bore 2.75in", ".410 2-3/4"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter: SAAMI headspace dim 0.5050" = 12.83 mm
    // OLD DB had 11.59 mm (hull body tube) — corrected.
    // col: folded COAL 2.360" = 59.94 mm — confirmed correct.
    base_diameter = 12.83, case_length = 59.94, case_head_thickness = 1.52,
    rim_diameter = 13.59, rim_thickness = 1.52,
    bullet_diameter = 10.41, bullet_nose_profile = "FP", col = 59.94),

cartridge(name = [".410 Bore 3in", ".410 3"], headspace_type = "rimmed",
    // SAAMI Z299.2 verified
    // base_diameter corrected 11.59 -> 12.83 mm.
    // col: folded COAL 2.840" = 72.14 mm — confirmed correct.
    base_diameter = 12.83, case_length = 72.14, case_head_thickness = 1.52,
    rim_diameter = 13.59, rim_thickness = 1.52,
    bullet_diameter = 10.41, bullet_nose_profile = "FP", col = 72.14),


// ── Add new entries above this line ──
];
