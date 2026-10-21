#!/usr/bin/env python3
"""
find_convenient_fits.py — Search for conveniently rounded ammo box configurations
in military and commercial ammo cans with high packing efficiency.

Identifies configurations holding convenient round counts (e.g. 20, 25, 50, 100, 150, 200, 250)
that achieve near-optimal packing efficiency compared to the global ideal capacity.
"""

import sys
import os
import math
import json
import argparse
from pathlib import Path

# ============================================================
#  Default Box Engineering Parameters (from ammo_box.scad)
# ============================================================
DEFAULT_PARAMS = {
    "box_outer_side_wall_thickness": 3.2,
    "box_outer_end_wall_thickness": 1.6,
    "box_bottom_thickness": 2.0,
    "lid_panel_thickness": 1.6,
    "percent_cartridge_exposed": 33.0,
    "layer_height": 0.2,
    "first_layer_height": 0.2,
    "box_inner_wall_thickness": 0.1,
    "cavity_side_clearance": 0.3,
    "cartridge_hole_clearance": 0.14,
    "rim_counterbore_clearance": 0.14,
    "cartridge_headroom": 0.5,
    "box_cavity_overhead_clearance": 0.5,
    "nest_clearance": 0.3,
    "container_gap": 1.0,
    "container_pack_remainder": True,
}

TARGET_ROUND_COUNTS_DEFAULT = [20, 25, 30, 40, 50, 100, 150, 200, 250]


def snap(z, lh=0.2, flh=0.2):
    """Snap vertical coordinate to integer slicer layer boundaries."""
    if lh <= 0:
        return z
    return flh + math.ceil((z - flh) / lh - 1e-6) * lh


# ============================================================
#  Database Parsing
# ============================================================

def load_databases():
    """Extract full cartridge and ammo can databases from SCAD includes."""
    import subprocess
    scad_code = """
    include <cartridge_db.scad>
    include <ammocan_db.scad>

    for (c = CARTRIDGE_DB) {
        echo(str("CART|", cart_name(c)[0], "|", cart_base_diameter(c), "|", cart_case_length(c), "|", cart_rim_diameter(c), "|", cart_rim_thickness(c), "|", cart_bullet_diameter(c), "|", cart_col(c), "|", cart_is_rimmed(c)));
    }

    for (ac = AMMOCAN_DB) {
        echo(str("CAN|", can_name(ac)[0], "|", can_interior_x(ac), "|", can_interior_y(ac), "|", can_interior_z(ac), "|", is_undef(can_trap_x_top(ac)) ? 0 : can_trap_x_top(ac), "|", is_undef(can_trap_y_top(ac)) ? 0 : can_trap_y_top(ac), "|", can_wall(ac), "|", can_hinge_edge(ac)));
    }
    cube(1);
    """
    tmp_file = "temp_dump_db.scad"
    with open(tmp_file, "w") as f:
        f.write(scad_code)

    wine_bin = "/usr/bin/wine"
    scad_bin = "/opt/openscad-nightly/openscad.com"
    cmd = [wine_bin, scad_bin, "-o", "/tmp/temp_dump.stl", tmp_file] if os.path.exists(wine_bin) and os.path.exists(scad_bin) else ["openscad", "-o", "/tmp/temp_dump.stl", tmp_file]

    env = os.environ.copy()
    env["WINEDEBUG"] = "-all"
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env=env)

    try:
        if os.path.exists(tmp_file): os.remove(tmp_file)
        if os.path.exists("/tmp/temp_dump.stl"): os.remove("/tmp/temp_dump.stl")
    except Exception:
        pass

    cartridges = {}
    ammocans = {}

    def safe_float(val, default=0.0):
        try:
            if val is None or val == "" or str(val).lower() == "undef":
                return default
            return float(val)
        except Exception:
            return default

    for line in (proc.stdout + "\n" + proc.stderr).splitlines():
        if "CART|" in line:
            parts = line.split("CART|")[1].strip().strip('"').split("|")
            name = parts[0]
            base_d = safe_float(parts[1])
            rim_d = safe_float(parts[3], default=base_d)
            if rim_d <= 0:
                rim_d = base_d
            cartridges[name] = {
                "name": name,
                "base_d": base_d,
                "case_l": safe_float(parts[2]),
                "rim_d": rim_d,
                "rim_t": safe_float(parts[4]),
                "bullet_d": safe_float(parts[5]),
                "col": safe_float(parts[6]),
                "is_rimmed": parts[7].lower() == "true",
            }
        elif "CAN|" in line:
            parts = line.split("CAN|")[1].strip().strip('"').split("|")
            name = parts[0]
            ammocans[name] = {
                "name": name,
                "ix": safe_float(parts[1]),
                "iy": safe_float(parts[2]),
                "iz": safe_float(parts[3]),
                "tx": safe_float(parts[4]),
                "ty": safe_float(parts[5]),
                "wall": safe_float(parts[6], default=2.0),
                "hinge": parts[7],
            }

    return cartridges, ammocans


