#!/usr/bin/env python3
"""
export_ammoboxes.py — Batch export printable parts for ammo_box.scad

Cross-platform Python replacement for export-ammoboxes.ps1.
Supports native OpenSCAD as well as Wine + OpenSCAD Nightly (with --backend Manifold)
for ultra-fast multi-threaded rendering.

Usage examples:
    ./export_ammoboxes.py -c "9x19mm" -a 10x10
    ./export_ammoboxes.py -c "9x19mm" ".45 ACP" -a 8x10 10x12 -j 6
    ./export_ammoboxes.py -c "5.56x45mm" -a 6x10 -p hex -D percent_cartridge_exposed=40 --strict
    ./export_ammoboxes.py --preset "9mm Luger 100rd Hex (.50 Cal M2A1)"
"""

import os
import sys
import re
import json
import time
import math
import shutil
import argparse
import subprocess
import concurrent.futures
from pathlib import Path

# ============================================================
#  Part Table Definitions
# ============================================================

ALL_PARTS = [
    # Intuitive nomenclature (Item 1.a)
    {"key": "lid_pip",                 "render": "lid_pip",                 "box_back": False, "lid_back": False},
    {"key": "lid_with_backing",        "render": "lid_with_backing",        "box_back": False, "lid_back": True},
    {"key": "lid_no_backing",          "render": "lid_no_backing",          "box_back": False, "lid_back": False},
    {"key": "lid_labels",              "render": "lid_labels",              "box_back": False, "lid_back": False},
    {"key": "lid_backing",             "render": "lid_backing",             "box_back": False, "lid_back": True},
    {"key": "latches_multimaterial",   "render": "latches_multimaterial",   "box_back": False, "lid_back": False},
    {"key": "latches_plated",          "render": "latches_plated",          "box_back": False, "lid_back": False},
    {"key": "box_with_backing",        "render": "box_with_backing",        "box_back": True,  "lid_back": False},
    {"key": "box_no_backing",          "render": "box_no_backing",          "box_back": False, "lid_back": False},
    {"key": "box_labels",              "render": "box_labels",              "box_back": False, "lid_back": False},
    {"key": "box_backing",             "render": "box_backing",             "box_back": True,  "lid_back": False},
    {"key": "stacking_lip",            "render": "stacking_lip",            "box_back": False, "lid_back": False},
    {"key": "tri_can_preview",         "render": "tri_can_preview",         "box_back": False, "lid_back": False},
    {"key": "lapping_cartridge",       "render": "lapping_cartridge",       "box_back": False, "lid_back": False},

    # Legacy aliases (fully preserved for workflow compatibility)
    {"key": "box",                     "render": "box",                     "box_back": False, "lid_back": False},
    {"key": "box_backed",              "render": "box_backed",              "box_back": True,  "lid_back": False},
    {"key": "box_body",                "render": "box",                     "box_back": False, "lid_back": False},
    {"key": "lid",                     "render": "lid",                     "box_back": False, "lid_back": False},
    {"key": "lid_backed",              "render": "lid_backed",              "box_back": False, "lid_back": True},
    {"key": "lid_only",                "render": "lid_only",                "box_back": False, "lid_back": False},
    {"key": "lid_only_backed",         "render": "lid_only_backed",         "box_back": False, "lid_back": True},
    {"key": "lid_with_latches",        "render": "lid",                     "box_back": False, "lid_back": False},
    {"key": "lid_without_latches",     "render": "lid_only",                "box_back": False, "lid_back": False},
    {"key": "latches_only",            "render": "latches_only",            "box_back": False, "lid_back": False},
    {"key": "latches_in_lid_position", "render": "latches_in_lid_position", "box_back": False, "lid_back": False},
    {"key": "locking_latch",           "render": "latches_only",            "box_back": False, "lid_back": False},
    {"key": "lip",                     "render": "lip",                     "box_back": False, "lid_back": False},
    {"key": "plated_main",             "render": "plated_main",             "box_back": False, "lid_back": False},
    {"key": "plated_all",              "render": "plated_all",              "box_back": False, "lid_back": False},
]

