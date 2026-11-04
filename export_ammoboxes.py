#!/usr/bin/env python3
"""
export_ammoboxes.py — Batch export printable parts for ammo_box.scad

Cross-platform Python replacement for export-ammoboxes.ps1.
Supports native OpenSCAD as well as Wine + OpenSCAD Nightly (with --backend Manifold)
for ultra-fast multi-threaded rendering.

Features:
- Multi-combinational text configuration files (-config / --config) with block syntax.
- Strict precedence: CLI flags > Config file settings > SCAD defaults.
- Combinatorial Cartesian-product iteration over cartridges, arrangements, and custom parameters.
- Nested directory structure organizing exports by cartridge, layout, and latch options.
- Pure-Python 2-manifold STL validation and topology analysis.
- 1080p 3D assembly preview rendering (--preview / preview=true) alongside .zip archives.
- Standalone .zip archive packaging per configuration (--zip / zip=true).
- Full config detail strings in archive and preview filenames.
- Automatic tier discovery and multi-level folder routing for ideal ammo can fitment.
- Unified single-archive packaging for ideal packing form boxes preserving layer folders inside.
- Optional post-zip cleanup of uncompressed source folders (-delete-after-zip).
- Smart skip detection checking both filesystem existence and .zip archive membership.

Usage examples:
    ./export_ammoboxes.py -c "9x19mm" -a 10x10
    ./export_ammoboxes.py -config export_config.example.txt
    ./export_ammoboxes.py -config export_config.example.txt -shelltype "9x19mm"
    ./export_ammoboxes.py --preset "9mm 30 Cal Ideal Pack" --config expconfig_latches.txt -overwrite -delete-after-zip
"""

import os
import sys
import re
import json
import time
import math
import shlex
import shutil
import zipfile
import struct
import argparse
import subprocess
import concurrent.futures
from datetime import datetime, timezone
from pathlib import Path
from collections import Counter
from itertools import product

try:
    from PIL import Image, ImageChops
    HAS_PIL = True
except ImportError:
    HAS_PIL = False

# ============================================================
#  Part Table Definitions
# ============================================================