# ============================================================
#  Box Geometry Math
# ============================================================

def compute_box_geometry(cart, rows, cols, pattern="hex", params=DEFAULT_PARAMS):
    """Calculate exact outer dimensions of an ammo box."""
    hole_r = cart["base_d"] / 2.0 + params["cartridge_hole_clearance"]
    rim_r = (cart["rim_d"] / 2.0 + params["rim_counterbore_clearance"]) if cart["is_rimmed"] else hole_r
    governing_r = max(hole_r, rim_r)

    wall_side = params["box_outer_side_wall_thickness"]
    wall_end = params["box_outer_end_wall_thickness"]
    cav_clr = params["cavity_side_clearance"]

    cell_insc_r = governing_r + params["box_inner_wall_thickness"] / 2.0
    cell_circ_r = cell_insc_r / math.cos(math.radians(30))

    halo_x = governing_r + cav_clr + wall_end
    halo_y = governing_r + cav_clr + wall_side

    # Vertical height stack
    cart_col = cart["col"]
    rim_t = cart["rim_t"] if cart["is_rimmed"] else 0.0
    rim_z = params["box_bottom_thickness"] + cart_col + rim_t + params["cartridge_hole_clearance"]
    ceiling_z = snap(rim_z + params["cartridge_headroom"] + params["box_cavity_overhead_clearance"],
                     params["layer_height"], params["first_layer_height"])
    box_total_height = ceiling_z + params["lid_panel_thickness"]

    # Footprint dimensions
    if pattern == "square":
        col_pitch_x = 2.0 * cell_insc_r
        row_pitch_y = 2.0 * cell_insc_r
        stag = 0.0
        nest_depth = 0.0
    else:  # hex
        col_pitch_x = 2.0 * cell_insc_r
        row_pitch_y = 1.5 * cell_circ_r
        stag = (col_pitch_x / 2.0) if rows >= 2 else 0.0

        def nest_limit(dy):
            val = max(0.0, 4.0 * halo_x * halo_x - dy * dy)
            return 2.0 * halo_x - math.sqrt(val)

        nest_depth = max(0.0, min(col_pitch_x / 2.0, nest_limit(row_pitch_y), nest_limit(2.0 * row_pitch_y)) - params["nest_clearance"])

    bw = (cols - 1) * col_pitch_x + stag + 2.0 * halo_x
    bd = (rows - 1) * row_pitch_y + 2.0 * halo_y

    return {
        "bw": bw,
        "bd": bd,
        "height": box_total_height,
        "nest_depth": nest_depth,
        "governing_r": governing_r,
    }


# ============================================================
#  Ammo Can Packing Evaluator
# ============================================================