DEFAULT_PARTS = [
    "box_no_backing", "box_with_backing", "box_labels", "box_backing",
    "lid_pip", "lid_no_backing", "lid_with_backing", "lid_labels", "lid_backing",
    "latches_plated", "latches_multimaterial", "stacking_lip", "lapping_cartridge"
]

# ANSI colors for terminal output
C_RESET  = "\033[0m"
C_RED    = "\033[91m"
C_GREEN  = "\033[92m"
C_YELLOW = "\033[93m"
C_CYAN   = "\033[96m"
C_GRAY   = "\033[90m"
C_BOLD   = "\033[1m"


def safe_name(text: str) -> str:
    """Sanitize string for file / directory names."""
    s = re.sub(r"[^\w\.-]+", "_", text)
    return re.sub(r"_+", "_", s).strip("_")


def scad_literal(val) -> str:
    """Format Python / JSON value as OpenSCAD literal string."""
    if val is None:
        return "undef"
    if isinstance(val, bool):
        return "true" if val else "false"
    if isinstance(val, (int, float)):
        return str(val)
    if isinstance(val, (list, tuple)):
        return "[" + ",".join(scad_literal(x) for x in val) + "]"

    s = str(val).strip()
    if s.lower() == "true":
        return "true"
    if s.lower() == "false":
        return "false"
    if s.lower() == "undef":
        return "undef"

    try:
        int_val = int(s)
        if str(int_val) == s:
            return str(int_val)
    except ValueError:
        pass

    try:
        float_val = float(s)
        if not math.isnan(float_val) and not math.isinf(float_val):
            if re.match(r"^-?(\d+(\.\d*)?|\.\d+)([eE][+-]?\d+)?$", s):
                return s
    except ValueError:
        pass

    if s.startswith("[") and s.endswith("]"):
        try:
            parsed = json.loads(s)
            if isinstance(parsed, (list, tuple)):
                return "[" + ",".join(scad_literal(x) for x in parsed) + "]"
        except Exception:
            pass

    escaped = s.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def detect_openscad(explicit_bin: str = None) -> list:
    """
    Detect OpenSCAD command (handles Wine if necessary).
    Returns command list prefix, e.g. ['openscad'] or ['wine', '/opt/.../openscad.com'].
    """
    def _find_wine():
        for cand in [
            shutil.which("wine"),
            "/opt/wine-stable/bin/wine",
            "/usr/bin/wine",
            "/usr/lib/wine/wine64",
            "/usr/lib/wine/wine",
            "/bin/wine",
        ]:
            if cand and os.path.exists(cand):
                return cand
        return "wine"

    if explicit_bin:
        p = Path(explicit_bin)
        if sys.platform != "win32" and p.suffix.lower() in [".exe", ".com"]:
            return [_find_wine(), str(p.resolve())]
        return [str(p.resolve()) if p.exists() else explicit_bin]

    env_bin = os.environ.get("OPENSCAD_BIN")
    if env_bin:
        return detect_openscad(env_bin)

    if sys.platform != "win32":
        # Check standard Linux wine nightly paths first for fast Manifold support
        nightly_candidates = [
            "/opt/openscad-nightly/openscad.com",
            "/opt/openscad-nightly/openscad.exe",
        ]
        wine = _find_wine()
        for cand in nightly_candidates:
            if os.path.isfile(cand):
                return [wine, cand]

        # Check native Linux binary
        native = shutil.which("openscad")
        if native:
            return [native]

    else:
        # Windows
        win_candidates = [
            r"C:\Program Files\OpenSCAD (Nightly)\openscad.com",
            r"C:\Program Files\OpenSCAD (Nightly)\openscad.exe",
            r"C:\Program Files\OpenSCAD\openscad.com",
            r"C:\Program Files\OpenSCAD\openscad.exe",
        ]
        for cand in win_candidates:
            if os.path.isfile(cand):
                return [cand]
        native = shutil.which("openscad")
        if native:
            return [native]

    raise FileNotFoundError(
        "OpenSCAD executable not found. Specify with --openscad or set OPENSCAD_BIN environment variable."
    )


