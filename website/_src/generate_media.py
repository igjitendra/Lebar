#!/usr/bin/env python3
"""Generates bespoke 1200x675 bilingual WebP thumbnails for all Lebar Book guides.

Reads guide front matter from website/_src/guides/*.md and real dark-mode app
screenshots from website/assets/guides/screens/{en,hi}/<shot>.webp.
Output: website/assets/guides/thumbs/{en,hi}/<slug>.webp
"""
from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from guide_media_map import GUIDE_MEDIA

REPO = Path(__file__).resolve().parent.parent.parent
WEB = REPO / "website"
GUIDES_DIR = WEB / "_src" / "guides"
SCREENS_DIR = WEB / "assets" / "guides" / "screens"
THUMBS_DIR = WEB / "assets" / "guides" / "thumbs"
FONT_DIR = REPO / "build" / "ui_fonts"
APP_ICON = WEB / "assets" / "app-icon-192.png"

W, H = 1200, 675

# Category -> (rgb_accent, label_en, label_hi, badge_en, badge_hi)
CAT_META = {
    "hajiri": ((34, 197, 94), "ATTENDANCE", "हाजिरी गाइड", "1-Tap Mark", "1-टैप हाजिरी"),
    "salary": ((16, 185, 129), "SALARY MATHS", "पगार हिसाब", "Exact Formula", "सटीक फार्मूला"),
    "ot": ((245, 158, 11), "OVERTIME (OT)", "ओवरटाइम (OT)", "Hourly + 15m", "घंटा + 15 मि"),
    "advance": ((251, 146, 60), "PAYMENTS & KHARCHI", "खर्ची व भुगतान", "Carry Forward", "पिछला बाकी"),
    "proof": ((56, 189, 248), "PROOF & DISPUTES", "प्रूफ व मिलान", "QR + Photo PDF", "QR व फ़ोटो PDF"),
    "contractor": ((129, 140, 248), "CONTRACTORS", "ठेकेदार स्पेशल", "Multi-Worker", "टीम रजिस्टर"),
    "room": ((45, 212, 191), "ROOM BOOK", "रूम बुक हिसाब", "QR Wi-Fi Sync", "QR बिना नेट सिंक"),
    "money": ((250, 204, 21), "BUDGET & UDHAAR", "बजट व उधार", "Daily Limit", "दैनिक बचत"),
    "app": ((52, 211, 153), "APP GUIDE", "ऐप ट्यूटोरियल", "100% Offline", "बिल्कुल ऑफ़लाइन"),
    "rights": ((244, 114, 182), "WORKER BASICS", "मज़दूर अधिकार", "Field Checklist", "जरूरी जानकारी"),
}


def load_font(name: str, size: int) -> ImageFont.FreeTypeFont:
    p = FONT_DIR / name
    return ImageFont.truetype(str(p), size)


def wrap_lines(
    draw: ImageDraw.ImageDraw,
    text: str,
    font: ImageFont.FreeTypeFont,
    max_width: int,
    max_lines: int,
) -> tuple[list[str], bool]:
    words = text.split()
    lines: list[str] = []
    cur = ""
    for w in words:
        cand = f"{cur} {w}".strip()
        if draw.textlength(cand, font=font) <= max_width:
            cur = cand
        else:
            if cur:
                lines.append(cur)
                cur = w
            else:
                lines.append(w)
                cur = ""
    if cur:
        lines.append(cur)
    overflowed = len(lines) > max_lines
    if overflowed:
        lines = lines[:max_lines]
        last = lines[-1]
        while len(last) > 4 and draw.textlength(last + "…", font=font) > max_width:
            last = last[:-1].rstrip()
        lines[-1] = last.rstrip(" ,.:;-") + "…"
    return lines, overflowed


