#!/usr/bin/env python3
"""Builds the bilingual Lebar Book guides.

Source: website/_src/guides/*.md (one file per guide, English + Hindi).
Output: website/guides/<slug>.html (EN), website/hi/guides/<slug>.html (HI),
        both index pages, and website/sitemap.xml.

Run from anywhere:  python3 website/_src/build_guides.py

Source file format
------------------
    slug: overtime-calculation
    cat: ot
    order: 10
    updated: 2026-12-30
    title_en: ...
    desc_en: ...
    title_hi: ...
    desc_hi: ...
    === en
    (markdown body)
    === hi
    (markdown body)

Markdown subset: ## / ### headings, paragraphs, "- " lists, "1. " lists,
"> " tip boxes, | tables |, **bold**, *italic*, `code`, [text](url).
"""
from __future__ import annotations

import html
import json
import re
from pathlib import Path

from guide_media_map import GUIDE_MEDIA

SITE = "https://lebarbook.procsctools.in"
PLAY = "https://play.google.com/store/apps/details?id=com.procsctools.lebarbook"
ROOT = Path(__file__).resolve().parent.parent  # website/
SRC = ROOT / "_src" / "guides"
SCREENS_DIR = ROOT / "assets" / "guides" / "screens"
THUMBS_DIR = ROOT / "assets" / "guides" / "thumbs"
CSS_V = "8"
JS_V = "11"

CATS = {
    "hajiri": ("Attendance (Hajiri)", "हाजिरी"),
    "salary": ("Salary & Wage Maths", "पगार का हिसाब"),
    "ot": ("Overtime (OT)", "ओवरटाइम (OT)"),
    "advance": ("Kharchi, Advance & Payments", "खर्ची, एडवांस और भुगतान"),
    "proof": ("Proof & Disputes", "प्रूफ और विवाद"),
    "contractor": ("For Contractors", "ठेकेदारों के लिए"),
    "room": ("Room Book (Shared Expenses)", "रूम बुक (साझा खर्च)"),
    "money": ("Udhaar, Budget & Savings", "उधार, बजट और बचत"),
    "app": ("Using the App", "ऐप कैसे चलाएँ"),
    "rights": ("Worker Basics", "मज़दूर के काम की बातें"),
}

UI = {
    "en": {
        "guides": "Guides",
        "home": "Home",
        "updated": "Updated",
        "min": "min read",
        "other_lang": "हिंदी में पढ़ें",
        "related": "Read next",
        "cta_t": "Keep this hisaab on your phone",
        "cta_d": "Lebar Book is free, works without internet and keeps attendance, OT, kharchi and room expenses in one place.",
        "cta_b": "Get it on Google Play",
        "all": "All guides",
        "idx_title": "Lebar Book Guides — Attendance, Salary, OT & Room Expenses",
        "idx_h1": "Guides",
        "idx_lead": "Plain-language guides on keeping attendance, working out salary and overtime, tracking kharchi, splitting room expenses and using Lebar Book. Every guide is also in Hindi.",
        "idx_desc": "Free guides for workers, contractors and roommates: attendance, daily wage and monthly salary maths, overtime, advances, room expense splitting, udhaar and backups.",
        "note": "These guides explain general practice and how the app calculates. Labour rules differ by state and change over time — for a legal question, check with your state labour department.",
        "guides_count": "guides",
    },
    "hi": {
        "guides": "गाइड",
        "home": "होम",
        "updated": "अपडेट",
        "min": "मिनट",
        "other_lang": "Read in English",
        "related": "आगे पढ़ें",
        "cta_t": "यह हिसाब अपने फ़ोन में रखें",
        "cta_d": "लेबर बुक फ्री है, बिना इंटरनेट चलता है और हाजिरी, OT, खर्ची और रूम का खर्च एक जगह रखता है।",
        "cta_b": "Google Play से डाउनलोड करें",
        "all": "सभी गाइड",
        "idx_title": "लेबर बुक गाइड — हाजिरी, पगार, ओवरटाइम और रूम खर्च",
        "idx_h1": "गाइड",
        "idx_lead": "हाजिरी लिखने, पगार और ओवरटाइम निकालने, खर्ची का हिसाब रखने, रूम का खर्चा बाँटने और लेबर बुक चलाने पर सीधी-सादी भाषा में गाइड। हर गाइड English में भी है।",
        "idx_desc": "मज़दूरों, ठेकेदारों और रूममेट्स के लिए फ्री गाइड: हाजिरी, दिहाड़ी और मंथली पगार का हिसाब, ओवरटाइम, एडवांस, रूम खर्च, उधार और बैकअप।",
        "note": "ये गाइड आम तौर पर चलने वाले तरीके और ऐप के हिसाब का तरीका बताते हैं। लेबर के नियम हर राज्य में अलग होते हैं और बदलते रहते हैं — कानूनी सवाल हो तो अपने राज्य के श्रम विभाग से पक्का करें।",
        "guides_count": "गाइड",
    },
}

