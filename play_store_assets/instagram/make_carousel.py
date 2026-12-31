#!/usr/bin/env python3
"""Renders Lebar Book Instagram carousels (1080x1350 PNG) from carousels.py.

Usage:
    python3 play_store_assets/instagram/make_carousel.py A1 D2   # some posts
    python3 play_store_assets/instagram/make_carousel.py all     # every post

Output: play_store_assets/instagram/out/<ID>/<ID>_01.png ...
Needs: chromium-browser (headless). Fonts: play_store_assets/instagram/fonts/ (embedded into each slide)

Slide kinds (see carousels.py):
    cover  - kicker, title (use [[...]] to highlight), sub
    point  - kicker, title, body (list of lines; "**x**" bold)
    table  - kicker, title, rows [[a, b], ...], note
    big    - kicker, big (huge number/text), title, body
    cta    - title, body (guide link)
    download - added automatically as the last slide (Play Store CTA + QR); set no_download=True to skip
"""
from __future__ import annotations

import base64
import html
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
FONTS = HERE / "fonts"
ICON = ROOT / "website" / "assets" / "app-icon-192.png"
OUT = HERE / "out"
PLAY_URL = "https://play.google.com/store/apps/details?id=com.procsctools.lebarbook"
DOWNLOAD_SLIDE = {"kind": "download"}
CAPTION_DOWNLOAD = (
    "📲 Lebar Book फ्री डाउनलोड करें: Google Play Store में \"Lebar Book\" खोजें — या bio के link से।"
)
sys.path.insert(0, str(HERE))
from carousels import POSTS  # noqa: E402

def _b64(name: str) -> str:
    return base64.b64encode((FONTS / name).read_bytes()).decode()


FONT_FACES = (
    "@font-face { font-family: Deva; src: url(data:font/ttf;base64,%s); font-weight: 100 900; "
    "unicode-range: U+0900-097F, U+1CD0-1CFF, U+200C-200D, U+25CC, U+A8E0-A8FF; }\n"
    "@font-face { font-family: Rob; src: url(data:font/ttf;base64,%s); font-weight: 400 600; }\n"
    "@font-face { font-family: Rob; src: url(data:font/ttf;base64,%s); font-weight: 700 800; }\n"
    "@font-face { font-family: Rob; src: url(data:font/ttf;base64,%s); font-weight: 900; }"
) % (_b64("NotoSansDevanagari-VF.ttf"), _b64("Roboto-Regular.ttf"), _b64("Roboto-Bold.ttf"), _b64("Roboto-Black.ttf"))