def evaluate_box_in_can(geom, can, params=DEFAULT_PARAMS):
    """
    Evaluates fitment of box across all 3 orientations in the ammo can.
    Returns best (total_boxes, levels, orientation_name, boxes_per_layer).
    """
    bw = geom["bw"]
    bd = geom["bd"]
    box_h = geom["height"]
    nd = geom["nest_depth"]
    gap = params["container_gap"]
    pack_rem = params["container_pack_remainder"]

    ix, iy, iz = can["ix"], can["iy"], can["iz"]
    tx, ty = can["tx"], can["ty"]

    best_total_boxes = 0
    best_info = None

    orientations = [
        (0, ix, iy, iz, "Upright"),
        (1, ix, iz, iy, "On Side"),
        (2, iy, iz, ix, "On End"),
    ]

    for o_idx, Ox, Oy, Oz, o_name in orientations:
        if Oz <= 0:
            levels = 1
        else:
            Lz = Oz - gap
            levels = math.floor(Lz / box_h)

        if levels < 1:
            continue

        def pk_n(L, first, pitch):
            if L < first - 1e-6 or pitch <= 0:
                return 0
            return 1 + math.floor((L - first + 1e-6) / pitch)

        def pack_layer(Lx, Ly):
            # Rotation 0: width along X, depth along Y
            px0 = bw - nd + gap
            py0 = bd + gap
            nx0 = pk_n(Lx, bw, px0)
            ny0 = pk_n(Ly, bd, py0)
            cnt0 = nx0 * ny0

            # Rotation 90: depth along X, width along Y
            px90 = bd + gap
            py90 = bw - nd + gap
            nx90 = pk_n(Lx, bd, px90)
            ny90 = pk_n(Ly, bw, py90)
            cnt90 = nx90 * ny90

            rot = 90 if cnt90 > cnt0 else 0
            main_cnt = max(cnt0, cnt90)
            rem_cnt = 0

            if pack_rem and main_cnt > 0:
                if rot == 0:
                    ux = bw + (nx0 - 1) * px0
                    uy = bd + (ny0 - 1) * py0
                    rem_x = Lx - (ux + gap)
                    rem_y = Ly - (uy + gap)
                    rc_x = pk_n(rem_x, bd, px90) * pk_n(Ly, bw, py90) if rem_x >= bd else 0
                    rc_y = pk_n(Lx, bd, px90) * pk_n(rem_y, bw, py90) if rem_y >= bw else 0
                    rem_cnt = max(rc_x, rc_y)
                else:  # rot == 90
                    ux = bd + (nx90 - 1) * px90
                    uy = bw + (ny90 - 1) * py90
                    rem_x = Lx - (ux + gap)
                    rem_y = Ly - (uy + gap)
                    rc_x = pk_n(rem_x, bw, px0) * pk_n(Ly, bd, py0) if rem_x >= bw else 0
                    rc_y = pk_n(Lx, bw, px0) * pk_n(rem_y, bd, py0) if rem_y >= bd else 0
                    rem_cnt = max(rc_x, rc_y)

            return main_cnt + rem_cnt

        is_trap = (o_idx == 0 and (tx > ix or ty > iy) and iz > 0)
        tot_boxes = 0

        for k in range(levels):
            if is_trap:
                z_k = k * box_h
                Lx_k = ix + (tx - ix) * min(1.0, z_k / iz) - 2.0 * gap
                Ly_k = iy + (ty - iy) * min(1.0, z_k / iz) - 2.0 * gap
                tot_boxes += pack_layer(Lx_k, Ly_k)
            else:
                Lx = Ox - 2.0 * gap
                Ly = Oy - 2.0 * gap
                tot_boxes += pack_layer(Lx, Ly)

        if tot_boxes > best_total_boxes:
            best_total_boxes = tot_boxes
            best_info = {
                "total_boxes": tot_boxes,
                "levels": levels,
                "orientation": o_name,
                "orient_idx": o_idx,
            }

    return best_info


# ============================================================
#  Search Optimization Engine
# ============================================================

def get_candidate_geometries(cart, bed_limit=260.0, max_box_rounds=300):
    """Precompute all candidate box geometries for a cartridge once."""
    candidates = []
    for pattern in ["hex", "square"]:
        for rows in range(2, 22):
            for cols in range(2, 26):
                rounds_per_box = rows * cols
                if rounds_per_box > max_box_rounds:
                    continue
                geom = compute_box_geometry(cart, rows, cols, pattern)
                if geom["bw"] > bed_limit or geom["bd"] > bed_limit:
                    continue
                candidates.append((rows, cols, pattern, rounds_per_box, geom))
    return candidates