NAV = [
    ("/#features", "nav_features", "Features", "फीचर्स"),
    ("/#screenshots", "nav_screens", "Screenshots", "स्क्रीनशॉट"),
    ("{guides}", "nav_guides", "Guides", "गाइड"),
    ("/support.html", "nav_support", "Support", "सहायता"),
    ("/privacy.html", "nav_privacy", "Privacy Policy", "प्राइवेसी पॉलिसी"),
]


# ---------------------------------------------------------------- markdown
def inline(text: str) -> str:
    t = html.escape(text, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", t)
    t = re.sub(r"(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])", r"<em>\1</em>", t)

    def link(m: re.Match) -> str:
        label, url = m.group(1), m.group(2)
        ext = url.startswith("http") and SITE not in url
        rel = ' rel="noopener"' if ext else ""
        return f'<a href="{html.escape(url)}"{rel}>{label}</a>'

    t = re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", link, t)
    return t


def md_to_html(md: str) -> tuple[str, list[tuple[str, str]]]:
    lines = md.strip("\n").split("\n")
    out: list[str] = []
    toc: list[tuple[str, str]] = []
    i = 0
    seen: dict[str, int] = {}

    def anchor(text: str) -> str:
        base = re.sub(r"[^\w\u0900-\u097F]+", "-", text.lower()).strip("-")[:48] or "s"
        n = seen.get(base, 0)
        seen[base] = n + 1
        return base if n == 0 else f"{base}-{n}"

    while i < len(lines):
        line = lines[i].rstrip()
        if not line.strip():
            i += 1
            continue
        if line.startswith("### "):
            out.append(f"<h3>{inline(line[4:])}</h3>")
            i += 1
        elif line.startswith("## "):
            txt = line[3:].strip()
            a = anchor(txt)
            toc.append((a, txt))
            out.append(f'<h2 id="{a}">{inline(txt)}</h2>')
            i += 1
        elif line.startswith("> "):
            buf = []
            while i < len(lines) and lines[i].startswith(">"):
                buf.append(lines[i][1:].strip())
                i += 1
            paras = " ".join(buf).split("  ")
            out.append('<aside class="guide-tip">' + "".join(f"<p>{inline(p.strip())}</p>" for p in paras if p.strip()) + "</aside>")
        elif line.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-{2,}:?", c) for c in cells):
                    rows.append(cells)
                i += 1
            head, body = rows[0], rows[1:]
            t = ['<div class="table-wrap"><table><thead><tr>']
            t += [f"<th>{inline(c)}</th>" for c in head]
            t.append("</tr></thead><tbody>")
            for r in body:
                t.append("<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>")
            t.append("</tbody></table></div>")
            out.append("".join(t))
        elif re.match(r"^- ", line):
            items = []
            while i < len(lines) and re.match(r"^- ", lines[i]):
                items.append(lines[i][2:].strip())
                i += 1
            out.append("<ul>" + "".join(f"<li>{inline(x)}</li>" for x in items) + "</ul>")
        elif re.match(r"^\d+\. ", line):
            items: list[list] = []
            while i < len(lines) and (re.match(r"^\d+\. ", lines[i]) or (items and re.match(r"^\s+- ", lines[i]))):
                if re.match(r"^\s+- ", lines[i]):
                    items[-1][1].append(lines[i].strip()[2:].strip())
                else:
                    items.append([re.sub(r"^\d+\. ", "", lines[i]).strip(), []])
                i += 1
            lis = []
            for text, subs in items:
                sub = ("<ul>" + "".join(f"<li>{inline(s)}</li>" for s in subs) + "</ul>") if subs else ""
                lis.append(f"<li>{inline(text)}{sub}</li>")
            out.append("<ol>" + "".join(lis) + "</ol>")
        else:
            buf = []
            while i < len(lines) and lines[i].strip() and not re.match(r"^(#{2,3} |> |\||- |\d+\. )", lines[i]):
                buf.append(lines[i].strip())
                i += 1
            out.append(f"<p>{inline(' '.join(buf))}</p>")
    return "\n".join(out), toc


# ---------------------------------------------------------------- parsing
def parse(path: Path) -> dict:
    raw = path.read_text(encoding="utf-8")
    head, _, rest = raw.partition("\n=== en\n")
    en, _, hi = rest.partition("\n=== hi\n")
    meta = {}
    for ln in head.strip().splitlines():
        k, _, v = ln.partition(":")
        meta[k.strip()] = v.strip()
    for key in ("slug", "cat", "title_en", "title_hi", "desc_en", "desc_hi"):
        if not meta.get(key):
            raise SystemExit(f"{path.name}: missing {key}")
    if meta["cat"] not in CATS:
        raise SystemExit(f"{path.name}: unknown cat {meta['cat']}")
    if not en.strip() or not hi.strip():
        raise SystemExit(f"{path.name}: missing en or hi body")
    meta["body_en"] = en
    meta["body_hi"] = hi
    meta["order"] = int(meta.get("order", "100"))
    meta.setdefault("updated", "2026-12-30")
    return meta


def url_for(slug: str | None, lang: str) -> str:
    base = "/guides/" if lang == "en" else "/hi/guides/"
    return base if slug is None else f"{base}{slug}"


def thumb_url(slug: str, lang: str) -> str:
    return f"/assets/guides/thumbs/{lang}/{slug}.webp"


def screen_url(shot_key: str, lang: str) -> str:
    return f"/assets/guides/screens/{lang}/{shot_key}.webp"


def render_shot_figure(shot_key: str, caption: str, lang: str, title: str) -> str:
    badge = "App Screen" if lang == "en" else "ऐप स्क्रीन"
    alt = f"{title} — {caption}"
    return (
        f'<figure class="guide-shot">\n'
        f'  <div class="guide-shot-phone">\n'
        f'    <img src="{screen_url(shot_key, lang)}" alt="{html.escape(alt)}" loading="lazy" width="540" height="1170">\n'
        f'  </div>\n'
        f'  <figcaption>\n'
        f'    <span class="guide-shot-badge">{badge}</span>\n'
        f'    <p>{html.escape(caption)}</p>\n'
        f'  </figcaption>\n'
        f'</figure>'
    )


def inject_guide_shots(body_html: str, shots: list[tuple[str, str, str]], lang: str, title: str) -> str:
    if not shots:
        return body_html
    cap_idx = 1 if lang == "en" else 2
    figures = [render_shot_figure(s[0], s[cap_idx], lang, title) for s in shots]
    h2_starts = [m.start() for m in re.finditer(r'<h2 id="', body_html)]
    if len(h2_starts) <= 1:
        if len(figures) == 1:
            return body_html + "\n" + figures[0]
        return body_html + "\n" + "\n".join(figures)

    # Insert primary screenshot right before the 2nd <h2> (after section 1),
    # and optional secondary screenshot before the 4th <h2> (or last <h2>, else end).
    inserts: list[tuple[int, str]] = [(h2_starts[1], figures[0])]
    if len(figures) >= 2:
        pos2 = h2_starts[3] if len(h2_starts) >= 4 else (h2_starts[-1] if len(h2_starts) >= 3 else len(body_html))
        inserts.append((pos2, figures[1]))

    out = body_html
    for pos, snippet in sorted(inserts, key=lambda x: x[0], reverse=True):
        out = out[:pos] + snippet + "\n" + out[pos:]
    return out


def reading_minutes(md: str, lang: str) -> int:
    words = len(re.findall(r"\S+", md))
    return max(2, round(words / (200 if lang == "en" else 170)))


# ---------------------------------------------------------------- layout
def header(lang: str) -> str:
    links = []
    for href, key, en, hi in NAV:
        h = url_for(None, lang) if href == "{guides}" else href
        cur = ' aria-current="page"' if key == "nav_guides" else ""
        links.append(f'<a href="{h}"{cur} data-i18n="{key}">{en if lang == "en" else hi}</a>')
    return f"""  <header class="site-header">
    <div class="container header-inner">
      <a class="brand" href="/">
        <img src="/assets/favicon.svg" alt="" width="34" height="34">
        <span class="brand-name" data-i18n="brand_name">{'Lebar Book' if lang == 'en' else 'लेबर बुक'}</span>
      </a>
      <nav class="nav-links" id="site-nav" aria-label="Primary navigation">
        {chr(10).join('        ' + l for l in links).strip()}
      </nav>
      <div class="header-actions">
        <div class="lang-toggle" role="group" aria-label="Language switch">
          <button type="button" class="lang-btn" data-lang="en" aria-pressed="{str(lang == 'en').lower()}">EN</button>
          <button type="button" class="lang-btn" data-lang="hi" aria-pressed="{str(lang == 'hi').lower()}">हिंदी</button>
        </div>
        <button type="button" class="menu-toggle" id="mobile-menu-btn" aria-controls="site-nav" aria-expanded="false" aria-label="Toggle navigation">&#9776;</button>
      </div>
    </div>
  </header>"""


def footer(lang: str) -> str:
    g = url_for(None, lang)
    return f"""  <footer class="site-footer">
    <div class="container footer-grid">
      <p>Lebar Book (com.procsctools.lebarbook) · {'Free, offline-first, no subscriptions.' if lang == 'en' else 'फ्री, ऑफ़लाइन, कोई सब्सक्रिप्शन नहीं।'}</p>
      <div class="footer-links">
        <a href="{PLAY}" rel="noopener">Google Play</a>
        <a href="{g}">{UI[lang]['guides']}</a>
        <a href="/support.html" data-i18n="nav_support">Support</a>
        <a href="/privacy.html" data-i18n="nav_privacy">Privacy Policy</a>
        <a href="/terms.html" data-i18n="nav_terms">Terms</a>
      </div>
    </div>
  </footer>
  <script src="/assets/app.js?v={JS_V}" defer></script>
</body>
</html>
"""


def head(
    lang: str,
    title: str,
    desc: str,
    path: str,
    alt_en: str,
    alt_hi: str,
    extra: str = "",
    og_image: str = "/assets/og-banner.png",
) -> str:
    return f"""<!DOCTYPE html>
<html lang="{lang}" data-fixed-lang="{lang}" data-alt-en="{alt_en}" data-alt-hi="{alt_hi}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{html.escape(title)}</title>
  <meta name="description" content="{html.escape(desc)}">
  <meta name="theme-color" content="#090C0A">
  <link rel="canonical" href="{SITE}{path}">
  <link rel="alternate" hreflang="en" href="{SITE}{alt_en}">
  <link rel="alternate" hreflang="hi" href="{SITE}{alt_hi}">
  <link rel="alternate" hreflang="x-default" href="{SITE}{alt_en}">
  <link rel="icon" href="/assets/favicon.svg" type="image/svg+xml">
  <meta property="og:type" content="article">
  <meta property="og:title" content="{html.escape(title)}">
  <meta property="og:description" content="{html.escape(desc)}">
  <meta property="og:url" content="{SITE}{path}">
  <meta property="og:image" content="{SITE}{og_image}">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="675">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:image" content="{SITE}{og_image}">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Instrument+Serif:ital@0;1&family=JetBrains+Mono:wght@500;600&family=Noto+Sans+Devanagari:wght@400;600;700;800&family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="/assets/style.css?v={CSS_V}">
{extra}</head>
<body>
"""


def article_page(g: dict, lang: str, all_guides: list[dict]) -> str:
    title = g[f"title_{lang}"]
    desc = g[f"desc_{lang}"]
    raw_body, toc = md_to_html(g[f"body_{lang}"])
    media = GUIDE_MEDIA[g["slug"]]
    body = inject_guide_shots(raw_body, media["shots"], lang, title)
    cover = thumb_url(g["slug"], lang)
    path = url_for(g["slug"], lang)
    alt_en, alt_hi = url_for(g["slug"], "en"), url_for(g["slug"], "hi")
    ui = UI[lang]
    cat_name = CATS[g["cat"]][0 if lang == "en" else 1]
    mins = reading_minutes(g[f"body_{lang}"], lang)
    ld = {
        "@context": "https://schema.org",
        "@type": "Article",
        "headline": title,
        "description": desc,
        "inLanguage": lang,
        "dateModified": g["updated"],
        "mainEntityOfPage": SITE + path,
        "image": SITE + cover,
        "publisher": {"@type": "Organization", "name": "Lebar Book", "url": SITE + "/"},
    }
    crumbs = {
        "@context": "https://schema.org",
        "@type": "BreadcrumbList",
        "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": ui["home"], "item": SITE + "/"},
            {"@type": "ListItem", "position": 2, "name": ui["guides"], "item": SITE + url_for(None, lang)},
            {"@type": "ListItem", "position": 3, "name": title, "item": SITE + path},
        ],
    }
    extra = (
        f'  <script type="application/ld+json">{json.dumps(ld, ensure_ascii=False)}</script>\n'
        f'  <script type="application/ld+json">{json.dumps(crumbs, ensure_ascii=False)}</script>\n'
    )
    same = [x for x in all_guides if x["cat"] == g["cat"] and x["slug"] != g["slug"]]
    others = [x for x in all_guides if x["cat"] != g["cat"]]
    idx = all_guides.index(g)
    related = (same + others[idx % max(1, len(others)):] + others)[:3]
    rel_html = "".join(
        f'<a class="guide-card has-thumb" href="{url_for(r["slug"], lang)}">'
        f'<div class="guide-card-thumb"><img src="{thumb_url(r["slug"], lang)}" alt="" loading="lazy" width="1200" height="675"></div>'
        f'<div class="guide-card-copy"><span class="guide-card-cat">{CATS[r["cat"]][0 if lang == "en" else 1]}</span>'
        f'<strong>{html.escape(r[f"title_{lang}"])}</strong></div></a>'
        for r in related
    )
    toc_html = ""
    if len(toc) >= 3:
        toc_html = '<nav class="guide-toc" aria-label="Contents"><ol>' + "".join(
            f'<li><a href="#{a}">{inline(t)}</a></li>' for a, t in toc
        ) + "</ol></nav>"
    other = alt_hi if lang == "en" else alt_en
    return (
        head(lang, f"{title} | Lebar Book", desc, path, alt_en, alt_hi, extra, og_image=cover)
        + header(lang)
        + f"""
  <main class="guide-wrap">
    <article class="container guide-sheet">
      <nav class="crumbs" aria-label="Breadcrumb"><a href="/">{ui['home']}</a> <span>/</span> <a href="{url_for(None, lang)}">{ui['guides']}</a> <span>/</span> <span>{cat_name}</span></nav>
      <h1>{html.escape(title)}</h1>
      <p class="guide-lead">{html.escape(desc)}</p>
      <div class="guide-meta">
        <span>{ui['updated']}: {g['updated']}</span>
        <span>{mins} {ui['min']}</span>
        <a href="{other}" hreflang="{'hi' if lang == 'en' else 'en'}">{ui['other_lang']}</a>
      </div>
      <figure class="guide-cover">
        <img src="{cover}" alt="{html.escape(title)}" width="1200" height="675" decoding="async" fetchpriority="high">
      </figure>
      {toc_html}
      <div class="guide-body">
{body}
      </div>
      <aside class="guide-cta">
        <div>
          <h2>{ui['cta_t']}</h2>
          <p>{ui['cta_d']}</p>
        </div>
        <a class="btn btn-primary" href="{PLAY}" rel="noopener">{ui['cta_b']}</a>
      </aside>
      <p class="guide-note">{ui['note']}</p>
      <section class="guide-related">
        <h2>{ui['related']}</h2>
        <div class="guide-grid">{rel_html}</div>
        <p><a class="text-link" href="{url_for(None, lang)}">&larr; {ui['all']}</a></p>
      </section>
    </article>
  </main>
"""
        + footer(lang)
    )


