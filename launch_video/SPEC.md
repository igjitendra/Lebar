GOAL:    Showcase all 9 real screens of Lebar Book v1.0.14 inside a large centered phone frame with crisp Hindi neural voiceover, Hindi+English on-screen text, and calibrated UI SFX — driving Google Play installs.
OUTPUT:  HyperFrames, 1080 x 1920, 30 fps
TIME:    30.0 s x 30 fps = 900 frames (synced directly to 28.66 s total Hindi voiceover)
LOOK:
  - Stage ground: Deep Obsidian Slate #070B0E with 56 px hairline rules #132219 and warm amber/emerald studio highlights matching user Light+Amber app captures.
  - Phone Hardware: Centered flagship bezel 590 x 1210 px (top 476 px, left 245 px) with brushed metallic border, 32 px screen corners, crisp shadow, showing real cropped captures (922x1890 & 727x1902) without status-bar clutter.
  - Typography: SECDevanagari-Bold + Outfit ExtraBold 48-58 px headlines inside y: 288-455; JetBrains Mono + Outfit 28-32 px English category badges. All `@font-face` loaded from `assets/fonts/`.
OBJECTS: Cropped real screenshots (01_home through 09_settings_widgets), app_icon.png, play_qr.svg, high-contrast touch ring indicator, unified titanium phone bezel.
MOTION:
  - Titles land in 8 frames (0.27 s) power4.out and hold completely still until cut.
  - Tall screens pan/scroll smoothly inside the screen aperture over 2.6-3.2 s ease="power1.inOut".
  - Cut seams hold solid content cleanly through boundary frames (no dark flash transitions).
SHOTS:
  - Scene 1 (0.0-4.5s): Real Home (01_home.png, ₹6,521.35 + P/HD/PH/A) + tap pulse on P. Voice: "काम, ओवरटाइम और रूम खर्च..."
  - Scene 2 (4.5-9.2s): Real Salary Setup (02_salary_setup.png scrolling down to ₹14,000, 28-31d & Paid Sunday ON). Voice: "सैलरी सेट करें और ऐप खुद..."
  - Scene 3 (9.2-13.4s): Real Calendar & Records (03_calendar.png showing green streak & blue PH Sundays). Voice: "एक टैप में हाजिरी..."
  - Scene 4 (13.4-17.5s): Real Room Book (04_room.png showing Mukesh group, QR sync & Paid settle). Voice: "रूम बुक में राशन-किराया..."
  - Scene 5 (17.5-22.15s): Real Tools Checklist (05_tools.png) -> Reports Heatmap (06_reports_top.png) -> Reports PDF (07_reports_bot.png). Voice: "उधार खाता, चेकलिस्ट..."
  - Scene 6 (22.15-26.6s): Real Settings Top (08_settings_top.png: Themes/PIN/8PM) -> Settings Bottom (09_settings_widgets.png: Widgets/.zip). Voice: "हिंदी या इंग्लिश, पाँच रंग..."
  - Scene 7 (26.6-30.0s): End Card: Official App Icon + "Lebar Book" + "Google Play FREE" + Scannable QR Code + Real UI Trio. Voice: "बिल्कुल फ्री डाउनलोड करें..."
BANNED:  Fake CSS mockup cards replacing real app screens, tiny corner thumbnails, blank cut flashes, status-bar clock/battery clutter, unbundled missing fonts, clipped numbers.
QA:      `hyperframes check --json` (0 errors), beat & seam snapshots, decoded MP4 frames across all scenes, `hyperframes audio` (-16 to -14 LUFS social range).