def rounded_mask(size: tuple[int, int], radius: int, scale: int = 2) -> Image.Image:
    sw, sh = size[0] * scale, size[1] * scale
    m = Image.new("L", (sw, sh), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle([0, 0, sw - 1, sh - 1], radius=radius * scale, fill=255)
    return m.resize(size, Image.Resampling.LANCZOS)


def make_grid_bg(accent: tuple[int, int, int], flip_glow: bool) -> Image.Image:
    bg = Image.new("RGBA", (W, H), (9, 12, 10, 255))

    # Subtle ambient glows
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    r, g, b = accent
    # Primary phone backdrop glow
    gx, gy = (935, 345) if not flip_glow else (950, 290)
    gd.ellipse([gx - 340, gy - 320, gx + 340, gy + 320], fill=(r, g, b, 58))
    # Soft top-left editorial wash
    gd.ellipse([-140, -140, 420, 320], fill=(r, g, b, 24))
    # Subtle bottom warm obsidian vignette
    gd.ellipse([240, 460, 820, 860], fill=(22, 42, 30, 38))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=95))
    bg = Image.alpha_composite(bg, glow)

    # Architectural 48px blueprint grid
    grid = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    grd = ImageDraw.Draw(grid)
    for x in range(0, W, 48):
        grd.line([(x, 0), (x, H)], fill=(255, 255, 255, 10), width=1)
    for y in range(0, H, 48):
        grd.line([(0, y), (W, y)], fill=(255, 255, 255, 10), width=1)
    # Highlight crosshairs every 4 grid intersections near divider
    for gx_pt in (48 * 14, 48 * 24):
        for gy_pt in (48 * 2, 48 * 12):
            grd.ellipse([gx_pt - 2, gy_pt - 2, gx_pt + 2, gy_pt + 2], fill=(r, g, b, 70))
    bg = Image.alpha_composite(bg, grid)
    return bg


def draw_glass_pill(
    width: int,
    height: int,
    fill_rgba: tuple[int, int, int, int],
    outline_rgba: tuple[int, int, int, int],
    outline_w: int = 2,
) -> Image.Image:
    scale = 2
    sw, sh = width * scale, height * scale
    p = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    pd = ImageDraw.Draw(p)
    pd.rounded_rectangle(
        [0, 0, sw - 1, sh - 1],
        radius=(height * scale) // 2,
        fill=fill_rgba,
        outline=outline_rgba,
        width=outline_w * scale,
    )
    return p.resize((width, height), Image.Resampling.LANCZOS)