def index_page(lang: str, guides: list[dict]) -> str:
    ui = UI[lang]
    path = url_for(None, lang)
    sections = []
    for cat, names in CATS.items():
        items = [g for g in guides if g["cat"] == cat]
        if not items:
            continue
        cards = "".join(
            f'<a class="guide-card has-thumb" href="{url_for(g["slug"], lang)}">'
            f'<div class="guide-card-thumb"><img src="{thumb_url(g["slug"], lang)}" alt="" loading="lazy" width="1200" height="675"></div>'
            f'<div class="guide-card-copy"><strong>{html.escape(g[f"title_{lang}"])}</strong>'
            f'<span>{html.escape(g[f"desc_{lang}"])}</span></div></a>'
            for g in items
        )
        sections.append(
            f'<section class="guide-cat" id="{cat}"><h2>{names[0 if lang == "en" else 1]}</h2><div class="guide-grid">{cards}</div></section>'
        )
    chips = "".join(
        f'<a class="role-pill" href="#{c}">{n[0 if lang == "en" else 1]}</a>'
        for c, n in CATS.items()
        if any(g["cat"] == c for g in guides)
    )
    return (
        head(lang, ui["idx_title"], ui["idx_desc"], path, url_for(None, "en"), url_for(None, "hi"))
        + header(lang)
        + f"""
  <main class="guide-wrap">
    <div class="container">
      <div class="guide-index-head">
        <span class="feature-badge">{len(guides)} {ui['guides_count']} · EN + हिंदी</span>
        <h1>{ui['idx_h1']}</h1>
        <p class="guide-lead">{ui['idx_lead']}</p>
        <div class="share-roles guide-chips">{chips}</div>
      </div>
      {''.join(sections)}
      <p class="guide-note">{ui['note']}</p>
    </div>
  </main>
"""
        + footer(lang)
    )


