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
    cta    - title, body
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
"""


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


def slide_html(post: dict, i: int, slide: dict) -> str:
    n = len(post["slides"])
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
            + '<div class="link">Lebar Book — Google Play पर फ्री · हिंदी + English</div>'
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
    out_dir = OUT / post_id
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True)
    files = []
    with tempfile.TemporaryDirectory() as tmp:
        for i, slide in enumerate(post["slides"], 1):
            src = Path(tmp) / f"s{i}.html"
            src.write_text(slide_html(post, i, slide), encoding="utf-8")
            png = out_dir / f"{post_id}_{i:02d}.png"
            subprocess.run(
                ["chromium-browser", "--headless=new", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
                 "--force-device-scale-factor=1", "--window-size=1080,1350", "--virtual-time-budget=4000",
                 f"--screenshot={png}", f"file://{src}"],
                check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90,
            )
            files.append(png)
    (out_dir / f"{post_id}_caption.txt").write_text(post["caption"].strip() + "\n", encoding="utf-8")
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