def render_thumbnail(meta: dict, lang: str, app_icon: Image.Image) -> Image.Image:
    slug = meta["slug"]
    cat = meta["cat"]
    accent, cat_en, cat_hi, chip_en, chip_hi = CAT_META[cat]
    title = meta[f"title_{lang}"]
    desc = meta[f"desc_{lang}"]
    cat_label = cat_en if lang == "en" else cat_hi
    chip_label = chip_en if lang == "en" else chip_hi
    lang_label = "EN GUIDE" if lang == "en" else "हिंदी गाइड"

    media = GUIDE_MEDIA[slug]
    screen_path = SCREENS_DIR / lang / f"{media['thumb']}.webp"
    if not screen_path.exists():
        raise FileNotFoundError(f"Missing screenshot {screen_path}")

    flip_glow = (meta["order"] % 2 == 1)
    canvas = make_grid_bg(accent, flip_glow=flip_glow)

    # ---------------- RIGHT PHONE MOCKUP ----------------
    pw, ph = 352, 762  # cleanly cropped at bottom H=675
    px, py = 782, 44
    # Drop shadow behind titanium chassis
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([px - 6, py + 12, px + pw + 10, py + ph], radius=44, fill=(0, 0, 0, 210))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=24))
    canvas = Image.alpha_composite(canvas, shadow)

    # Titanium chassis
    chassis = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    cd = ImageDraw.Draw(chassis)
    cd.rounded_rectangle(
        [0, 0, pw - 1, ph - 1],
        radius=42,
        fill=(14, 19, 16, 255),
        outline=(54, 72, 60, 255),
        width=2,
    )
    # Inner screen viewport (10px bezel)
    bezel = 10
    sw, sh = pw - bezel * 2, ph - bezel * 2
    scr = Image.open(screen_path).convert("RGBA").resize((sw, sh), Image.Resampling.LANCZOS)
    scr_mask = rounded_mask((sw, sh), radius=33)
    chassis.paste(scr, (bezel, bezel), scr_mask)

    # Subtle outer accent rim arc on bezel
    cd.rounded_rectangle(
        [1, 1, pw - 2, ph - 2],
        radius=41,
        outline=(accent[0], accent[1], accent[2], 70),
        width=1,
    )
    canvas.paste(chassis, (px, py), rounded_mask((pw, ph), radius=42))

    # Crisp glass pill anchored near left-bottom edge of phone
    draw = ImageDraw.Draw(canvas)
    f_chip = load_font("merged_700.ttf", 20)
    chip_w = int(draw.textlength(chip_label, font=f_chip)) + 48
    chip_h = 44
    cx0, cy0 = px - 54, 580
    chip_shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(chip_shadow).rounded_rectangle(
        [cx0, cy0 + 4, cx0 + chip_w, cy0 + chip_h + 8], radius=22, fill=(0, 0, 0, 175)
    )
    canvas = Image.alpha_composite(canvas, chip_shadow.filter(ImageFilter.GaussianBlur(radius=10)))
    chip_box = draw_glass_pill(
        chip_w,
        chip_h,
        fill_rgba=(13, 19, 16, 240),
        outline_rgba=(accent[0], accent[1], accent[2], 190),
        outline_w=2,
    )
    cbd = ImageDraw.Draw(chip_box)
    cbd.ellipse([16, 16, 28, 28], fill=(*accent, 255))
    cbd.text((38, 10 if lang == "en" else 8), chip_label, font=f_chip, fill=(242, 245, 243, 255))
    canvas.alpha_composite(chip_box, (cx0, cy0))

    # ---------------- LEFT EDITORIAL ZONE ----------------
    draw = ImageDraw.Draw(canvas)
    lx = 58
    text_max_w = 648

    # Category pill + Language pill
    f_pill = load_font("merged_700.ttf", 19)
    cat_w = int(draw.textlength(cat_label, font=f_pill)) + 36
    pill_h = 38
    pill_img = draw_glass_pill(
        cat_w,
        pill_h,
        fill_rgba=(accent[0], accent[1], accent[2], 36),
        outline_rgba=(accent[0], accent[1], accent[2], 165),
        outline_w=2,
    )
    pd = ImageDraw.Draw(pill_img)
    bright_accent = (
        min(255, accent[0] + 42),
        min(255, accent[1] + 42),
        min(255, accent[2] + 42),
        255,
    )
    pd.text((18, 7 if lang == "en" else 5), cat_label, font=f_pill, fill=bright_accent)
    canvas.alpha_composite(pill_img, (lx, 48))

    # Language pill beside category
    lang_w = int(draw.textlength(lang_label, font=f_pill)) + 30
    lp_img = draw_glass_pill(
        lang_w,
        pill_h,
        fill_rgba=(255, 255, 255, 22),
        outline_rgba=(255, 255, 255, 72),
        outline_w=1,
    )
    lpd = ImageDraw.Draw(lp_img)
    lpd.text((15, 7 if lang == "en" else 5), lang_label, font=f_pill, fill=(212, 224, 217, 255))
    canvas.alpha_composite(lp_img, (lx + cat_w + 12, 48))

    # Main Title: pick cleanest font size (50 -> 45 -> 41) that fits <= 3 or 4 lines
    title_font = load_font("merged_900.ttf", 48)
    title_lines: list[str] = []
    chosen_size = 48
    for sz in (50, 46, 42, 38):
        tf = load_font("merged_900.ttf", sz)
        lines, ov = wrap_lines(draw, title, tf, text_max_w, max_lines=4)
        title_font = tf
        title_lines = lines
        chosen_size = sz
        if not ov and len(lines) <= 3:
            break
        if not ov:
            break

    line_h = int(round(chosen_size * (1.22 if lang == "en" else 1.34)))
    ty = 112
    for ln in title_lines:
        draw.text((lx, ty), ln, font=title_font, fill=(244, 247, 245, 255))
        ty += line_h

    # Accent bar separator
    bar_y = max(ty + 14, 300)
    if bar_y > 410:
        bar_y = ty + 10
    draw.rounded_rectangle([lx, bar_y, lx + 56, bar_y + 5], radius=3, fill=(*accent, 255))

    # Description hook (2 lines)
    f_desc = load_font("merged_500.ttf", 23 if lang == "en" else 22)
    desc_lines, _ = wrap_lines(draw, desc, f_desc, text_max_w, max_lines=2)
    dy = bar_y + 20
    desc_lh = 32 if lang == "en" else 35
    for dln in desc_lines:
        if dy + desc_lh < 556:
            draw.text((lx, dy), dln, font=f_desc, fill=(176, 191, 181, 255))
            dy += desc_lh

    # ---------------- BOTTOM BRAND BAR ----------------
    by = 582
    draw.line([(lx, by - 18), (lx + 620, by - 18)], fill=(255, 255, 255, 22), width=1)
    icon_sz = 44
    ic = app_icon.resize((icon_sz, icon_sz), Image.Resampling.LANCZOS)
    canvas.paste(ic, (lx, by), rounded_mask((icon_sz, icon_sz), radius=11))

    f_brand = load_font("merged_700.ttf", 22)
    f_url = load_font("merged_500.ttf", 18)
    brand_txt = "Lebar Book" if lang == "en" else "लेबर बुक (Lebar Book)"
    draw.text((lx + icon_sz + 14, by + 1), brand_txt, font=f_brand, fill=(242, 245, 243, 255))
    draw.text((lx + icon_sz + 14, by + 25), "lebarbook.procsctools.in  •  Play Store", font=f_url, fill=(138, 155, 145, 255))

    return canvas.convert("RGB")