ALL_PARTS = [
    # Intuitive nomenclature
    {"key": "lid_pip",                 "render": "lid_pip",                 "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "lid_with_backing",        "render": "lid_with_backing",        "box_back": False, "lid_back": True,  "requires_latch": False},
    {"key": "lid_no_backing",          "render": "lid_no_backing",          "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lid_labels",              "render": "lid_labels",              "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lid_backing",             "render": "lid_backing",             "box_back": False, "lid_back": True,  "requires_latch": False},
    {"key": "latches_multimaterial",   "render": "latches_multimaterial",   "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "latches_plated",          "render": "latches_plated",          "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "box_with_backing",        "render": "box_with_backing",        "box_back": True,  "lid_back": False, "requires_latch": False},
    {"key": "box_no_backing",          "render": "box_no_backing",          "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "box_labels",              "render": "box_labels",              "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "box_backing",             "render": "box_backing",             "box_back": True,  "lid_back": False, "requires_latch": False},
    {"key": "stacking_lip",            "render": "stacking_lip",            "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "tri_can_preview",         "render": "tri_can_preview",         "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lapping_cartridge",       "render": "lapping_cartridge",       "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "dessicant_can",          "render": "dessicant_can",          "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "dessicant_funnel",       "render": "dessicant_funnel",       "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "loading_tray",           "render": "loading_tray",           "box_back": False, "lid_back": False, "requires_latch": False},

    # Legacy aliases (fully preserved for workflow compatibility)
    {"key": "box",                     "render": "box",                     "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "box_backed",              "render": "box_backed",              "box_back": True,  "lid_back": False, "requires_latch": False},
    {"key": "box_body",                "render": "box",                     "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lid",                     "render": "lid",                     "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lid_backed",              "render": "lid_backed",              "box_back": False, "lid_back": True,  "requires_latch": False},
    {"key": "lid_only",                "render": "lid_only",                "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "lid_only_backed",         "render": "lid_only_backed",         "box_back": False, "lid_back": True,  "requires_latch": False},
    {"key": "lid_with_latches",        "render": "lid",                     "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "lid_without_latches",     "render": "lid_only",                "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "latches_only",            "render": "latches_only",            "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "latches_in_lid_position", "render": "latches_in_lid_position", "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "locking_latch",           "render": "latches_only",            "box_back": False, "lid_back": False, "requires_latch": True},
    {"key": "lip",                     "render": "lip",                     "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "plated_main",             "render": "plated_main",             "box_back": False, "lid_back": False, "requires_latch": False},
    {"key": "plated_all",              "render": "plated_all",              "box_back": False, "lid_back": False, "requires_latch": False},
]

DEFAULT_PARTS = [
    "box_no_backing", "box_with_backing", "box_labels", "box_backing",
    "lid_pip", "lid_no_backing", "lid_with_backing", "lid_labels", "lid_backing",
    "latches_plated", "latches_multimaterial", "stacking_lip", "lapping_cartridge",
    "dessicant_can", "dessicant_funnel"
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
    """Sanitize string for file / directory names, stripping leading/trailing dots and underscores to prevent hidden files."""
    s = re.sub(r"[^\w\.-]+", "_", str(text))
    s = re.sub(r"_+", "_", s)
    s = s.strip("._")
    return s if s else "unnamed"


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


# ============================================================
#  Config File Parser
# ============================================================

def parse_config_file(config_path: Path) -> dict:
    """
    Parse a human-readable text configuration file with support for blocks:
        key = {
            val1
            val2
        }
    and scalars:
        key = val

    Supports comments (# and //).
    """
    config_path = Path(config_path)
    if not config_path.is_file():
        raise FileNotFoundError(f"Configuration file not found: {config_path}")

    with open(config_path, "r", encoding="utf-8", errors="replace") as f:
        text = f.read()

    config = {
        "presets": [],
        "cartridges": [],
        "arrangements": [],
        "output_parts": [],
        "patterns": [],
        "preview": None,
        "crop_preview": None,
        "crop_padding": None,
        "zip": None,
        "overwrite": None,
        "delete_after_zip": None,
        "retry": None,
        "max_retries": None,
        "combinations": {},  # List-valued custom parameters for combinatorial permutation
        "scalars": {},       # Scalar custom parameters
    }

    lines = []
    for raw_line in text.splitlines():
        line = re.sub(r"(#|//).*$", "", raw_line).strip()
        lines.append(line)

    i = 0
    while i < len(lines):
        line = lines[i]
        if not line:
            i += 1
            continue

        # Match key = { ... } or key = { on this line
        m_block_start = re.match(r"^([\w\.-]+)\s*=\s*\{(?:\s*(.*))?$", line)
        if m_block_start:
            raw_key = m_block_start.group(1).strip()
            key = raw_key.lower()
            rest = m_block_start.group(2) or ""
            items = []

            if "}" in rest:
                inside = rest.split("}", 1)[0]
                for it in re.split(r"[\s,]+", inside):
                    if it.strip():
                        items.append(it.strip())
                i += 1
            else:
                if rest.strip():
                    items.append(rest.strip())
                i += 1
                while i < len(lines):
                    ln = lines[i]
                    if "}" in ln:
                        before = ln.split("}", 1)[0]
                        for it in re.split(r"[\s,]+", before):
                            if it.strip():
                                items.append(it.strip())
                        i += 1
                        break
                    else:
                        if ln:
                            if "," in ln:
                                for it in ln.split(","):
                                    if it.strip():
                                        items.append(it.strip())
                            else:
                                items.append(ln)
                        i += 1

            # Map known keys
            if key in ("shelltype", "cartridge", "cartridges", "shell", "selected_cartridge_name"):
                config["cartridges"] = items
            elif key in ("arrangement", "arrangements", "layout", "layouts"):
                config["arrangements"] = items
            elif key in ("output", "outputs", "parts", "only"):
                config["output_parts"] = items
            elif key in ("pattern", "packing", "packing_pattern"):
                config["patterns"] = items
            elif key in ("preset", "presets"):
                config["presets"] = items
            else:
                # Custom parameter combination (e.g. locking_latch_enable = { true, false })
                config["combinations"][raw_key] = items
            continue

        # Match scalar: key = val
        m_scalar = re.match(r"^([\w\.-]+)\s*=\s*(.*)$", line)
        if m_scalar:
            raw_key = m_scalar.group(1).strip()
            key = raw_key.lower()
            val = m_scalar.group(2).strip()

            val_parsed = val
            if val.lower() == "true":
                val_parsed = True
            elif val.lower() == "false":
                val_parsed = False

            if key in ("preview", "preview_enable", "assembly_preview"):
                config["preview"] = bool(val_parsed)
            elif key in ("crop_preview", "crop_previews", "croppreview", "autocrop", "auto_crop"):
                config["crop_preview"] = bool(val_parsed)
            elif key in ("crop_padding", "croppadding", "preview_padding"):
                try:
                    config["crop_padding"] = int(val_parsed)
                except ValueError:
                    config["crop_padding"] = 30
            elif key in ("zip", "zip_enable", "create_zip"):
                config["zip"] = bool(val_parsed)
            elif key in ("overwrite", "force"):
                config["overwrite"] = bool(val_parsed)
            elif key in ("retry", "retry_failed"):
                config["retry"] = bool(val_parsed)
            elif key in ("max_retries", "retries"):
                try:
                    config["max_retries"] = int(val_parsed)
                except ValueError:
                    config["max_retries"] = 2
            elif key in ("delete_after_zip", "delete_source_after_zip", "cleanup_zip", "delete_files_after_zip"):
                config["delete_after_zip"] = bool(val_parsed)
            elif key in ("manifold_only", "require_manifold"):
                config["manifold_only"] = bool(val_parsed)
            elif key in ("repair", "repair_mesh", "pymeshfix"):
                config["repair_mesh"] = bool(val_parsed)
            elif key in ("clean_manifest", "cleanmanifest"):
                config["clean_manifest"] = bool(val_parsed)
            elif key in ("shelltype", "cartridge", "cartridges", "shell", "selected_cartridge_name"):
                config["cartridges"] = [val]
            elif key in ("arrangement", "arrangements", "layout", "layouts"):
                config["arrangements"] = [val]
            elif key in ("output", "outputs", "parts", "only"):
                config["output_parts"] = [val]
            elif key in ("pattern", "packing", "packing_pattern"):
                config["patterns"] = [val]
            elif key in ("preset", "presets"):
                config["presets"] = [val]
            else:
                config["scalars"][raw_key] = val_parsed
            i += 1
            continue

        i += 1

    return config


# ============================================================
#  Mesh Repair (Optional Phase 2: pymeshfix)
# ============================================================

def repair_mesh_pymeshfix(stl_path: Path) -> dict:
    """Repair non-manifold mesh using pymeshfix if installed."""
    try:
        import pymeshfix
    except ImportError:
        return {"repaired": False, "error": "pymeshfix not installed (install via: pip install pymeshfix)"}

    try:
        mfix = pymeshfix.MeshFix()
        mfix.load_file(str(stl_path))
        mfix.repair(verbose=False)
        mfix.write_file(str(stl_path))
        return {"repaired": True, "error": None}
    except Exception as ex:
        try:
            tin = pymeshfix.PyTMesh()
            tin.load_file(str(stl_path))
            tin.clean(verbose=False)
            tin.write_file(str(stl_path))
            return {"repaired": True, "error": None}
        except Exception as ex2:
            return {"repaired": False, "error": f"{ex}; {ex2}"}


# ============================================================
#  Preview Image Cropper
# ============================================================

def autocrop_image(img_path: Path, padding: int = 30) -> bool:
    """
    Crop excess background whitespace / canvas margins around rendered 3D objects.
    Detects background color by corner sampling and computes the difference bounding box.
    Returns True if successfully cropped and saved, False otherwise.
    """
    if not HAS_PIL:
        return False
    try:
        with Image.open(img_path) as im:
            rgb_im = im.convert("RGB")
            w, h = rgb_im.size
            if w <= 0 or h <= 0:
                return False

            corners = [
                rgb_im.getpixel((0, 0)),
                rgb_im.getpixel((w - 1, 0)),
                rgb_im.getpixel((0, h - 1)),
                rgb_im.getpixel((w - 1, h - 1)),
            ]
            bg_color = Counter(corners).most_common(1)[0][0]
            bg = Image.new("RGB", (w, h), bg_color)
            diff = ImageChops.difference(rgb_im, bg)
            bbox = diff.getbbox()
            if not bbox:
                return False

            left, upper, right, lower = bbox
            crop_box = (
                max(0, left - padding),
                max(0, upper - padding),
                min(w, right + padding),
                min(h, lower + padding),
            )
            if crop_box == (0, 0, w, h):
                return False

            cropped = im.crop(crop_box)
            cropped.save(img_path)
            return True
    except Exception:
        return False


# ============================================================
#  Pure-Python STL Manifold Topology Validator
# ============================================================

def check_stl_manifold(stl_path: Path) -> dict:
    """
    Pure-Python 2-manifold topology validator for binary and ASCII STL files.
    Calculates face count, boundary edges (open holes), non-manifold edges (>2 faces),
    inverted winding edges, degenerate zero-area triangles, Euler characteristic, and genus.
    """
    stl_path = Path(stl_path)
    if not stl_path.is_file() or stl_path.stat().st_size < 84:
        return {"valid": False, "is_watertight": False, "error": "File too small or missing"}

    file_size = stl_path.stat().st_size
    triangles = []

    try:
        with open(stl_path, "rb") as f:
            header = f.read(80)
            num_tri_bytes = f.read(4)
            num_triangles = struct.unpack("<I", num_tri_bytes)[0]
            expected_size = 84 + num_triangles * 50
            is_binary = (file_size == expected_size)

        if is_binary:
            with open(stl_path, "rb") as f:
                f.seek(84)
                for _ in range(num_triangles):
                    data = struct.unpack("<12fH", f.read(50))
                    v0 = (data[3], data[4], data[5])
                    v1 = (data[6], data[7], data[8])
                    v2 = (data[9], data[10], data[11])
                    triangles.append((v0, v1, v2))
        else:
            # ASCII STL
            curr_tri = []
            with open(stl_path, "r", encoding="utf-8", errors="replace") as f:
                for line in f:
                    parts = line.strip().split()
                    if len(parts) >= 4 and parts[0] == "vertex":
                        curr_tri.append((float(parts[1]), float(parts[2]), float(parts[3])))
                        if len(curr_tri) == 3:
                            triangles.append(tuple(curr_tri))
                            curr_tri = []

        num_faces = len(triangles)
        if num_faces == 0:
            return {"valid": False, "is_watertight": False, "error": "No facets found"}

        unique_verts = set()
        undirected_edges = Counter()
        directed_edges = Counter()
        degenerate_count = 0

        for v0, v1, v2 in triangles:
            if v0 == v1 or v1 == v2 or v2 == v0:
                degenerate_count += 1
                continue
            unique_verts.update([v0, v1, v2])
            for a, b in [(v0, v1), (v1, v2), (v2, v0)]:
                directed_edges[(a, b)] += 1
                canonical = (a, b) if a < b else (b, a)
                undirected_edges[canonical] += 1

        boundary_edges = sum(1 for c in undirected_edges.values() if c == 1)
        non_manifold_edges = sum(1 for c in undirected_edges.values() if c > 2)
        inverted_edges = 0
        for canonical, count in undirected_edges.items():
            if count == 2:
                a, b = canonical
                if directed_edges[(a, b)] != 1 or directed_edges[(b, a)] != 1:
                    inverted_edges += 1

        v_count = len(unique_verts)
        e_count = len(undirected_edges)
        f_count = num_faces - degenerate_count
        chi = v_count - e_count + f_count
        genus = (2 - chi) // 2 if chi % 2 == 0 else (2 - chi) / 2

        is_watertight = (
            boundary_edges == 0 and
            non_manifold_edges == 0 and
            inverted_edges == 0
        )

        return {
            "valid": True,
            "is_watertight": is_watertight,
            "triangles": num_faces,
            "vertices": v_count,
            "edges": e_count,
            "boundary_edges": boundary_edges,
            "non_manifold_edges": non_manifold_edges,
            "inverted_edges": inverted_edges,
            "degenerate_faces": degenerate_count,
            "euler_chi": chi,
            "genus": genus,
        }
    except Exception as ex:
        return {"valid": False, "is_watertight": False, "error": str(ex)}


# ============================================================
#  OpenSCAD & Backend Detection
# ============================================================

def detect_openscad(explicit_bin: str = None) -> list:
    """Detect OpenSCAD command (handles Wine if necessary)."""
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
        parts = shlex.split(explicit_bin) if " " in explicit_bin.strip() else [explicit_bin]
        if len(parts) > 1 and Path(parts[0]).name.lower() in ("wine", "wine64"):
            p = Path(parts[1])
            return [parts[0], str(p.resolve()) if p.exists() else parts[1]]
        elif len(parts) == 1:
            p = Path(parts[0])
            if sys.platform != "win32" and p.suffix.lower() in [".exe", ".com"]:
                return [_find_wine(), str(p.resolve()) if p.exists() else parts[0]]
            return [str(p.resolve()) if p.exists() else parts[0]]
        else:
            return parts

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
    """Parse ROWSxCOLS or #rx#c string into (rows, cols, tag)."""
    m_cr = re.match(r"^\s*(\d+)\s*c[xX*]?\s*(\d+)\s*r\s*$", arr_str, re.IGNORECASE)
    if m_cr:
        c, r = int(m_cr.group(1)), int(m_cr.group(2))
    else:
        m_rc = re.match(r"^\s*(\d+)\s*(?:rx|r|[xX*])\s*(\d+)\s*c?\s*$", arr_str, re.IGNORECASE)
        if not m_rc:
            raise ValueError(f"Arrangement '{arr_str}' is not in ROWSxCOLS format (e.g. 10rx12c, 10x12).")
        r, c = int(m_rc.group(1)), int(m_rc.group(2))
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
    """Query OpenSCAD for ideal trapezoidal tier breakdown."""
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
            r'Tier\s+(\d+)\s*\([^)]*\):\s*(?:(\d+)rx(\d+)c|(\d+)x(\d+))\s+pockets\s*=\s*(\d+)\s+rds/box'
        )
        matches = tier_pattern.findall(content)
        if not matches:
            return None

        tier_levels = {}
        tier_info = {}
        for match in matches:
            k = int(match[0])
            rds = int(match[5])
            if match[1] and match[2]:
                r = int(match[1])
                c = int(match[2])
            else:
                r = int(match[3])
                c = int(match[4])
            key = (r, c)
            if key not in tier_levels:
                tier_levels[key] = []
                tier_info[key] = {
                    "tier_idx": k,
                    "rows": r,
                    "cols": c,
                    "rounds": rds,
                }
            tier_levels[key].append(k)

        unique_tiers = []
        for key, info in tier_info.items():
            levels = tier_levels[key]
            unique_tiers.append({
                "tier_idx": info["tier_idx"],
                "rows": info["rows"],
                "cols": info["cols"],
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
    """Execute a single OpenSCAD export job (STL mesh or PNG preview)."""
    cmd = job["cmd"]
    out_file = job["out"]
    log_file = job["log"]
    is_preview = job.get("is_preview", False)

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

        min_thresh = 500 if is_preview else 300
        has_font_err = bool(re.search(r"Can't get font", proc.stderr + "\n" + proc.stdout, re.IGNORECASE))
        if exit_code != 0 or has_font_err:
            status = "FAILED"
        elif size < min_thresh:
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

            err_lines = [ln for ln in combined_lines if re.search(r"(ERROR:|Assertion|syntax error|failed:|Can't get font)", ln, re.IGNORECASE)]
            if err_lines:
                tail_err = err_lines[-4:]
            elif combined_lines:
                tail_err = combined_lines[-4:]
            else:
                tail_err = [ln.strip() for ln in proc.stderr.splitlines() if ln.strip()][-4:] or ["Unknown error"]

        # Run manifold topology check on successfully exported STLs
        manifold_res = None
        if status == "OK" and not is_preview and job.get("check_manifold", True):
            manifold_res = check_stl_manifold(Path(out_file))
            if job.get("repair_mesh") and manifold_res and not manifold_res.get("is_watertight", False):
                rep_res = repair_mesh_pymeshfix(Path(out_file))
                if rep_res.get("repaired"):
                    manifold_res = check_stl_manifold(Path(out_file))
                    manifold_res["repaired"] = True
                else:
                    manifold_res["repair_error"] = rep_res.get("error")

        # Autocrop preview image if requested
        if status == "OK" and is_preview and job.get("crop_preview", True):
            if autocrop_image(Path(out_file), padding=job.get("crop_padding", 30)):
                if os.path.isfile(out_file):
                    size = os.path.getsize(out_file)

        return {
            "job": job,
            "status": status,
            "exit_code": exit_code,
            "size": size,
            "seconds": round(elapsed, 2),
            "fit": fit,
            "tail_err": tail_err,
            "manifold": manifold_res,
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
            "manifold": None,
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
            "manifold": None,
        }


# ============================================================
#  Main Entrypoint
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="Batch-exports printable parts of ammo_box.scad across cartridges, arrangements, patterns, and custom combinations."
    )
    # Config file support
    parser.add_argument(
        "-config", "--config", default=None,
        help="Path to iterative export configuration text file (e.g. export_config.txt)."
    )
    parser.add_argument(
        "-c", "--cartridge", "--cartridges", "--shelltype", "-shelltype",
        nargs="+", dest="cartridges", default=None,
        help="One or more cartridge chamberings matching cartridge_db.scad exactly (e.g. '9x19mm', '.45 ACP'). Overrides config file."
    )
    parser.add_argument(
        "-a", "--arrangement", "--arrangements", "-arrangement", "--layout",
        nargs="+", dest="arrangements", default=None,
        help="One or more ROWSxCOLS strings (e.g. 10x7, 10x8). Overrides config file."
    )
    parser.add_argument(
        "-p", "--pattern",
        choices=["hex", "square", "both"], default=None,
        help="Packing pattern to generate (hex, square, or both). Default: both."
    )
    parser.add_argument(
        "--output", "-output", "--only",
        nargs="+", dest="output_parts", default=None,
        help=f"Specific parts to export. Valid keys: {[p['key'] for p in ALL_PARTS]}."
    )
    parser.add_argument(
        "--all-parts", action="store_true",
        help="Export all possible parts including standalone latches, multi-material latches, and test bench."
    )
    parser.add_argument(
        "--preview", "-preview", action="store_true", default=None,
        help="Render a 1080p 3D assembly preview PNG image into each exported folder."
    )
    parser.add_argument(
        "--no-preview", action="store_false", dest="preview",
        help="Disable preview image generation."
    )
    parser.add_argument(
        "--crop-preview", action="store_true", default=None,
        help="Automatically crop excess background whitespace around preview PNG renders (default: enabled)."
    )
    parser.add_argument(
        "--no-crop-preview", action="store_false", dest="crop_preview",
        help="Disable automatic cropping of preview PNG renders."
    )
    parser.add_argument(
        "--crop-padding", type=int, default=None,
        help="Padding in pixels around model when cropping preview PNG renders (default: 30)."
    )
    parser.add_argument(
        "--zip", "-zip", action="store_true", default=None,
        help="Bundle each unique configuration folder into a standalone .zip archive."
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
        "--openscad", "--openscad-path", default=None,
        help="Path to OpenSCAD executable (or wine exe/com). Auto-detects nightly if omitted."
    )
    parser.add_argument(
        "--manifold-only", "--require-manifold", action="store_true", dest="manifold_only",
        help="Abort immediately if Manifold backend is not available, preventing accidental slow CGAL renders."
    )
    parser.add_argument(
        "--repair", "--repair-mesh", action="store_true", dest="repair_mesh",
        help="Attempt automated mesh repair using pymeshfix if non-manifold geometry is detected."
    )
    parser.add_argument(
        "--clean-manifest", action="store_true", dest="clean_manifest",
        help="Prune records from manifest.csv whose files no longer exist on disk."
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
        "--strict", action="store_true",
        help="Enable strict_checks=true in OpenSCAD (advisories become hard errors)."
    )
    parser.add_argument(
        "--hardwarnings", action="store_true",
        help="Pass --hardwarnings to OpenSCAD so built-in warnings abort the render."
    )
    parser.add_argument(
        "-overwrite", "--overwrite", "-f", "--force", action="store_true", dest="overwrite",
        help="Overwrite files that already exist on disk."
    )
    parser.add_argument(
        "-retry", "--retry", action="store_true", dest="retry",
        help="Re-try only the exports that failed from the last batch."
    )
    parser.add_argument(
        "--max-retries", type=int, default=2, dest="max_retries",
        help="Number of times to retry failed exports within a batch before giving up (default: 2)."
    )
    parser.add_argument(
        "-delete-after-zip", "--delete-after-zip", action="store_true", dest="delete_after_zip",
        help="In zip mode, delete uncompressed output folder and STL files after verifying archive integrity."
    )
    parser.add_argument(
        "--dry-run", action="store_true",
        help="Print command lines without rendering."
    )
    parser.add_argument(
        "--check-manifold", action="store_true", default=True,
        help="Perform pure-Python 2-manifold verification on exported STL files (default: enabled)."
    )
    parser.add_argument(
        "--no-check-manifold", action="store_false", dest="check_manifold",
        help="Disable STL manifold topology verification."
    )

    args = parser.parse_args()

    # Locate SCAD file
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

    # Parse config file if provided
    file_cfg = {}
    if args.config:
        try:
            file_cfg = parse_config_file(Path(args.config))
            print(f"{C_CYAN}Loaded config file: {args.config}{C_RESET}")
        except Exception as err:
            print(f"{C_RED}Error reading config file: {err}{C_RESET}", file=sys.stderr)
            sys.exit(1)

    # Enforce manifold-only requirement if requested via flag, config, or env var
    manifold_req = (
        args.manifold_only or
        (file_cfg.get("manifold_only") is True) or
        (os.environ.get("OPENSCAD_MANIFOLD_ONLY", "").strip().lower() in ("1", "true"))
    )
    if manifold_req and not backend_args:
        print(f"\n{C_RED}{C_BOLD}Error: Manifold backend is required (--manifold-only was specified), "
              f"but the detected OpenSCAD binary ({' '.join(scad_cmd)}) does not support Manifold.{C_RESET}\n"
              f"OpenSCAD reported no --backend=Manifold or --enable=manifold support.\n"
              f"Aborting export to prevent slow rendering under CGAL.\n",
              file=sys.stderr)
        sys.exit(1)

    do_repair = args.repair_mesh or (file_cfg.get("repair_mesh") is True)
    do_clean_manifest = args.clean_manifest or (file_cfg.get("clean_manifest") is True)

    # Resolve settings with CLI > Config > Default precedence
    cartridges = args.cartridges if args.cartridges is not None else file_cfg.get("cartridges", [])
    arrangements = args.arrangements if args.arrangements is not None else file_cfg.get("arrangements", [])

    if args.pattern is not None:
        patterns = ["hex", "square"] if args.pattern == "both" else [args.pattern]
    elif file_cfg.get("patterns"):
        patterns = []
        for p in file_cfg["patterns"]:
            if p == "both":
                patterns.extend(["hex", "square"])
            else:
                patterns.append(p)
    else:
        patterns = ["hex", "square"]

    # Output parts resolution
    if args.output_parts is not None:
        selected_part_keys = args.output_parts
    elif args.all_parts:
        selected_part_keys = [p["key"] for p in ALL_PARTS]
    elif file_cfg.get("output_parts"):
        selected_part_keys = file_cfg["output_parts"]
    else:
        selected_part_keys = DEFAULT_PARTS

    part_map = {p["key"]: p for p in ALL_PARTS}
    part_table = []
    for k in selected_part_keys:
        if k in part_map:
            part_table.append(part_map[k])
        else:
            print(f"{C_YELLOW}Warning: Unknown part key '{k}', skipping.{C_RESET}")

    # Preview and Zip flags
    do_preview = args.preview if args.preview is not None else file_cfg.get("preview", False)
    crop_preview = args.crop_preview if args.crop_preview is not None else (
        file_cfg.get("crop_preview") if file_cfg.get("crop_preview") is not None else True
    )
    crop_padding = args.crop_padding if args.crop_padding is not None else (
        file_cfg.get("crop_padding") if file_cfg.get("crop_padding") is not None else 30
    )
    do_zip = args.zip if args.zip is not None else file_cfg.get("zip", False)

    # Overwrite and Delete-After-Zip flags
    is_overwrite = bool(args.overwrite or file_cfg.get("overwrite", False))
    args.force = is_overwrite
    do_delete_after_zip = bool(args.delete_after_zip or file_cfg.get("delete_after_zip", False))
    if do_delete_after_zip:
        do_zip = True

    # Retry flags
    do_retry = bool(args.retry or file_cfg.get("retry", False))
    max_retries = args.max_retries if args.max_retries is not None else file_cfg.get("max_retries", 2)

    # Extra OpenSCAD parameter definitions (-D) and scalar config overrides
    extra_defines = {}
    if file_cfg.get("scalars"):
        extra_defines.update(file_cfg["scalars"])
    for d in args.define:
        if "=" in d:
            k, v = d.split("=", 1)
            extra_defines[k.strip()] = v.strip()

    # Combinations (multi-valued parameters from config file, e.g. locking_latch_enable = { true, false })
    custom_combinations = file_cfg.get("combinations", {})
    combo_keys = list(custom_combinations.keys())
    combo_values = [custom_combinations[k] for k in combo_keys]
    combo_products = [dict(zip(combo_keys, v)) for v in product(*combo_values)] if combo_keys else [{}]

    # Mesh file extension
    ext = "stl" if args.format in ["binstl", "asciistl", "stl"] else args.format

    # Build targets
    targets = []

    presets_arg = args.preset if args.preset is not None else file_cfg.get("presets", file_cfg.get("preset"))
    if isinstance(presets_arg, str):
        presets_arg = [presets_arg]

    if presets_arg:
        preset_file = Path(args.preset_file)
        if not preset_file.is_file():
            print(f"{C_RED}Error: Preset file {preset_file} not found.{C_RESET}", file=sys.stderr)
            sys.exit(1)
        with open(preset_file, "r", encoding="utf-8") as f:
            presets_data = json.load(f).get("parameterSets", {})

        tier_probe_cache = {}

        for raw_pname in presets_arg:
            pname = raw_pname
            if pname not in presets_data:
                # Flexible match: case-insensitive and leading-dot-insensitive fallback
                candidates = [
                    k for k in presets_data.keys()
                    if k.lower() == pname.lower()
                    or k.lstrip(".").lower() == pname.lstrip(".").lower()
                ]
                if candidates:
                    pname = candidates[0]
                else:
                    print(f"{C_YELLOW}Warning: Preset '{raw_pname}' not found in {preset_file}, skipping.{C_RESET}")
                    continue
            pset = presets_data[pname]

            for combo in combo_products:
                merged_defs = dict(extra_defines)
                merged_defs.update(combo)

                cart = merged_defs.get("selected_cartridge_name", pset.get("selected_cartridge_name", "9x19mm"))
                pat = merged_defs.get("packing_pattern", pset.get("packing_pattern", "hex"))
                r = int(float(merged_defs.get("box_rows", pset.get("box_rows", 10))))
                c = int(float(merged_defs.get("box_columns", pset.get("box_columns", 10))))

                if is_ideal_pack(pset, merged_defs):
                    cache_key = (pname, cart, pat, r, c)
                    if cache_key in tier_probe_cache:
                        unique_tiers = tier_probe_cache[cache_key]
                    else:
                        unique_tiers = probe_ideal_tiers(
                            scad_cmd, backend_args, preset_file, pname, merged_defs, scad_path
                        )
                        tier_probe_cache[cache_key] = unique_tiers
                        if unique_tiers:
                            print(f"{C_CYAN}Preset '{pname}' has ideal fill enabled: discovered {len(unique_tiers)} unique tier(s):{C_RESET}")
                            for ut in unique_tiers:
                                print(f"  -> {ut['layer_str'].capitalize()} (Tier {ut['tier_idx']}): {ut['rows']}rx{ut['cols']}c ({ut['rounds']} rds/box)")

                    if unique_tiers:
                        for ut in unique_tiers:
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
                                "combo_defs": combo,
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
                    "combo_defs": combo,
                })

    elif cartridges and arrangements:
        layouts = [parse_arrangement(a) for a in arrangements]

        for cart in cartridges:
            for pat in patterns:
                for r, c, tag in layouts:
                    for combo in combo_products:
                        merged_defs = dict(extra_defines)
                        merged_defs.update(combo)

                        if is_ideal_pack({}, merged_defs):
                            base_d = {
                                "selected_cartridge_name": cart,
                                "packing_pattern": pat,
                                "box_rows": r,
                                "box_columns": c,
                            }
                            base_d.update(merged_defs)
                            unique_tiers = probe_ideal_tiers(
                                scad_cmd, backend_args, None, None, merged_defs, scad_path, base_defs=base_d
                            )
                            if unique_tiers:
                                print(f"{C_CYAN}Ideal fill enabled for {cart} {pat} {tag}: discovered {len(unique_tiers)} unique tier(s):{C_RESET}")
                                for ut in unique_tiers:
                                    print(f"  -> {ut['layer_str'].capitalize()} (Tier {ut['tier_idx']}): {ut['rows']}rx{ut['cols']}c ({ut['rounds']} rds/box)")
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
                                        "combo_defs": combo,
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
                            "combo_defs": combo,
                        })
    elif do_clean_manifest:
        pass
    elif do_retry:
        pass
    else:
        print(f"{C_RED}Error: Must provide cartridges and arrangements (via CLI or config file), or --preset.{C_RESET}", file=sys.stderr)
        parser.print_help()
        sys.exit(1)

    # Build job list
    out_root = Path(args.output_dir).resolve()
    log_dir = out_root / "_logs"

    if do_clean_manifest and not targets:
        manifest_path = out_root / "manifest.csv"
        existing_records = {}
        if manifest_path.is_file():
            try:
                with open(manifest_path, "r", encoding="utf-8", errors="replace") as f:
                    header_line = f.readline()
                    if header_line:
                        headers = [h.strip().strip('"') for h in header_line.split(",")]
                        for line in f:
                            if not line.strip():
                                continue
                            parts = [p.strip().strip('"') for p in re.split(r',(?=(?:[^"]*"[^"]*")*[^"]*$)', line.strip())]
                            if len(parts) >= 6:
                                rec = dict(zip(headers, parts))
                                k = rec.get("File") or rec.get("Name")
                                if k:
                                    existing_records[k] = rec
            except Exception as e:
                print(f"{C_YELLOW}Warning: Could not read existing manifest.csv: {e}{C_RESET}")

        pruned = {}
        for k, rec in existing_records.items():
            f_path = Path(rec.get("File", ""))
            if f_path.is_file():
                pruned[k] = rec
            else:
                found_in_zip = False
                curr = f_path.parent
                while curr and curr != out_root.parent and curr != curr.parent:
                    for z in curr.glob("*.zip"):
                        try:
                            with zipfile.ZipFile(z, "r") as zf:
                                if any(f_path.name in name for name in zf.namelist()):
                                    found_in_zip = True
                                    break
                        except Exception:
                            pass
                    if found_in_zip:
                        break
                    curr = curr.parent
                if found_in_zip:
                    pruned[k] = rec

        cleaned_count = len(existing_records) - len(pruned)
        with open(manifest_path, "w", encoding="utf-8") as f:
            f.write("Name,Cartridge,Pattern,Layout,Part,Rounds,Status,ExitCode,Bytes,Seconds,File,Fit,Watertight,Triangles,Timestamp,Source\n")
            sorted_records = sorted(
                pruned.values(),
                key=lambda x: (x.get("Cartridge", ""), x.get("Pattern", ""), x.get("Layout", ""), x.get("Part", ""), x.get("Name", ""))
            )
            for r in sorted_records:
                fit_val = f'"{r.get("Fit", "")}"' if r.get("Fit") else ""
                f.write(f'"{r.get("Name","")}","{r.get("Cartridge","")}","{r.get("Pattern","")}","{r.get("Layout","")}","{r.get("Part","")}",'
                        f'{r.get("Rounds","0")},"{r.get("Status","")}",{r.get("ExitCode","0")},{r.get("Bytes","0")},{r.get("Seconds","0")},'
                        f'"{r.get("File","")}",{fit_val},{r.get("Watertight","")},{r.get("Triangles","")},'
                        f'"{r.get("Timestamp","")}","{r.get("Source","")}"\n')
        print(f"{C_GREEN}Manifest cleaned: pruned {cleaned_count} missing record(s). Kept {len(pruned)} record(s).{C_RESET}")
        return
    job_list = []
    packages = {}  # Map: pkg_key -> { "type": "ideal"|"standard", "folder": Path, "zip_path": Path, "config_stem": str }
    unique_folders = set()

    for tgt in targets:
        cart_safe = safe_name(tgt["cartridge"])
        is_ideal = tgt.get("is_ideal", False)
        combo_defs = tgt.get("combo_defs", {})

        # Determine subfolder for custom combinations
        has_latch = True
        subfolder_parts = []
        if "locking_latch_enable" in combo_defs:
            l_val = combo_defs["locking_latch_enable"]
            has_latch = str(l_val).strip().lower() in ("true", "1")
            subfolder_parts.append("with_latches" if has_latch else "no_latches")
        elif "locking_latch_enable" in extra_defines:
            l_val = extra_defines["locking_latch_enable"]
            has_latch = str(l_val).strip().lower() in ("true", "1")
            subfolder_parts.append("with_latches" if has_latch else "no_latches")
        elif "locking_latch_enable" in tgt.get("preset_defs", {}):
            l_val = tgt["preset_defs"]["locking_latch_enable"]
            has_latch = str(l_val).strip().lower() in ("true", "1")

        for ck, cv in combo_defs.items():
            if ck != "locking_latch_enable":
                subfolder_parts.append(f"{safe_name(ck)}_{safe_name(cv)}")

        combo_subfolder = "_".join(subfolder_parts) if subfolder_parts else None

        # Determine directory structure and packaging
        if is_ideal:
            pack_slug = safe_name(tgt["preset_name"]) if tgt.get("preset_name") else f"{tgt['pattern']}_{tgt['base_rows']}rx{tgt['base_cols']}c"
            pack_folder = pack_slug if pack_slug.lower().startswith("ideal_") else f"ideal_pack_{pack_slug}"
            layer_sub = f"{tgt['layer_str']}_{tgt['tag']}"
            stem_prefix = f"{cart_safe}_{tgt['pattern']}_{tgt['layer_str']}_{tgt['tag']}"

            # Directory split for latches/combinations is moved outside the ideal pack folder
            if combo_subfolder:
                ideal_pack_root = out_root / cart_safe / combo_subfolder / pack_folder
            else:
                ideal_pack_root = out_root / cart_safe / pack_folder

            sub_dir = ideal_pack_root / layer_sub

            # Full string of config details for ideal pack archive and previews
            config_stem = f"{cart_safe}_{tgt['pattern']}_{pack_folder}"
            if combo_subfolder:
                config_stem += f"_{combo_subfolder}"

            zip_path = ideal_pack_root.parent / f"{config_stem}.zip"
            preview_file = ideal_pack_root.parent / f"{config_stem}_{tgt['layer_str']}_{tgt['tag']}.png"
            preview_job_name = f"{config_stem}_{tgt['layer_str']}_{tgt['tag']}_preview"
            rel_zip_name = f"{layer_sub}/{stem_prefix}"

            pkg_key = ("ideal", str(ideal_pack_root))
            if pkg_key not in packages:
                packages[pkg_key] = {
                    "type": "ideal",
                    "folder": ideal_pack_root,
                    "zip_path": zip_path,
                    "config_stem": config_stem,
                }
        else:
            stem_prefix = f"{cart_safe}_{tgt['pattern']}_{tgt['tag']}"
            base_dir = out_root / cart_safe / f"{tgt['pattern']}_{tgt['tag']}"
            sub_dir = base_dir / combo_subfolder if combo_subfolder else base_dir

            # Full string of config details for standard box archive and previews
            config_stem = f"{cart_safe}_{tgt['pattern']}_{tgt['tag']}"
            if combo_subfolder:
                config_stem += f"_{combo_subfolder}"

            zip_path = sub_dir.parent / f"{config_stem}.zip"
            preview_file = sub_dir.parent / f"{config_stem}.png"
            preview_job_name = f"{config_stem}_preview"
            rel_zip_name = stem_prefix

            pkg_key = ("standard", str(sub_dir))
            if pkg_key not in packages:
                packages[pkg_key] = {
                    "type": "standard",
                    "folder": sub_dir,
                    "zip_path": zip_path,
                    "config_stem": config_stem,
                }

        unique_folders.add(sub_dir)

        # Base SCAD definitions for this target
        base_defs = {}
        if tgt["preset_defs"]:
            base_defs.update(tgt["preset_defs"])
        base_defs.update({
            "selected_cartridge_name": tgt["cartridge"],
            "packing_pattern": tgt["pattern"],
            "box_rows": tgt.get("base_rows", tgt["rows"]),
            "box_columns": tgt.get("base_cols", tgt["cols"]),
            "strict_checks": args.strict,
        })
        if "ideal_fill_tier" in tgt:
            base_defs["ideal_fill_tier"] = tgt["ideal_fill_tier"]
        base_defs.update(extra_defines)
        base_defs.update(combo_defs)

        # Queue 3D Preview PNG Render job if requested
        # Preview PNG is placed in parent directory to sit alongside the .zip archive
        if do_preview:
            preview_log = log_dir / f"{preview_job_name}.log"
            p_cmd = list(scad_cmd)
            p_cmd.extend(backend_args)
            p_cmd.extend(["--imgsize=1920,1080", "--colorscheme=Cornfield"])
            preview_defs = dict(base_defs)
            preview_defs["render_part"] = "assembly_preview"
            for k, v in preview_defs.items():
                p_cmd.extend(["-D", f"{k}={scad_literal(v)}"])
            p_cmd.extend(["-o", str(preview_file), str(scad_path)])

            job_list.append({
                "name": preview_job_name,
                "cartridge": tgt["cartridge"],
                "pattern": tgt["pattern"],
                "layout": f"{tgt['layer_str']}_{tgt['tag']}" if is_ideal else tgt["tag"],
                "part": "preview_png",
                "rounds": tgt["rows"] * tgt["cols"],
                "out": str(preview_file),
                "log": str(preview_log),
                "cmd": p_cmd,
                "is_preview": True,
                "crop_preview": crop_preview,
                "crop_padding": crop_padding,
                "check_manifold": False,
                "zip_path": None,
                "pkg_key": pkg_key,
            })

        # Queue mesh part export jobs
        for p in part_table:
            # If latches are disabled, substitute lid_pip -> lid_no_backing and skip latches
            eff_part = p
            if not has_latch:
                if p.get("requires_latch", False):
                    if p["key"] == "lid_pip":
                        if "lid_no_backing" in [x["key"] for x in part_table]:
                            continue
                        eff_part = part_map.get("lid_no_backing", p)
                    else:
                        continue

            out_file = sub_dir / f"{stem_prefix}_{eff_part['key']}.{ext}"
            log_file = log_dir / f"{stem_prefix}_{eff_part['key']}.log"
            if combo_subfolder:
                log_file = log_dir / f"{stem_prefix}_{safe_name(combo_subfolder)}_{eff_part['key']}.log"

            defs = dict(base_defs)
            defs.update({
                "render_part": eff_part["render"],
                "text_backing_box": eff_part["box_back"],
                "text_backing_lid": eff_part["lid_back"],
            })

            cmd = list(scad_cmd)
            cmd.extend(backend_args)
            if args.hardwarnings:
                cmd.append("--hardwarnings")
            cmd.extend(["--export-format", args.format])

            for k, v in defs.items():
                cmd.extend(["-D", f"{k}={scad_literal(v)}"])

            cmd.extend(["-o", str(out_file), str(scad_path)])

            part_zip_name = f"{layer_sub}/{out_file.name}" if is_ideal else out_file.name

            job_list.append({
                "name": f"{stem_prefix}_{eff_part['key']}",
                "cartridge": tgt["cartridge"],
                "pattern": tgt["pattern"],
                "layout": f"{tgt['layer_str']}_{tgt['tag']}" if is_ideal else tgt["tag"],
                "part": eff_part["key"],
                "rounds": tgt["rows"] * tgt["cols"],
                "out": str(out_file),
                "log": str(log_file),
                "cmd": cmd,
                "is_preview": False,
                "check_manifold": args.check_manifold,
                "repair_mesh": do_repair,
                "zip_path": zip_path,
                "arcname_in_zip": part_zip_name,
                "pkg_key": pkg_key,
            })

    # Handle --retry flag: filter planned jobs or reload failed jobs from last batch
    failed_state_path = out_root / ".last_failed.json"
    if not failed_state_path.is_file():
        alt_path = Path("./stl/.last_failed.json").resolve()
        if alt_path.is_file():
            failed_state_path = alt_path

    if do_retry:
        if not targets:
            # Standalone retry mode: reload failed jobs and packages from .last_failed.json
            if failed_state_path.is_file():
                try:
                    with open(failed_state_path, "r", encoding="utf-8") as f:
                        f_data = json.load(f)
                    failed_jobs_raw = f_data.get("failed_jobs", [])
                    job_list = []
                    for j in failed_jobs_raw:
                        pk = tuple(j["pkg_key"]) if j.get("pkg_key") else None
                        job_list.append({
                            "name": j["name"],
                            "cartridge": j["cartridge"],
                            "pattern": j["pattern"],
                            "layout": j["layout"],
                            "part": j["part"],
                            "rounds": j["rounds"],
                            "out": j["out"],
                            "log": j["log"],
                            "cmd": j["cmd"],
                            "is_preview": j.get("is_preview", False),
                            "crop_preview": j.get("crop_preview", True),
                            "crop_padding": j.get("crop_padding", 30),
                            "check_manifold": j.get("check_manifold", True),
                            "repair_mesh": j.get("repair_mesh", False),
                            "zip_path": Path(j["zip_path"]) if j.get("zip_path") else None,
                            "arcname_in_zip": j.get("arcname_in_zip"),
                            "pkg_key": pk,
                        })
                    for k_str, pkg in f_data.get("packages", {}).items():
                        parts = k_str.split("::", 1)
                        pk = (parts[0], parts[1]) if len(parts) == 2 else (pkg["type"], pkg["folder"])
                        packages[pk] = {
                            "type": pkg["type"],
                            "folder": Path(pkg["folder"]),
                            "zip_path": Path(pkg["zip_path"]),
                            "config_stem": pkg["config_stem"],
                        }
                    print(f"{C_CYAN}--retry: Loaded {len(job_list)} failed export(s) from last batch ({failed_state_path.name}){C_RESET}")
                except Exception as ex:
                    print(f"{C_RED}Error loading {failed_state_path}: {ex}{C_RESET}")
                    return

            if not job_list:
                # Fallback to checking manifest.csv
                manifest_path = out_root / "manifest.csv"
                fail_cnt_csv = 0
                if manifest_path.is_file():
                    try:
                        with open(manifest_path, "r", encoding="utf-8", errors="replace") as f:
                            for line in f:
                                if ",FAILED," in line or ",TIMEOUT," in line:
                                    fail_cnt_csv += 1
                    except Exception:
                        pass
                if fail_cnt_csv > 0:
                    print(f"{C_YELLOW}No .last_failed.json found, but {fail_cnt_csv} failed export(s) were found in manifest.csv.{C_RESET}")
                    print(f"{C_YELLOW}Please specify your export command with --retry added (e.g. ./export_ammoboxes.py --preset <preset> --retry).{C_RESET}")
                else:
                    print(f"{C_GREEN}No failed exports found from the last batch. Nothing to retry!{C_RESET}")
                return
        else:
            # Targets were specified with --retry (filter planned job_list down to only failed jobs)
            failed_target_outs = set()
            failed_target_names = set()

            if failed_state_path.is_file():
                try:
                    with open(failed_state_path, "r", encoding="utf-8") as f:
                        f_data = json.load(f)
                    for fj in f_data.get("failed_jobs", []):
                        if "out" in fj:
                            failed_target_outs.add(fj["out"])
                        if "name" in fj:
                            failed_target_names.add(fj["name"])
                except Exception:
                    pass

            if not failed_target_outs and not failed_target_names:
                manifest_path = out_root / "manifest.csv"
                if manifest_path.is_file():
                    try:
                        with open(manifest_path, "r", encoding="utf-8", errors="replace") as f:
                            h_line = f.readline()
                            if h_line:
                                headers = [h.strip().strip('"') for h in h_line.split(",")]
                                for line in f:
                                    parts = [p.strip().strip('"') for p in re.split(r',(?=(?:[^"]*"[^"]*")*[^"]*$)', line.strip())]
                                    if len(parts) >= 7:
                                        rec = dict(zip(headers, parts))
                                        if rec.get("Status") in ["FAILED", "TIMEOUT"]:
                                            if rec.get("File"):
                                                failed_target_outs.add(rec["File"])
                                            if rec.get("Name"):
                                                failed_target_names.add(rec["Name"])
                    except Exception:
                        pass

            orig_len = len(job_list)
            job_list = [
                j for j in job_list
                if str(j["out"]) in failed_target_outs or j["name"] in failed_target_names
            ]
            if not job_list:
                print(f"{C_GREEN}None of the planned {orig_len} export(s) failed in the last batch. Nothing to retry!{C_RESET}")
                return
            print(f"{C_CYAN}--retry: Filtered {orig_len} planned export(s) down to {len(job_list)} that failed in the last batch.{C_RESET}")

    total_jobs = len(job_list)
    pkg_count = len(packages)
    tier_desc = f"{len(targets)} target tier(s)" if targets else "retried batch"
    print(f"\nPlanned : {total_jobs} job(s) across {tier_desc} and {pkg_count} package(s).")
    print(f"Output  : {out_root}\n")

    if args.dry_run:
        for j in job_list:
            print(" ".join(j["cmd"]))
        return

    # Execute jobs with thread pool
    results = []
    pending_jobs = []

    for j in job_list:
        already_done = False
        skip_reason = "(exists)"
        size = 0
        min_thresh = 500 if j.get("is_preview") else 300

        if not is_overwrite and not do_retry:
            if os.path.isfile(j["out"]):
                size = os.path.getsize(j["out"])
                if size >= min_thresh:
                    already_done = True
            elif do_zip and j.get("zip_path") and j["zip_path"].is_file():
                try:
                    with zipfile.ZipFile(j["zip_path"], "r") as zf:
                        target_filename = j.get("arcname_in_zip") or Path(j["out"]).name
                        if target_filename in zf.namelist():
                            zinfo = zf.getinfo(target_filename)
                            if zinfo.file_size >= min_thresh:
                                size = zinfo.file_size
                                already_done = True
                                skip_reason = f"(archived in {j['zip_path'].name})"
                except Exception:
                    pass

        if already_done:
            idx = len(results) + 1
            print(f"[{idx:4d}/{total_jobs}] {C_CYAN}SKIP   {C_RESET} {size:9,d} B  {j['name']} {skip_reason}")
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
                "manifold": None,
            })
        else:
            pending_jobs.append(j)

    start_wall = time.time()
    final_results = {}
    current_run_jobs = list(pending_jobs)
    attempt = 1
    max_attempts = max(1, max_retries + 1)

    while current_run_jobs and attempt <= max_attempts:
        if attempt > 1:
            retry_round = attempt - 1
            print(f"\n{C_YELLOW}{C_BOLD}Retrying {len(current_run_jobs)} failed export(s) (attempt {attempt}/{max_attempts}, retry {retry_round}/{max_retries})...{C_RESET}\n")
            time.sleep(1.0)

        next_failed_jobs = []

        with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, args.jobs)) as executor:
            future_to_job = {executor.submit(run_job, j): j for j in current_run_jobs}
            for future in concurrent.futures.as_completed(future_to_job):
                res = future.result()
                j = res["job"]

                is_failed = (res["status"] in ["FAILED", "TIMEOUT"] or res["exit_code"] != 0)

                if attempt == 1:
                    idx = len(results) + len(final_results) + 1
                    prefix = f"[{idx:4d}/{total_jobs}]"
                else:
                    retry_round = attempt - 1
                    prefix = f"[RETRY {retry_round}/{max_retries}]"

                color = C_GREEN if res["status"] == "OK" else (C_YELLOW if res["status"] == "EMPTY" else C_RED)
                m_info = ""
                if res.get("manifold") and res["manifold"].get("valid"):
                    mf = res["manifold"]
                    if mf.get("repaired"):
                        m_info = f" {C_GREEN}[repaired 2-manifold: {mf['triangles']:,} tris]{C_RESET}"
                    elif mf["is_watertight"]:
                        m_info = f" {C_GRAY}[2-manifold: {mf['triangles']:,} tris]{C_RESET}"
                    else:
                        m_info = f" {C_YELLOW}[holes:{mf['boundary_edges']}, non-manifold:{mf['non_manifold_edges']}]{C_RESET}"

                print(f"{prefix} {color}{res['status']:<7}{C_RESET} {res['size']:9,d} B  {j['name']} ({res['seconds']}s){m_info}")

                if res["status"] == "EMPTY":
                    print(f"           {C_YELLOW}-> No geometry. Check backing parameters or rail clearance.{C_RESET}")
                elif res["status"] == "FAILED":
                    for ln in res["tail_err"]:
                        print(f"           {C_RED}{ln}{C_RESET}")

                if is_failed:
                    if attempt < max_attempts:
                        next_failed_jobs.append(j)
                    else:
                        final_results[j["out"]] = res
                else:
                    final_results[j["out"]] = res

        current_run_jobs = next_failed_jobs
        attempt += 1

    for j in pending_jobs:
        if j["out"] in final_results:
            res = final_results[j["out"]]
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
                "manifold": res.get("manifold"),
            })

    total_wall = time.time() - start_wall

    now_iso = datetime.now(timezone.utc).isoformat(timespec="seconds")
    src_label = args.preset[0] if (args.preset and len(args.preset) == 1) else (Path(args.config).name if args.config else "CLI")

    # Final failed jobs check across this run
    failed_jobs_final = [
        j for j in pending_jobs
        if final_results.get(j["out"], {}).get("status") in ["FAILED", "TIMEOUT"]
    ]

    failed_state_path = out_root / ".last_failed.json"
    if failed_jobs_final:
        failed_save_data = {
            "timestamp": now_iso,
            "source": src_label,
            "out_root": str(out_root),
            "failed_jobs": [
                {
                    "name": j["name"],
                    "cartridge": j["cartridge"],
                    "pattern": j["pattern"],
                    "layout": j["layout"],
                    "part": j["part"],
                    "rounds": j["rounds"],
                    "out": str(j["out"]),
                    "log": str(j["log"]),
                    "cmd": j["cmd"],
                    "is_preview": j.get("is_preview", False),
                    "crop_preview": j.get("crop_preview", True),
                    "crop_padding": j.get("crop_padding", 30),
                    "check_manifold": j.get("check_manifold", True),
                    "repair_mesh": j.get("repair_mesh", False),
                    "zip_path": str(j["zip_path"]) if j.get("zip_path") else None,
                    "arcname_in_zip": j.get("arcname_in_zip"),
                    "pkg_key": list(j["pkg_key"]) if j.get("pkg_key") else None,
                }
                for j in failed_jobs_final
            ],
            "packages": {
                f"{k[0]}::{k[1]}": {
                    "type": pkg["type"],
                    "folder": str(pkg["folder"]),
                    "zip_path": str(pkg["zip_path"]),
                    "config_stem": pkg["config_stem"],
                }
                for k, pkg in packages.items()
                if any(j.get("pkg_key") == k for j in failed_jobs_final)
            }
        }
        try:
            with open(failed_state_path, "w", encoding="utf-8") as f:
                json.dump(failed_save_data, f, indent=2)
            rel_f = failed_state_path.relative_to(out_root) if failed_state_path.is_relative_to(out_root) else failed_state_path
            print(f"\n{C_YELLOW}Recorded {len(failed_jobs_final)} failed export(s) to {rel_f}. Use --retry to re-run only these.{C_RESET}")
        except Exception as ex:
            print(f"{C_YELLOW}Warning: Could not save failure state: {ex}{C_RESET}")
    else:
        if failed_state_path.is_file():
            try:
                failed_state_path.unlink()
                print(f"\n{C_GREEN}All exports succeeded. Cleared failure record ({failed_state_path.name}).{C_RESET}")
            except Exception:
                pass

    # Generate package-local manifest.json for each package before archiving
    for pkg_key, pkg in packages.items():
        folder = pkg["folder"]
        if not folder.is_dir():
            continue
        pkg_manifest = {
            "name": pkg["config_stem"],
            "type": pkg["type"],
            "timestamp": now_iso,
            "source": src_label,
            "archive": pkg["zip_path"].name,
            "files": [p.name for p in sorted(folder.glob("*.*")) if p.suffix not in [".zip", ".png"] and p.name != "manifest.json"],
        }
        try:
            with open(folder / "manifest.json", "w", encoding="utf-8") as jf:
                json.dump(pkg_manifest, jf, indent=2)
        except Exception as e:
            print(f"{C_YELLOW}Warning: Could not write {folder}/manifest.json: {e}{C_RESET}")

    # Write / Upsert CSV manifest
    manifest_path = out_root / "manifest.csv"
    existing_records = {}
    if manifest_path.is_file():
        try:
            with open(manifest_path, "r", encoding="utf-8", errors="replace") as f:
                header_line = f.readline()
                if header_line:
                    headers = [h.strip().strip('"') for h in header_line.split(",")]
                    for line in f:
                        if not line.strip():
                            continue
                        parts = [p.strip().strip('"') for p in re.split(r',(?=(?:[^"]*"[^"]*")*[^"]*$)', line.strip())]
                        if len(parts) >= 6:
                            rec = dict(zip(headers, parts))
                            k = rec.get("File") or rec.get("Name")
                            if k:
                                existing_records[k] = rec
        except Exception as e:
            print(f"{C_YELLOW}Warning: Could not read existing manifest.csv: {e}{C_RESET}")

    # Prune records whose files are gone if clean_manifest requested
    if do_clean_manifest:
        pruned = {}
        for k, rec in existing_records.items():
            f_path = Path(rec.get("File", ""))
            if f_path.is_file():
                pruned[k] = rec
            else:
                found_in_zip = False
                curr = f_path.parent
                while curr and curr != out_root.parent and curr != curr.parent:
                    for z in curr.glob("*.zip"):
                        try:
                            with zipfile.ZipFile(z, "r") as zf:
                                if any(f_path.name in name for name in zf.namelist()):
                                    found_in_zip = True
                                    break
                        except Exception:
                            pass
                    if found_in_zip:
                        break
                    curr = curr.parent
                if found_in_zip:
                    pruned[k] = rec
        cleaned_count = len(existing_records) - len(pruned)
        if cleaned_count > 0:
            print(f"Manifest: pruned {cleaned_count} missing record(s).")
        existing_records = pruned

    # Upsert current batch results
    for r in results:
        f_key = str(r["file"])
        prev_rec = existing_records.get(f_key, {})

        fit_str = r["fit"] if r["fit"] else prev_rec.get("Fit", "")
        wt_str = ""
        tri_str = ""
        if r.get("manifold") and r["manifold"].get("valid"):
            wt_str = "true" if r["manifold"]["is_watertight"] else "false"
            tri_str = str(r["manifold"]["triangles"])
        elif prev_rec.get("Watertight"):
            wt_str = prev_rec["Watertight"]
            tri_str = prev_rec.get("Triangles", "")
        elif r["status"] == "SKIPPED" and Path(f_key).is_file() and not Path(f_key).name.endswith(".png"):
            # Backfill topology check for existing STL if missing
            m_res = check_stl_manifold(Path(f_key))
            if m_res and m_res.get("valid"):
                wt_str = "true" if m_res["is_watertight"] else "false"
                tri_str = str(m_res["triangles"])

        rec_status = r["status"]
        if rec_status == "SKIPPED" and prev_rec.get("Status") and prev_rec["Status"] != "SKIPPED":
            rec_status = prev_rec["Status"]

        rec_time = prev_rec.get("Timestamp") if r["status"] == "SKIPPED" and prev_rec.get("Timestamp") else now_iso
        rec_src = prev_rec.get("Source") if r["status"] == "SKIPPED" and prev_rec.get("Source") else src_label

        existing_records[f_key] = {
            "Name": r["name"],
            "Cartridge": r["cartridge"],
            "Pattern": r["pattern"],
            "Layout": r["layout"],
            "Part": r["part"],
            "Rounds": str(r["rounds"]),
            "Status": rec_status,
            "ExitCode": str(r["exit_code"]) if r["status"] != "SKIPPED" else prev_rec.get("ExitCode", "0"),
            "Bytes": str(r["bytes"]),
            "Seconds": str(r["seconds"]) if r["status"] != "SKIPPED" else prev_rec.get("Seconds", "0"),
            "File": str(r["file"]),
            "Fit": fit_str,
            "Watertight": wt_str,
            "Triangles": tri_str,
            "Timestamp": rec_time,
            "Source": rec_src,
        }

    # Write sorted master catalog
    with open(manifest_path, "w", encoding="utf-8") as f:
        f.write("Name,Cartridge,Pattern,Layout,Part,Rounds,Status,ExitCode,Bytes,Seconds,File,Fit,Watertight,Triangles,Timestamp,Source\n")
        sorted_records = sorted(
            existing_records.values(),
            key=lambda x: (x.get("Cartridge", ""), x.get("Pattern", ""), x.get("Layout", ""), x.get("Part", ""), x.get("Name", ""))
        )
        for r in sorted_records:
            fit_val = f'"{r.get("Fit", "")}"' if r.get("Fit") else ""
            f.write(f'"{r.get("Name","")}","{r.get("Cartridge","")}","{r.get("Pattern","")}","{r.get("Layout","")}","{r.get("Part","")}",'
                    f'{r.get("Rounds","0")},"{r.get("Status","")}",{r.get("ExitCode","0")},{r.get("Bytes","0")},{r.get("Seconds","0")},'
                    f'"{r.get("File","")}",{fit_val},{r.get("Watertight","")},{r.get("Triangles","")},'
                    f'"{r.get("Timestamp","")}","{r.get("Source","")}"\n')

    # Bundle each unique configuration into a .zip archive if requested
    if do_zip:
        print(f"\n{C_BOLD}Creating .zip packages for exported configurations...{C_RESET}")
        for pkg_key, pkg in sorted(packages.items(), key=lambda x: str(x[1]["zip_path"])):
            folder = pkg["folder"]
            zip_path = pkg["zip_path"]
            pkg_type = pkg["type"]

            if not folder.is_dir():
                continue

            if pkg_type == "ideal":
                # Ideal pack: recursively archive all layer parts, preserving folder structure
                items_to_zip = [
                    p for p in sorted(folder.rglob("*"))
                    if p.is_file() and p.suffix not in [".zip", ".png"]
                ]
                if not items_to_zip:
                    continue
                with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
                    for item in items_to_zip:
                        arcname = str(item.relative_to(folder))
                        zf.write(item, arcname=arcname)
            else:
                # Standard box: archive all parts flat in package
                items_to_zip = [
                    item for item in sorted(folder.glob("*"))
                    if item.is_file() and item.suffix not in [".zip", ".png"]
                ]
                if not items_to_zip:
                    continue
                with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
                    for item in items_to_zip:
                        zf.write(item, arcname=item.name)

            zip_size = zip_path.stat().st_size
            print(f"  {C_GREEN}ZIP{C_RESET} {zip_size:9,d} B  {zip_path.relative_to(out_root)}")

            if do_delete_after_zip:
                try:
                    # Verify zip integrity before deleting source files
                    with zipfile.ZipFile(zip_path, "r") as test_zf:
                        bad_file = test_zf.testzip()
                        if bad_file is not None:
                            print(f"  {C_RED}ERROR{C_RESET} Archive corruption detected in {bad_file}; retaining {folder.name}/", file=sys.stderr)
                            continue

                    if folder != out_root and folder != folder.parent and folder.is_dir():
                        shutil.rmtree(folder)
                        print(f"  {C_CYAN}DEL{C_RESET} Cleaned source folder: {folder.relative_to(out_root)}")
                except Exception as del_err:
                    print(f"  {C_YELLOW}Warning: Could not remove source folder {folder}: {del_err}{C_RESET}", file=sys.stderr)

    ok_cnt = sum(1 for r in results if r["status"] == "OK")
    empty_cnt = sum(1 for r in results if r["status"] == "EMPTY")
    fail_cnt = sum(1 for r in results if r["status"] in ["FAILED", "TIMEOUT"])
    skip_cnt = sum(1 for r in results if r["status"] == "SKIPPED")

    print("\n" + "═" * 60)
    print(f"  OK: {ok_cnt}   Empty: {empty_cnt}   Failed: {fail_cnt}   Skipped: {skip_cnt}   in {total_wall:.1f}s")
    print(f"  Manifest : {manifest_path}")
    print(f"  Logs     : {log_dir}")
    print("═" * 60)

    if fail_cnt > 0:
        sys.exit(1)


if __name__ == "__main__":
    main()