def detect_backend(scad_cmd: list, mode: str) -> list:
    """Determine backend arguments (--backend=Manifold or --enable=manifold)."""
    if mode == "Manifold":
        return ["--backend=Manifold"]
    if mode == "enable":
        return ["--enable=manifold"]
    if mode == "none":
        return []

    # Auto probe via --help
    try:
        env = os.environ.copy()
        env["WINEDEBUG"] = "-all"
        proc = subprocess.run(
            scad_cmd + ["--help"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=15,
            env=env,
        )
        combined = proc.stdout + "\n" + proc.stderr
        if "--backend" in combined:
            return ["--backend=Manifold"]
        if "--enable" in combined and "manifold" in combined:
            return ["--enable=manifold"]
    except Exception as e:
        print(f"{C_YELLOW}Warning: Could not probe openscad --help: {e}{C_RESET}")
    return []


def parse_arrangement(arr_str: str) -> tuple:
    """Parse ROWSxCOLS string into (rows, cols, tag)."""
    m = re.match(r"^\s*(\d+)\s*[xX*]\s*(\d+)\s*$", arr_str)
    if not m:
        raise ValueError(f"Arrangement '{arr_str}' is not in ROWSxCOLS format (e.g. 10x12, 8*14).")
    r, c = int(m.group(1)), int(m.group(2))
    if not (1 <= r <= 40 and 1 <= c <= 40):
        raise ValueError(f"Arrangement '{arr_str}' rows and columns must be between 1 and 40.")
    return r, c, f"{r}rx{c}c"


def is_ideal_pack(pset: dict, extra_defs: dict) -> bool:
    """Check if ideal stacking / container fill is enabled."""
    val = None
    if extra_defs and "container_ideal_fill_enable" in extra_defs:
        val = extra_defs["container_ideal_fill_enable"]
    elif pset and "container_ideal_fill_enable" in pset:
        val = pset["container_ideal_fill_enable"]
    if val is None:
        return False
    if isinstance(val, bool):
        return val
    return str(val).strip().lower() in ("true", "1")


def format_layer_str(levels: list) -> str:
    """Format layer levels into a descriptive label, e.g. layer0, layers1-3."""
    if not levels:
        return "layer0"
    if len(levels) == 1:
        return f"layer{levels[0]}"
    if levels == list(range(levels[0], levels[-1] + 1)):
        return f"layers{levels[0]}-{levels[-1]}"
    return "layers" + "_".join(str(x) for x in levels)


def probe_ideal_tiers(
    scad_cmd: list,
    backend_args: list,
    preset_file,
    pname: str,
    extra_defs: dict,
    scad_path: Path,
    base_defs: dict = None,
) -> list:
    """
    Query OpenSCAD for ideal trapezoidal tier breakdown.
    Returns list of unique tier dicts:
      [{'tier_idx': k, 'cols': c, 'rows': r, 'rounds': rds, 'layers': [0], 'layer_str': 'layer0'}, ...]
    or None if ideal fill is not active / can is not trapezoidal.
    """
    import tempfile
    with tempfile.NamedTemporaryFile(suffix=".echo", delete=False) as tf:
        temp_echo = tf.name
    try:
        probe_cmd = list(scad_cmd)
        probe_cmd.extend(backend_args)
        if preset_file and pname:
            probe_cmd.extend(["-p", str(preset_file), "-P", pname])
        probe_cmd.extend(["-D", 'render_part="none"'])
        if base_defs:
            for k, v in base_defs.items():
                probe_cmd.extend(["-D", f"{k}={scad_literal(v)}"])
        for k, v in extra_defs.items():
            probe_cmd.extend(["-D", f"{k}={scad_literal(v)}"])
        probe_cmd.extend(["-o", temp_echo, str(scad_path)])

        env = os.environ.copy()
        env["WINEDEBUG"] = "-all"
        proc = subprocess.run(
            probe_cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=60,
            env=env,
        )
        content = ""
        if os.path.isfile(temp_echo):
            with open(temp_echo, "r", encoding="utf-8", errors="replace") as f:
                content = f.read()
        if not content:
            content = proc.stderr + "\n" + proc.stdout

        tier_pattern = re.compile(
            r'Tier\s+(\d+)\s*\([^)]*\):\s*(\d+)x(\d+)\s+pockets\s*=\s*(\d+)\s+rds/box'
        )
        matches = tier_pattern.findall(content)
        if not matches:
            return None

        tier_levels = {}
        tier_info = {}
        for k_str, c_str, r_str, rds_str in matches:
            k = int(k_str)
            c = int(c_str)
            r = int(r_str)
            rds = int(rds_str)
            key = (c, r)
            if key not in tier_levels:
                tier_levels[key] = []
                tier_info[key] = {
                    "tier_idx": k,
                    "cols": c,
                    "rows": r,
                    "rounds": rds,
                }
            tier_levels[key].append(k)

        unique_tiers = []
        for key, info in tier_info.items():
            levels = tier_levels[key]
            unique_tiers.append({
                "tier_idx": info["tier_idx"],
                "cols": info["cols"],
                "rows": info["rows"],
                "rounds": info["rounds"],
                "layers": levels,
                "layer_str": format_layer_str(levels),
            })
        return unique_tiers
    except Exception as ex:
        print(f"{C_YELLOW}Warning: Could not probe ideal tiers: {ex}{C_RESET}")
        return None
    finally:
        if os.path.exists(temp_echo):
            try:
                os.remove(temp_echo)
            except OSError:
                pass


# ============================================================
#  Job Execution
# ============================================================

def run_job(job: dict) -> dict:
    """Execute a single OpenSCAD export job."""
    cmd = job["cmd"]
    out_file = job["out"]
    log_file = job["log"]

    os.makedirs(os.path.dirname(out_file), exist_ok=True)
    os.makedirs(os.path.dirname(log_file), exist_ok=True)

    start_t = time.time()
    try:
        env = os.environ.copy()
        env["WINEDEBUG"] = "-all"
        proc = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=600,
            env=env,
        )
        elapsed = time.time() - start_t
        exit_code = proc.returncode

        with open(log_file, "w", encoding="utf-8", errors="replace") as f:
            f.write(f"COMMAND: {' '.join(cmd)}\n")
            f.write(f"EXIT CODE: {exit_code}\n\n")
            f.write("--- STDERR / ECHO ---\n")
            f.write(proc.stderr)
            f.write("\n--- STDOUT ---\n")
            f.write(proc.stdout)

        size = os.path.getsize(out_file) if os.path.isfile(out_file) else 0

        if exit_code != 0:
            status = "FAILED"
        elif size < 300:
            status = "EMPTY"
        else:
            status = "OK"

        fit = None
        for stream in (proc.stderr, proc.stdout):
            m = re.search(r'(PACK\|[^\r\n"]+|FIT\|[^\r\n"]+)', stream)
            if m:
                fit = m.group(1)
                break

        tail_err = []
        if status == "FAILED":
            wine_noise_re = re.compile(r"^[0-9a-f]{4,}:(err|fixme|warn):", re.IGNORECASE)
            combined_lines = []
            for stream in [proc.stdout, proc.stderr]:
                for ln in stream.splitlines():
                    cleaned = ln.strip()
                    if cleaned and not wine_noise_re.search(cleaned):
                        combined_lines.append(cleaned)

            err_lines = [ln for ln in combined_lines if re.search(r"(ERROR:|Assertion|syntax error|failed:)", ln, re.IGNORECASE)]
            if err_lines:
                tail_err = err_lines[-4:]
            elif combined_lines:
                tail_err = combined_lines[-4:]
            else:
                tail_err = [ln.strip() for ln in proc.stderr.splitlines() if ln.strip()][-4:] or ["Unknown error"]

        return {
            "job": job,
            "status": status,
            "exit_code": exit_code,
            "size": size,
            "seconds": round(elapsed, 2),
            "fit": fit,
            "tail_err": tail_err,
        }

    except subprocess.TimeoutExpired:
        elapsed = time.time() - start_t
        return {
            "job": job,
            "status": "TIMEOUT",
            "exit_code": -1,
            "size": 0,
            "seconds": round(elapsed, 2),
            "fit": None,
            "tail_err": ["Process timed out after 600 seconds"],
        }
    except Exception as ex:
        elapsed = time.time() - start_t
        return {
            "job": job,
            "status": "FAILED",
            "exit_code": -1,
            "size": 0,
            "seconds": round(elapsed, 2),
            "fit": None,
            "tail_err": [str(ex)],
        }


