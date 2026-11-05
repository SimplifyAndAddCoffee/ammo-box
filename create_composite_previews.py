#!/usr/bin/env python3
"""
create_composite_previews.py — Generate high-resolution composite preview images
for Thingiverse uploads featuring a prominent main model view with a representative
selection of configurations along the left and bottom periphery.
Text is strictly limited to the caliber and "Ammo Boxes".
"""

from PIL import Image, ImageDraw, ImageFont, ImageChops
from pathlib import Path

FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

def autocrop_cornfield(img: Image.Image, bg_rgb=(255, 255, 229), threshold=8, padding=12) -> Image.Image:
    """Crop away uniform OpenSCAD cornfield background margins."""
    rgb_img = img.convert("RGB")
    bg = Image.new("RGB", rgb_img.size, bg_rgb)
    diff = ImageChops.difference(rgb_img, bg)
    gray = diff.convert("L").point(lambda p: 255 if p > threshold else 0)
    bbox = gray.getbbox()
    if not bbox:
        return img
    x0 = max(0, bbox[0] - padding)
    y0 = max(0, bbox[1] - padding)
    x1 = min(img.width, bbox[2] + padding)
    y1 = min(img.height, bbox[3] + padding)
    return img.crop((x0, y0, x1, y1))

def draw_card(canvas: Image.Image, bbox: tuple, img_path: str, border_color: tuple, border_width: int, is_main: bool = False):
    """Draw a rounded cornfield card and center the autocropped 3D render inside."""
    x0, y0, x1, y1 = bbox
    w = x1 - x0
    h = y1 - y0
    card = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(card)
    radius = 16 if is_main else 12
    draw.rounded_rectangle([(0, 0), (w - 1, h - 1)], radius=radius, fill=(255, 255, 229), outline=border_color, width=border_width)

    p = Path(img_path)
    if p.is_file():
        with Image.open(p) as raw_img:
            cropped = autocrop_cornfield(raw_img)
            cw, ch = cropped.size
            pad = 28 if is_main else 14
            max_w = w - 2 * pad
            max_h = h - 2 * pad
            scale = min(max_w / cw, max_h / ch)
            tw = max(1, int(cw * scale))
            th = max(1, int(ch * scale))
            scaled = cropped.resize((tw, th), Image.Resampling.LANCZOS)
            px = (w - tw) // 2
            py = (h - th) // 2
            card.paste(scaled, (px, py), scaled.convert("RGBA"))
    canvas.paste(card, (x0, y0), card)