def sitemap(guides: list[dict]) -> str:
    static = [("/", "1.0", "weekly"), ("/guides/", "0.9", "weekly"), ("/hi/guides/", "0.9", "weekly"),
              ("/support.html", "0.6", "monthly"), ("/privacy.html", "0.5", "monthly"), ("/terms.html", "0.4", "monthly")]
    newest = max(g["updated"] for g in guides)
    rows = [f"  <url><loc>{SITE}{p}</loc><lastmod>{newest}</lastmod><changefreq>{f}</changefreq><priority>{pr}</priority></url>"
            for p, pr, f in static]
    for g in guides:
        for lang in ("en", "hi"):
            rows.append(
                f"  <url><loc>{SITE}{url_for(g['slug'], lang)}</loc><lastmod>{g['updated']}</lastmod>"
                f"<changefreq>monthly</changefreq><priority>0.7</priority></url>"
            )
    return '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n' + "\n".join(rows) + "\n</urlset>\n"


def main() -> None:
    guides = sorted((parse(p) for p in SRC.glob("*.md")), key=lambda g: (list(CATS).index(g["cat"]), g["order"], g["slug"]))
    slugs = [g["slug"] for g in guides]
    dup = {s for s in slugs if slugs.count(s) > 1}
    if dup:
        raise SystemExit(f"duplicate slugs: {dup}")
    known = set(slugs)
    missing_media = known - set(GUIDE_MEDIA)
    if missing_media:
        raise SystemExit(f"missing GUIDE_MEDIA entries: {sorted(missing_media)}")
    for g in guides:
        media = GUIDE_MEDIA[g["slug"]]
        if not media.get("shots"):
            raise SystemExit(f"{g['slug']}: must define at least one screenshot")
        for lang in ("en", "hi"):
            tpath = THUMBS_DIR / lang / f"{g['slug']}.webp"
            if not tpath.exists():
                raise SystemExit(f"missing thumbnail: {tpath}")
            for shot_key, _, _ in media["shots"]:
                spath = SCREENS_DIR / lang / f"{shot_key}.webp"
                if not spath.exists():
                    raise SystemExit(f"missing screen: {spath}")
            for link in re.findall(r"\]\((/(?:hi/)?guides/[^)#]+)", g[f"body_{lang}"]):
                s = link.rstrip("/").split("/")[-1]
                if s not in known:
                    raise SystemExit(f"{g['slug']} ({lang}): broken guide link {link}")
    for lang, out_dir in (("en", ROOT / "guides"), ("hi", ROOT / "hi" / "guides")):
        out_dir.mkdir(parents=True, exist_ok=True)
        for old in out_dir.glob("*.html"):
            old.unlink()
        (out_dir / "index.html").write_text(index_page(lang, guides), encoding="utf-8")
        for g in guides:
            (out_dir / f"{g['slug']}.html").write_text(article_page(g, lang, guides), encoding="utf-8")
    (ROOT / "sitemap.xml").write_text(sitemap(guides), encoding="utf-8")
    print(f"built {len(guides)} guides x 2 languages")


if __name__ == "__main__":
    main()