CSS = f"""
{FONT_FACES}
* {{ box-sizing: border-box; margin: 0; padding: 0; }}
html, body {{ width: 1080px; height: 1350px; overflow: hidden; }}
body {{
  font-family: Deva, Rob, sans-serif; color: #F3F5F2;
  background:
    radial-gradient(900px 600px at 100% -10%, rgba(34,197,94,.22), transparent 60%),
    radial-gradient(700px 500px at -10% 110%, rgba(34,197,94,.10), transparent 60%),
    #090C0A;
  position: relative;
}}
.frame {{ position: absolute; inset: 0; padding: 78px 84px 70px; display: flex; flex-direction: column; }}
.top {{ display: flex; justify-content: space-between; align-items: center; margin-bottom: 56px; }}
.brand {{ display: flex; align-items: center; gap: 16px; font-weight: 800; font-size: 32px; }}
.brand img {{ width: 58px; height: 58px; border-radius: 15px; }}
.count {{ font-size: 28px; font-weight: 700; color: #9FAEA4; border: 2px solid rgba(255,255,255,.18);
  border-radius: 999px; padding: 6px 22px; }}
.main {{ flex: 1; display: flex; flex-direction: column; justify-content: center; }}
.kicker {{ display: inline-block; align-self: flex-start; font-size: 30px; font-weight: 700; color: #22C55E;
  background: rgba(34,197,94,.12); border: 2px solid rgba(34,197,94,.35); border-radius: 999px;
  padding: 6px 26px; margin-bottom: 34px; }}
h1 {{ font-size: 84px; line-height: 1.22; font-weight: 800; letter-spacing: -0.5px; }}
h2 {{ font-size: 66px; line-height: 1.25; font-weight: 800; margin-bottom: 36px; }}
.hl {{ color: #22C55E; }}
.amber {{ color: #F59E0B; }}
.sub {{ font-size: 40px; line-height: 1.5; color: #C9D3CC; margin-top: 40px; font-weight: 500; }}
.body p {{ font-size: 42px; line-height: 1.55; color: #D5DCD7; margin-bottom: 26px; font-weight: 500; }}
.body p.li {{ padding-left: 52px; position: relative; }}
.body p.li::before {{ content: ""; position: absolute; left: 6px; top: 24px; width: 18px; height: 18px;
  border-radius: 50%; background: #22C55E; }}
b {{ color: #FFFFFF; font-weight: 800; }}
table {{ width: 100%; border-collapse: separate; border-spacing: 0 16px; }}
td {{ font-size: 40px; padding: 24px 30px; background: #141A16; font-weight: 600; }}
td:first-child {{ border-radius: 20px 0 0 20px; color: #C9D3CC; }}
td:last-child {{ border-radius: 0 20px 20px 0; text-align: right; color: #22C55E; font-weight: 800; white-space: nowrap; }}
tr.total td {{ background: rgba(34,197,94,.16); }}
tr.total td:first-child {{ color: #fff; font-weight: 800; }}
.note {{ font-size: 34px; color: #9FAEA4; margin-top: 26px; line-height: 1.5; }}
.big {{ font-size: 190px; line-height: 1; font-weight: 900; color: #22C55E; margin-bottom: 30px; letter-spacing: -3px; }}
.bottom {{ display: flex; justify-content: space-between; align-items: center; margin-top: 40px;
  font-size: 30px; color: #718076; font-weight: 600; }}
.swipe {{ color: #22C55E; font-weight: 800; font-size: 34px; }}
.cta-box {{ background: linear-gradient(135deg, rgba(34,197,94,.22), rgba(34,197,94,.05));
  border: 3px solid rgba(34,197,94,.5); border-radius: 36px; padding: 60px 56px; }}
.btn {{ display: inline-block; margin-top: 40px; background: #22C55E; color: #041D0E; font-weight: 800;
  font-size: 40px; padding: 22px 44px; border-radius: 22px; }}
.link {{ margin-top: 30px; font-size: 32px; color: #9FAEA4; }}
.dl {{ text-align: center; display: flex; flex-direction: column; align-items: center; }}
.dl-icon {{ width: 200px; height: 200px; border-radius: 48px;
  box-shadow: 0 0 0 10px rgba(34,197,94,.12), 0 30px 80px rgba(34,197,94,.35); margin-bottom: 44px; }}
.dl h1 {{ font-size: 76px; margin-bottom: 14px; }}
.dl .free {{ font-size: 38px; color: #9FAEA4; font-weight: 600; margin-bottom: 40px; }}
.ticks {{ display: flex; flex-direction: column; gap: 16px; margin-bottom: 46px; text-align: left; }}
.ticks div {{ font-size: 38px; font-weight: 600; color: #D5DCD7; }}
.ticks div::before {{ content: "✓"; color: #22C55E; font-weight: 900; margin-right: 18px; font-family: Rob; }}
.play-btn {{ display: inline-flex; align-items: center; gap: 24px; background: #22C55E; color: #041D0E;
  border-radius: 28px; padding: 26px 50px; box-shadow: 0 18px 50px rgba(34,197,94,.35); }}
.play-btn svg {{ width: 64px; height: 64px; }}
.play-btn .t1 {{ font-size: 26px; font-weight: 700; line-height: 1.1; text-align: left; }}
.play-btn .t2 {{ font-size: 46px; font-weight: 900; line-height: 1.1; text-align: left; }}
.dl-row {{ display: flex; align-items: center; gap: 34px; margin-top: 44px; }}
.qr {{ width: 170px; height: 170px; border-radius: 18px; background: #fff; padding: 8px; }}
.search {{ text-align: left; font-size: 32px; color: #9FAEA4; line-height: 1.45; }}
.search b {{ font-size: 40px; }}
"""


def qr_data_uri() -> str:
    import segno

    return segno.make(PLAY_URL, error="m").svg_data_uri(dark="#090C0A", light="#FFFFFF", scale=8, border=1)


PLAY_SVG = (
    '<svg viewBox="0 0 64 64" aria-hidden="true"><path d="M14 6 L50 32 L14 58 Z" fill="#041D0E"/>'
    '<path d="M14 6 L36 32 L14 58 Z" fill="#0B3D1F" opacity=".55"/></svg>'
)


def fmt(text: str) -> str:
    t = html.escape(text, quote=False)
    t = re.sub(r"\[\[(.+?)\]\]", r'<span class="hl">\1</span>', t)
    t = re.sub(r"\{\{(.+?)\}\}", r'<span class="amber">\1</span>', t)
    t = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", t)
    return t.replace("\n", "<br>")


def body_html(lines: list[str]) -> str:
    out = []
    for ln in lines:
        if ln.startswith("- "):
            out.append(f'<p class="li">{fmt(ln[2:])}</p>')
        else:
            out.append(f"<p>{fmt(ln)}</p>")
    return '<div class="body">' + "".join(out) + "</div>"