def render_composite(
    output_path: Path,
    caliber_title: str,
    accent_color: tuple,
    main_img_path: str,
    left_img_paths: list = None,
    bottom_img_paths: list = None,
    canvas_w=2400,
    canvas_h=1350
):
    """
    Renders an uncluttered composite hero image:
    - Minimal title header: "<Caliber> Ammo Boxes"
    - If 7 cards provided (1 main + 2 left + 4 bottom): standard layout
    - If 2 cards provided: side-by-side dual hero cards
    - If 1 card provided: large centered hero card
    """
    left_img_paths = left_img_paths or []
    bottom_img_paths = bottom_img_paths or []

    canvas = Image.new("RGB", (canvas_w, canvas_h), (20, 24, 33)) # Dark Slate
    draw = ImageDraw.Draw(canvas)

    # Clean Header
    draw.rectangle([(0, 0), (canvas_w, 110)], fill=(28, 33, 44))
    draw.line([(0, 110), (canvas_w, 110)], fill=accent_color, width=4)

    f_title = ImageFont.truetype(FONT_BOLD, 52)
    header_text = f"{caliber_title} Ammo Boxes"
    draw.text((canvas_w // 2, 55), header_text, fill=(255, 255, 255), font=f_title, anchor="mm")

    # Collect all unique valid images in order
    all_imgs = []
    if main_img_path and Path(main_img_path).is_file():
        all_imgs.append(main_img_path)
    for p in (left_img_paths + bottom_img_paths):
        if p and Path(p).is_file() and p not in all_imgs:
            all_imgs.append(p)

    c_border = (180, 185, 170)

    if len(all_imgs) == 1:
        # Single centered grand hero card
        draw_card(canvas, (180, 150, 2220, 1300), all_imgs[0], accent_color, 4, is_main=True)
    elif len(all_imgs) == 2:
        # Dual side-by-side hero cards
        draw_card(canvas, (50, 150, 1180, 1300), all_imgs[0], accent_color, 4, is_main=True)
        draw_card(canvas, (1220, 150, 2350, 1300), all_imgs[1], accent_color, 4, is_main=True)
    else:
        # Standard multi-card layout (1 main + peripherals)
        draw_card(canvas, (570, 130, 2370, 960), main_img_path, accent_color, 4, is_main=True)

        left_boxes = [
            (30, 130, 550, 535),
            (30, 555, 550, 960),
        ]
        for i, path in enumerate(left_img_paths[:2]):
            if path and Path(path).is_file():
                draw_card(canvas, left_boxes[i], path, c_border, 2)

        bottom_boxes = [
            (30, 980, 600, 1320),
            (620, 980, 1190, 1320),
            (1210, 980, 1780, 1320),
            (1800, 980, 2370, 1320),
        ]
        for i, path in enumerate(bottom_img_paths[:4]):
            if path and Path(path).is_file():
                draw_card(canvas, bottom_boxes[i], path, c_border, 2)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(output_path, "PNG", quality=95)
    print(f"Generated clean composite preview: {output_path}")

def main():
    base_dir = Path("/media/e/4d76de15-c883-421e-9720-5d0a849d45d3/projects/Slop")

    # 1. .45 Colt
    render_composite(
        output_path=base_dir / "stl/45_Colt/45_Colt_composite_preview.png",
        caliber_title=".45 Colt",
        accent_color=(235, 175, 55), # Amber Gold
        main_img_path=str(base_dir / "stl/45_Colt/45_Colt_hex_11rx12c.png"),
        left_img_paths=[
            str(base_dir / "stl/45_Colt/45_Colt_hex_9rx10c.png"),
        ],
        bottom_img_paths=[]
    )

    # 2. .454 Casull
    render_composite(
        output_path=base_dir / "stl/454_Casull/454_Casull_composite_preview.png",
        caliber_title=".454 Casull",
        accent_color=(229, 57, 53), # Crimson Red
        main_img_path=str(base_dir / "stl/454_Casull/454_Casull_hex_11rx12c.png"),
        left_img_paths=[],
        bottom_img_paths=[]
    )

    # 3. .460 S&W Magnum
    render_composite(
        output_path=base_dir / "stl/460_S_W_Magnum/460_S_W_Magnum_composite_preview.png",
        caliber_title=".460 S&W Magnum",
        accent_color=(41, 182, 246), # Cobalt Blue
        main_img_path=str(base_dir / "stl/460_S_W_Magnum/460_S_W_Magnum_hex_11rx12c.png"),
        left_img_paths=[
            str(base_dir / "stl/460_S_W_Magnum/460_S_W_Magnum_hex_5rx6c.png"),
        ],
        bottom_img_paths=[]
    )

    # 4. 9x19mm
    render_composite(
        output_path=base_dir / "stl/9x19mm/9x19mm_composite_preview.png",
        caliber_title="9x19mm",
        accent_color=(75, 145, 235), # Steel Blue
        main_img_path=str(base_dir / "stl/9x19mm/hex_5rx10c/9x19mm_hex_5rx10c_with_latches.png"),
        left_img_paths=[
            str(base_dir / "stl/9x19mm/hex_5rx10c/9x19mm_hex_5rx10c_no_latches.png"),
            str(base_dir / "stl/9x19mm/square_5rx10c/9x19mm_square_5rx10c_no_latches.png"),
        ],
        bottom_img_paths=[
            str(base_dir / "stl/9x19mm/square_5rx10c/9x19mm_square_5rx10c_with_latches.png"),
            str(base_dir / "stl/9x19mm/hex_10rx10c/9x19mm_hex_10rx10c_with_latches.png"),
            str(base_dir / "stl/9x19mm/square_10rx10c/9x19mm_square_10rx10c_with_latches.png"),
            str(base_dir / "stl/9x19mm/with_latches/9x19mm_hex_ideal_pack_9mm_hf30_with_latches_layer0_7rx10c.png"),
        ]
    )

    # 5. 12 Gauge
    render_composite(
        output_path=base_dir / "stl/12_Gauge_2.75in/12_Gauge_2.75in_composite_preview.png",
        caliber_title="12 Gauge",
        accent_color=(235, 95, 45), # Shotshell Orange
        main_img_path=str(base_dir / "stl/12_Gauge_2.75in/square_5rx5c/12_Gauge_2.75in_square_5rx5c_with_latches.png"),
        left_img_paths=[
            str(base_dir / "stl/12_Gauge_2.75in/square_5rx5c/12_Gauge_2.75in_square_5rx5c_no_latches.png"),
            str(base_dir / "stl/12_Gauge_2.75in/hex_5rx5c/12_Gauge_2.75in_hex_5rx5c_no_latches.png"),
        ],
        bottom_img_paths=[
            str(base_dir / "stl/12_Gauge_2.75in/hex_5rx5c/12_Gauge_2.75in_hex_5rx5c_with_latches.png"),
            str(base_dir / "stl/12_Gauge_2.75in/12_Gauge_2.75in_hex_4rx10c.png"),
            str(base_dir / "stl/12_Gauge_2.75in/12_Gauge_2.75in_hex_7rx9c.png"),
            str(base_dir / "stl/12_Gauge_2.75in/hex_10rx10c/12_Gauge_2.75in_hex_10rx10c_with_latches.png"),
        ]
    )

    # 6. .357 Magnum
    render_composite(
        output_path=base_dir / "stl/357_Magnum/357_Magnum_composite_preview.png",
        caliber_title=".357 Magnum",
        accent_color=(255, 193, 7), # Amber Gold
        main_img_path=str(base_dir / "stl/357_Magnum/357_Magnum_hex_10rx10c_with_latches.png"),
        left_img_paths=[
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_10rx10c_no_latches.png"),
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_7rx10c_m19a1_no_latches.png"),
        ],
        bottom_img_paths=[
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_7rx10c_m19a1_with_latches.png"),
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_8rx11c_m2a2_with_latches.png"),
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_hf30_ideal_pack_layer0_6rx8c.png"),
            str(base_dir / "stl/357_Magnum/357_Magnum_hex_hf30_ideal_pack_layers1-2_7rx9c.png"),
        ]
    )

if __name__ == "__main__":
    main()