def find_ideal_capacity_fast(can, candidates):
    """Find maximum rounds in can using precomputed candidate geometries."""
    best_rounds = 0
    best_config = None

    for rows, cols, pattern, rounds_per_box, geom in candidates:
        fit = evaluate_box_in_can(geom, can)
        if fit and fit["total_boxes"] > 0:
            tot_rds = fit["total_boxes"] * rounds_per_box
            if tot_rds > best_rounds:
                best_rounds = tot_rds
                best_config = {
                    "rows": rows,
                    "cols": cols,
                    "pattern": pattern,
                    "rounds_per_box": rounds_per_box,
                    "total_rounds": tot_rds,
                    "fit": fit,
                    "geom": geom,
                }

    return best_rounds, best_config


def search_convenient_fits(cartridges, ammocans, target_counts=None, min_efficiency=75.0, bed_limit=260.0):
    """
    Search all cartridge + can pairs for convenient box counts meeting the efficiency threshold.
    """
    if target_counts is None:
        target_counts = TARGET_ROUND_COUNTS_DEFAULT

    results = []

    # Filter out secondary/test containers
    filtered_cans = {
        k: v for k, v in ammocans.items()
        if "on its side" not in k.lower() and "custom" not in k.lower() and v["iz"] > 0
    }

    print(f"Searching across {len(cartridges)} cartridges and {len(filtered_cans)} ammo cans...")

    for cart_idx, (cart_name, cart) in enumerate(sorted(cartridges.items()), 1):
        candidates = get_candidate_geometries(cart, bed_limit=bed_limit)
        if not candidates:
            continue

        # Precompute target-count candidate subsets
        target_subsets = {}
        for target_n in target_counts:
            target_subsets[target_n] = [
                c for c in candidates if c[3] == target_n
            ]

        for can_name, can in sorted(filtered_cans.items()):
            ideal_rounds, ideal_cfg = find_ideal_capacity_fast(can, candidates)
            if ideal_rounds <= 0:
                continue

            for target_n, sub_cands in target_subsets.items():
                if not sub_cands:
                    continue

                best_target_match = None
                best_target_rounds = 0

                for cols, rows, pattern, rounds_per_box, geom in sub_cands:
                    fit = evaluate_box_in_can(geom, can)
                    if fit and fit["total_boxes"] > 0:
                        tot_rds = fit["total_boxes"] * target_n
                        if tot_rds > best_target_rounds:
                            best_target_rounds = tot_rds
                            best_target_match = {
                                "cols": cols,
                                "rows": rows,
                                "pattern": pattern,
                                "fit": fit,
                                "geom": geom,
                                "total_rounds": tot_rds,
                            }

                if best_target_match and best_target_rounds > 0:
                    efficiency = (best_target_rounds / ideal_rounds) * 100.0
                    if efficiency >= min_efficiency:
                        results.append({
                            "cartridge": cart_name,
                            "can": can_name,
                            "rounds_per_box": target_n,
                            "cols": best_target_match["cols"],
                            "rows": best_target_match["rows"],
                            "pattern": best_target_match["pattern"],
                            "total_rounds": best_target_rounds,
                            "ideal_rounds": ideal_rounds,
                            "efficiency": round(efficiency, 1),
                            "boxes": best_target_match["fit"]["total_boxes"],
                            "levels": best_target_match["fit"]["levels"],
                            "orientation": best_target_match["fit"]["orientation"],
                            "bw": round(best_target_match["geom"]["bw"], 1),
                            "bd": round(best_target_match["geom"]["bd"], 1),
                            "height": round(best_target_match["geom"]["height"], 1),
                        })

    # Sort from highest efficiency (100.0%) to lowest
    results.sort(key=lambda r: (r["efficiency"], r["total_rounds"]), reverse=True)
    return results


# ============================================================
#  Preset Formatting & Main Entrypoint
# ============================================================

def format_preset_dict(res):
    """Format single result into ammo_box.json preset entry."""
    title = f"{res['cartridge']} {res['rounds_per_box']}rd {res['pattern'].capitalize()} ({res['can']})"
    entry = {
        "selected_cartridge_name": res["cartridge"],
        "packing_pattern": res["pattern"],
        "box_rows": str(res["rows"]),
        "box_columns": str(res["cols"]),
        "container_preset": res["can"],
        "container_check": "true",
        "container_preview": "true",
        "container_orientation": "0" if res["orientation"] == "Upright" else ("1" if res["orientation"] == "On Side" else "2"),
        "render_part": "assembly_preview",
        "box_outer_side_wall_thickness": "3.2",
        "box_outer_end_wall_thickness": "1.6",
    }
    return title, entry