def parse_guide_meta(path: Path) -> dict:
    raw = path.read_text(encoding="utf-8")
    head, _, _ = raw.partition("\n=== en\n")
    meta = {}
    for ln in head.strip().splitlines():
        k, _, v = ln.partition(":")
        meta[k.strip()] = v.strip()
    meta["order"] = int(meta.get("order", "100"))
    return meta


def main() -> None:
    guides = [parse_guide_meta(p) for p in sorted(GUIDES_DIR.glob("*.md"))]
    slugs = {g["slug"] for g in guides}
    missing = slugs - set(GUIDE_MEDIA)
    extra = set(GUIDE_MEDIA) - slugs
    if missing or extra:
        raise SystemExit(f"GUIDE_MEDIA mismatch! missing={missing} extra={extra}")

    app_icon = Image.open(APP_ICON).convert("RGBA")
    total_bytes = 0
    for lang in ("en", "hi"):
        out_dir = THUMBS_DIR / lang
        out_dir.mkdir(parents=True, exist_ok=True)
        for old in out_dir.glob("*.webp"):
            old.unlink()
        for g in guides:
            img = render_thumbnail(g, lang, app_icon)
            out_path = out_dir / f"{g['slug']}.webp"
            img.save(out_path, "WEBP", quality=84, method=4)
            total_bytes += out_path.stat().st_size

    print(f"Generated {len(guides)} x 2 = {len(guides)*2} thumbnails cleanly. Total size: {total_bytes/1024:.1f} KB ({total_bytes/1024/1024:.2f} MB)")


if __name__ == "__main__":
    main()