def slide_html(post: dict, i: int, slide: dict, n: int) -> str:
    kind = slide["kind"]
    k = f'<div class="kicker">{fmt(slide["kicker"])}</div>' if slide.get("kicker") else ""
    if kind == "cover":
        main = k + f"<h1>{fmt(slide['title'])}</h1>"
        if slide.get("sub"):
            main += f'<div class="sub">{fmt(slide["sub"])}</div>'
    elif kind == "point":
        main = k + f"<h2>{fmt(slide['title'])}</h2>" + body_html(slide.get("body", []))
    elif kind == "table":
        rows = "".join(
            f'<tr class="{"total" if r[0].startswith("=") else ""}"><td>{fmt(r[0].lstrip("="))}</td><td>{fmt(r[1])}</td></tr>'
            for r in slide["rows"]
        )
        main = k + f"<h2>{fmt(slide['title'])}</h2><table>{rows}</table>"
        if slide.get("note"):
            main += f'<div class="note">{fmt(slide["note"])}</div>'
    elif kind == "big":
        main = k + f'<div class="big">{fmt(slide["big"])}</div><h2>{fmt(slide["title"])}</h2>' + body_html(slide.get("body", []))
    elif kind == "cta":
        main = (
            '<div class="cta-box">'
            + f"<h2>{fmt(slide['title'])}</h2>"
            + body_html(slide.get("body", []))
            + '<div class="btn">पूरा गाइड: link in bio</div>'
            + "</div>"
        )
    elif kind == "download":
        main = (
            '<div class="dl">'
            + f'<img class="dl-icon" src="file://{ICON}" alt="">'
            + "<h1>लेबर बुक <span class=\"hl\">फ्री</span> डाउनलोड करें</h1>"
            + '<div class="free">Google Play Store पर · हिंदी + English</div>'
            + '<div class="ticks"><div>हाजिरी, OT, खर्ची का पक्का हिसाब</div>'
            + "<div>बिना इंटरनेट चलता है</div><div>कोई सब्सक्रिप्शन नहीं</div></div>"
            + f'<div class="play-btn">{PLAY_SVG}<div><div class="t1">अभी डाउनलोड करें</div><div class="t2">Google Play</div></div></div>'
            + f'<div class="dl-row"><img class="qr" src="{qr_data_uri()}" alt="">'
            + '<div class="search">Play Store में खोजें:<br><b>Lebar Book</b><br>या QR स्कैन करें</div></div>'
            + "</div>"
        )
    else:
        raise SystemExit(f"unknown kind {kind}")
    last = i == n
    bottom_right = "" if last else '<span class="swipe">आगे देखें →</span>'
    bottom_left = "lebarbook.procsctools.in"
    return f"""<!DOCTYPE html><html lang="hi"><head><meta charset="utf-8"><style>{CSS}</style></head>
<body><div class="frame">
<div class="top"><div class="brand"><img src="file://{ICON}" alt="">लेबर बुक</div><div class="count">{i}/{n}</div></div>
<div class="main">{main}</div>
<div class="bottom"><span>{bottom_left}</span>{bottom_right}</div>
</div></body></html>"""


def render(post_id: str) -> list[Path]:
    post = POSTS[post_id]
    slides = list(post["slides"])
    if not post.get("no_download"):
        slides.append(DOWNLOAD_SLIDE)
    out_dir = OUT / post_id
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True)
    files = []
    with tempfile.TemporaryDirectory() as tmp:
        for i, slide in enumerate(slides, 1):
            src = Path(tmp) / f"s{i}.html"
            src.write_text(slide_html(post, i, slide, len(slides)), encoding="utf-8")
            png = out_dir / f"{post_id}_{i:02d}.png"
            subprocess.run(
                ["chromium-browser", "--headless=new", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
                 "--force-device-scale-factor=1", "--window-size=1080,1350", "--virtual-time-budget=4000",
                 f"--screenshot={png}", f"file://{src}"],
                check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90,
            )
            files.append(png)
    caption = post["caption"].strip()
    if not post.get("no_download"):
        parts = caption.rsplit("\n\n", 1)  # keep hashtags as the last block
        caption = parts[0] + "\n\n" + CAPTION_DOWNLOAD + ("\n\n" + parts[1] if len(parts) > 1 else "")
    (out_dir / f"{post_id}_caption.txt").write_text(caption + "\n", encoding="utf-8")
    return files


def main() -> None:
    ids = sys.argv[1:] or ["all"]
    if ids == ["all"]:
        ids = list(POSTS)
    for pid in ids:
        files = render(pid)
        print(f"{pid}: {len(files)} slides -> {files[0].parent}")


if __name__ == "__main__":
    main()