def main():
    parser = argparse.ArgumentParser(
        description="Search for convenient rounded ammo box fitment configurations across ammo cans."
    )
    parser.add_argument("-c", "--cartridge", nargs="+", help="Filter by cartridge name(s).")
    parser.add_argument("--can", nargs="+", help="Filter by ammo can name(s).")
    parser.add_argument("-r", "--round-counts", nargs="+", type=int, default=TARGET_ROUND_COUNTS_DEFAULT,
                        help=f"Target convenient round counts per box (default: {TARGET_ROUND_COUNTS_DEFAULT}).")
    parser.add_argument("-e", "--min-efficiency", type=float, default=85.0,
                        help="Minimum packing efficiency percentage vs ideal capacity (default: 85.0).")
    parser.add_argument("--bed-size", type=float, default=250.0,
                        help="Maximum build plate dimension in mm (default: 250.0).")
    parser.add_argument("--top", type=int, default=50,
                        help="Limit markdown table display to top N results (default: 50).")
    parser.add_argument("-o", "--output-json", default="convenient_presets.json",
                        help="Output JSON file for generated presets (default: convenient_presets.json).")
    parser.add_argument("--update-presets", action="store_true",
                        help="Merge generated presets directly into ammo_box.json.")

    args = parser.parse_args()

    print("Loading cartridge and ammo can databases via OpenSCAD...")
    cartridges, ammocans = load_databases()
    print(f"Loaded {len(cartridges)} cartridges and {len(ammocans)} ammo cans.")

    if args.cartridge:
        cartridges = {k: v for k, v in cartridges.items() if any(c.lower() in k.lower() for c in args.cartridge)}
    if args.can:
        ammocans = {k: v for k, v in ammocans.items() if any(c.lower() in k.lower() for c in args.can)}

    if not cartridges or not ammocans:
        print("Error: No matching cartridges or cans found.")
        sys.exit(1)

    results = search_convenient_fits(
        cartridges,
        ammocans,
        target_counts=args.round_counts,
        min_efficiency=args.min_efficiency,
        bed_limit=args.bed_size
    )

    print(f"\nFound {len(results)} configurations meeting >= {args.min_efficiency}% efficiency!\n")

    # Display Markdown Table
    print(f"| Rank | Cartridge | Rounds/Box | Layout | Ammo Can | Orientation | Total Rds | Ideal Rds | Efficiency | Dimensions (WxDxH) |")
    print(f"| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |")

    preset_dict = {}
    for idx, r in enumerate(results[:args.top], 1):
        layout = f"{r['rows']}rx{r['cols']}c {r['pattern']}"
        dims = f"{r['bw']}x{r['bd']}x{r['height']} mm"
        print(f"| {idx:3d} | {r['cartridge']} | {r['rounds_per_box']} rds | {layout} | {r['can']} | {r['orientation']} | {r['total_rounds']} | {r['ideal_rounds']} | **{r['efficiency']}%** | {dims} |")

        p_name, p_entry = format_preset_dict(r)
        preset_dict[p_name] = p_entry

    # Save to JSON
    with open(args.output_json, "w", encoding="utf-8") as f:
        json.dump({"parameterSets": preset_dict}, f, indent=4)
    print(f"\nSaved {len(preset_dict)} presets to {args.output_json}")

    if args.update_presets:
        preset_file = Path("ammo_box.json")
        if preset_file.is_file():
            with open(preset_file, "r", encoding="utf-8") as f:
                existing = json.load(f)
            existing.setdefault("parameterSets", {}).update(preset_dict)
            with open(preset_file, "w", encoding="utf-8") as f:
                json.dump(existing, f, indent=4)
            print(f"Merged {len(preset_dict)} presets into {preset_file}!")


if __name__ == "__main__":
    main()