# ============================================================
#  Main Entrypoint
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Batch-exports printable parts of ammo_box.scad across cartridges, arrangements, and patterns."
    )
    parser.add_argument(
        "-c", "--cartridge", "--shell-type",
        nargs="+", dest="cartridges",
        help="One or more cartridge chambering names matching cartridge_db.scad exactly (e.g. '9x19mm', '.45 ACP')."
    )
    parser.add_argument(
        "-a", "--arrangement", "--layout",
        nargs="+", dest="arrangements",
        help="One or more ROWSxCOLS strings (e.g. 10x10, 8x14)."
    )
    parser.add_argument(
        "-p", "--pattern",
        choices=["hex", "square", "both"], default="both",
        help="Packing pattern to generate (hex, square, or both). Default: both."
    )
    parser.add_argument(
        "--preset", nargs="+",
        help="Export configurations directly using one or more preset names from ammo_box.json."
    )
    parser.add_argument(
        "--preset-file", default="ammo_box.json",
        help="Path to customizer JSON presets file (default: ./ammo_box.json)."
    )
    parser.add_argument(
        "--scad", default="./ammo_box.scad",
        help="Path to ammo_box.scad file (default: ./ammo_box.scad)."
    )
    parser.add_argument(
        "-o", "--output-dir", default="./stl",
        help="Root directory for exported STLs and logs (default: ./stl)."
    )
    parser.add_argument(
        "--openscad", default=None,
        help="Path to OpenSCAD executable (or wine exe). Auto-detects nightly if omitted."
    )
    parser.add_argument(
        "--format", choices=["binstl", "asciistl", "stl", "3mf", "off", "amf"], default="binstl",
        help="Mesh export format (default: binstl)."
    )
    parser.add_argument(
        "--backend", choices=["auto", "Manifold", "enable", "none"], default="auto",
        help="OpenSCAD rendering backend (default: auto probes for Manifold)."
    )
    parser.add_argument(
        "-j", "--jobs", type=int, default=4,
        help="Number of concurrent export jobs (default: 4)."
    )
    parser.add_argument(
        "-D", "--define", nargs="+", default=[],
        help="Extra OpenSCAD variable definitions in var=val format (e.g. -D layer_height=0.25)."
    )
    parser.add_argument(
        "--only", nargs="+",
        help=f"Only export specific parts. Valid keys: {[p['key'] for p in ALL_PARTS]}."
    )
    parser.add_argument(
        "--all-parts", action="store_true",
        help="Export all possible parts including standalone latches, multi-material latches, and test bench."
    )
    parser.add_argument(
        "--strict", action="store_true",
        help="Enable strict_checks=true in OpenSCAD (advisories become hard errors)."
    )
    parser.add_argument(
        "--hardwarnings", action="store_true",
        help="Pass --hardwarnings to OpenSCAD so built-in warnings abort the render."
    )
    parser.add_argument(
        "-f", "--force", action="store_true",
        help="Overwrite files that already exist on disk."
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Print command lines without rendering."
    )

    args = parser.parse_args()

    # Locate scad file
    scad_path = Path(args.scad).resolve()
    if not scad_path.is_file():
        print(f"{C_RED}Error: OpenSCAD model not found at {scad_path}{C_RESET}", file=sys.stderr)
        sys.exit(1)

    # Detect openscad command
    try:
        scad_cmd = detect_openscad(args.openscad)
    except FileNotFoundError as err:
        print(f"{C_RED}Error: {err}{C_RESET}", file=sys.stderr)
        sys.exit(1)

    backend_args = detect_backend(scad_cmd, args.backend)
    backend_str = backend_args[0] if backend_args else "default (CGAL)"

    print(f"{C_BOLD}OpenSCAD command : {' '.join(scad_cmd)}{C_RESET}")
    print(f"{C_BOLD}Rendering engine : {backend_str}{C_RESET}")

    # Determine parts to export
    if args.only:
        selected_part_keys = args.only
    elif args.all_parts:
        selected_part_keys = [p["key"] for p in ALL_PARTS]
    else:
        selected_part_keys = DEFAULT_PARTS

    part_map = {p["key"]: p for p in ALL_PARTS}
    part_table = []
    for k in selected_part_keys:
        if k in part_map:
            part_table.append(part_map[k])
        else:
            print(f"{C_YELLOW}Warning: Unknown part key '{k}', skipping.{C_RESET}")

    # File extension
    ext = "stl" if args.format in ["binstl", "asciistl", "stl"] else args.format

    # Parse extra defines
    extra_defines = {}
    for d in args.define:
        if "=" in d:
            k, v = d.split("=", 1)
            extra_defines[k.strip()] = v.strip()

    # Build targets
    targets = []

    if args.preset:
        preset_file = Path(args.preset_file)
        if not preset_file.is_file():
            print(f"{C_RED}Error: Preset file {preset_file} not found.{C_RESET}", file=sys.stderr)
            sys.exit(1)
        with open(preset_file, "r", encoding="utf-8") as f:
            presets_data = json.load(f).get("parameterSets", {})

        for pname in args.preset:
            if pname not in presets_data:
                print(f"{C_YELLOW}Warning: Preset '{pname}' not found in {preset_file}, skipping.{C_RESET}")
                continue
            pset = presets_data[pname]
            cart = pset.get("selected_cartridge_name", "9x19mm")
            pat = pset.get("packing_pattern", "hex")
            r = int(float(pset.get("box_rows", 10)))
            c = int(float(pset.get("box_columns", 10)))

            if is_ideal_pack(pset, extra_defines):
                unique_tiers = probe_ideal_tiers(
                    scad_cmd, backend_args, preset_file, pname, extra_defines, scad_path
                )
                if unique_tiers:
                    print(f"{C_CYAN}Preset '{pname}' has ideal fill enabled: discovered {len(unique_tiers)} unique tier(s):{C_RESET}")
                    for ut in unique_tiers:
                        print(f"  -> {ut['layer_str'].capitalize()} (Tier {ut['tier_idx']}): {ut['cols']}x{ut['rows']} pockets ({ut['rows']}rx{ut['cols']}c, {ut['rounds']} rds/box)")
                        targets.append({
                            "cartridge": cart,
                            "pattern": pat,
                            "rows": ut["rows"],
                            "cols": ut["cols"],
                            "tag": f"{ut['rows']}rx{ut['cols']}c",
                            "preset_name": pname,
                            "preset_defs": pset,
                            "ideal_fill_tier": ut["tier_idx"],
                            "base_rows": r,
                            "base_cols": c,
                            "is_ideal": True,
                            "layer_str": ut["layer_str"],
                            "layers": ut["layers"],
                        })
                    continue

            targets.append({
                "cartridge": cart,
                "pattern": pat,
                "rows": r,
                "cols": c,
                "tag": f"{r}rx{c}c",
                "preset_name": pname,
                "preset_defs": pset,
            })

    elif args.cartridges and args.arrangements:
        patterns = ["hex", "square"] if args.pattern == "both" else [args.pattern]
        layouts = [parse_arrangement(a) for a in args.arrangements]

        for cart in args.cartridges:
            for pat in patterns:
                for r, c, tag in layouts:
                    if is_ideal_pack({}, extra_defines):
                        base_d = {
                            "selected_cartridge_name": cart,
                            "packing_pattern": pat,
                            "box_rows": r,
                            "box_columns": c,
                        }
                        unique_tiers = probe_ideal_tiers(
                            scad_cmd, backend_args, None, None, extra_defines, scad_path, base_defs=base_d
                        )
                        if unique_tiers:
                            print(f"{C_CYAN}Ideal fill enabled for {cart} {pat} {tag}: discovered {len(unique_tiers)} unique tier(s):{C_RESET}")
                            for ut in unique_tiers:
                                print(f"  -> {ut['layer_str'].capitalize()} (Tier {ut['tier_idx']}): {ut['cols']}x{ut['rows']} pockets ({ut['rows']}rx{ut['cols']}c, {ut['rounds']} rds/box)")
                                targets.append({
                                    "cartridge": cart,
                                    "pattern": pat,
                                    "rows": ut["rows"],
                                    "cols": ut["cols"],
                                    "tag": f"{ut['rows']}rx{ut['cols']}c",
                                    "preset_name": None,
                                    "preset_defs": {},
                                    "ideal_fill_tier": ut["tier_idx"],
                                    "base_rows": r,
                                    "base_cols": c,
                                    "is_ideal": True,
                                    "layer_str": ut["layer_str"],
                                    "layers": ut["layers"],
                                })
                            continue

                    targets.append({
                        "cartridge": cart,
                        "pattern": pat,
                        "rows": r,
                        "cols": c,
                        "tag": tag,
                        "preset_name": None,
                        "preset_defs": {},
                    })
    else:
        print(f"{C_RED}Error: Must provide either --cartridge and --arrangement, or --preset.{C_RESET}", file=sys.stderr)
        parser.print_help()
        sys.exit(1)

    # Build job list
    out_root = Path(args.output_dir).resolve()
    log_dir = out_root / "_logs"
    job_list = []

    for tgt in targets:
        cart_safe = safe_name(tgt["cartridge"])
        is_ideal = tgt.get("is_ideal", False)

        if is_ideal:
            pack_slug = safe_name(tgt["preset_name"]) if tgt.get("preset_name") else f"{tgt['pattern']}_{tgt['base_rows']}rx{tgt['base_cols']}c"
            pack_folder = pack_slug if pack_slug.lower().startswith("ideal_") else f"ideal_pack_{pack_slug}"
            layer_sub = f"{tgt['layer_str']}_{tgt['tag']}"
            stem = f"{cart_safe}_{tgt['pattern']}_{tgt['layer_str']}_{tgt['tag']}"
            sub_dir = out_root / cart_safe / pack_folder / layer_sub
        else:
            stem = f"{cart_safe}_{tgt['pattern']}_{tgt['tag']}"
            sub_dir = out_root / cart_safe / f"{tgt['pattern']}_{tgt['tag']}"

        for p in part_table:
            out_file = sub_dir / f"{stem}_{p['key']}.{ext}"
            log_file = log_dir / f"{stem}_{p['key']}.log"

            # Assemble OpenSCAD -D variables
            defs = {}
            if tgt["preset_defs"]:
                defs.update(tgt["preset_defs"])
            defs.update({
                "render_part": p["render"],
                "selected_cartridge_name": tgt["cartridge"],
                "packing_pattern": tgt["pattern"],
                "box_rows": tgt.get("base_rows", tgt["rows"]),
                "box_columns": tgt.get("base_cols", tgt["cols"]),
                "text_backing_box": p["box_back"],
                "text_backing_lid": p["lid_back"],
                "strict_checks": args.strict,
            })
            if "ideal_fill_tier" in tgt:
                defs["ideal_fill_tier"] = tgt["ideal_fill_tier"]
            defs.update(extra_defines)

            # Build command list
            cmd = list(scad_cmd)
            cmd.extend(backend_args)
            if args.hardwarnings:
                cmd.append("--hardwarnings")
            cmd.extend(["--export-format", args.format])

            for k, v in defs.items():
                cmd.extend(["-D", f"{k}={scad_literal(v)}"])

            cmd.extend(["-o", str(out_file), str(scad_path)])

            job_list.append({
                "name": f"{stem}_{p['key']}",
                "cartridge": tgt["cartridge"],
                "pattern": tgt["pattern"],
                "layout": f"{tgt['layer_str']}_{tgt['tag']}" if is_ideal else tgt["tag"],
                "part": p["key"],
                "rounds": tgt["rows"] * tgt["cols"],
                "out": str(out_file),
                "log": str(log_file),
                "cmd": cmd,
            })

    total_jobs = len(job_list)
    print(f"\nPlanned : {total_jobs} export(s) across {len(targets)} configuration(s) and {len(part_table)} part(s).")
    print(f"Output  : {out_root}\n")

    if args.dry_run:
        for j in job_list:
            print(" ".join(j["cmd"]))
        return

    # Execute jobs with thread pool
    results = []
    pending_jobs = []

    for j in job_list:
        if os.path.isfile(j["out"]) and not args.force:
            size = os.path.getsize(j["out"])
            idx = len(results) + 1
            print(f"[{idx:4d}/{total_jobs}] {C_CYAN}SKIP   {C_RESET} {size:9,d} B  {j['name']} (exists)")
            results.append({
                "name": j["name"],
                "cartridge": j["cartridge"],
                "pattern": j["pattern"],
                "layout": j["layout"],
                "part": j["part"],
                "rounds": j["rounds"],
                "status": "SKIPPED",
                "exit_code": 0,
                "bytes": size,
                "seconds": 0.0,
                "file": j["out"],
                "fit": None,
            })
        else:
            pending_jobs.append(j)

    start_wall = time.time()

    if pending_jobs:
        with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, args.jobs)) as executor:
            future_to_job = {executor.submit(run_job, j): j for j in pending_jobs}
            for future in concurrent.futures.as_completed(future_to_job):
                res = future.result()
                j = res["job"]
                idx = len(results) + 1

                color = C_GREEN if res["status"] == "OK" else (C_YELLOW if res["status"] == "EMPTY" else C_RED)
                print(f"[{idx:4d}/{total_jobs}] {color}{res['status']:<7}{C_RESET} {res['size']:9,d} B  {j['name']} ({res['seconds']}s)")

                if res["status"] == "EMPTY":
                    print(f"           {C_YELLOW}-> No geometry. Check backing parameters or rail clearance.{C_RESET}")
                elif res["status"] == "FAILED":
                    for ln in res["tail_err"]:
                        print(f"           {C_RED}{ln}{C_RESET}")

                results.append({
                    "name": j["name"],
                    "cartridge": j["cartridge"],
                    "pattern": j["pattern"],
                    "layout": j["layout"],
                    "part": j["part"],
                    "rounds": j["rounds"],
                    "status": res["status"],
                    "exit_code": res["exit_code"],
                    "bytes": res["size"],
                    "seconds": res["seconds"],
                    "file": j["out"],
                    "fit": res["fit"],
                })

    total_wall = time.time() - start_wall

    # Write CSV manifest
    manifest_path = out_root / "manifest.csv"
    with open(manifest_path, "w", encoding="utf-8") as f:
        f.write("Name,Cartridge,Pattern,Layout,Part,Rounds,Status,ExitCode,Bytes,Seconds,File,Fit\n")
        for r in sorted(results, key=lambda x: (x["cartridge"], x["pattern"], x["layout"], x["part"])):
            fit_str = f'"{r["fit"]}"' if r["fit"] else ""
            f.write(f'"{r["name"]}","{r["cartridge"]}","{r["pattern"]}","{r["layout"]}","{r["part"]}",{r["rounds"]},'
                    f'"{r["status"]}",{r["exit_code"]},{r["bytes"]},{r["seconds"]},"{r["file"]}",{fit_str}\n')

    ok_cnt = sum(1 for r in results if r["status"] == "OK")
    empty_cnt = sum(1 for r in results if r["status"] == "EMPTY")
    fail_cnt = sum(1 for r in results if r["status"] in ["FAILED", "TIMEOUT"])
    skip_cnt = sum(1 for r in results if r["status"] == "SKIPPED")

    print("\n" + "═" * 56)
    print(f"  OK: {ok_cnt}   Empty: {empty_cnt}   Failed: {fail_cnt}   Skipped: {skip_cnt}   in {total_wall:.1f}s")
    print(f"  Manifest : {manifest_path}")
    print(f"  Logs     : {log_dir}")
    print("═" * 56)

    if fail_cnt > 0:
        sys.exit(1)


if __name__ == "__main__":
    main()
