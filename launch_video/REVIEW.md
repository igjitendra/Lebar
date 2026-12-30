# Lebar Book 30s Launch Video — Delivery Review

## Creative Decisions & Alternatives
- **Built:** `LebarBook_Launch_30s.mp4` (`1080×1920`, `30 fps`, `30.0 s`) — 7 seamless Obsidian Editorial scenes showcasing all **9 live `v1.0.14` phone screenshots** (`assets/real_screens/01_home.png` through `09_settings_widgets.png`) inside a large centered `590×1210` Titanium phone frame with centered bilingual **Hindi headings + English tech badge pills**.
- **Voiceover & SFX:**
  - Track 1 (`vo-1`..`vo-7`): 7 non-overlapping Hindi neural voiceover segments (`hi-IN-MadhurNeural`, `+18%`, silence-trimmed to `28.66 s` total speech across the `30.0 s` timeline).
  - Track 2–3: Pixabay UI SFX (`pop`, `whoosh-short`, `click`, `ping`, `impact-bass-1`, `sparkle` — credits in `assets/sfx/CREDITS.md`) placed on transitions and interactive UI callouts (`0.24`–`0.42` volume under voiceover). No third-party background music bed was generated without user-supplied audio/HeyGen music auth; an optional instrumental track can be layered cleanly onto `<audio data-track-index="4">` anytime.
- **Alternative rejected:** Synthetic CSS mockup cards (rejected by user in favor of large centered real `v1.0.14` app captures showcasing Salary 28–31d, Paid Sunday, Streak Calendar, Room QR Sync, Tools/Udhaar, Heatmap/PDF Reports, Themes/Widgets/.zip Backup, and Play Store QR end card).

## Verification & Measurements (Post-Final-Edit)
- **`hyperframes check --strict --json` (`revision 4b0a6356`):**
  - `lint`: `0` errors, `0` warnings (`8` files scanned).
  - `runtime`: `0` errors, `0` warnings.
  - `layout`: `0` errors, `0` warnings across `10` timeline samples and `23` overlap passes.
  - `contrast`: `16/16` passed (`0` warnings).
  - `craft`: `0` errors, `0` warnings across `240` samples.
  - `audio`: `0` errors, `0` warnings.
- **Rendered File (`LebarBook_Launch_30s.mp4`, `--quality delivery --workers 2`):**
  - `ffprobe`: `1080×1920`, `H.264`, `30 fps`, exact `30.000000 s` (`8,437,566 bytes` / `8.1M`, `2,250,017 bps`), paired with `AAC stereo` (`48000 Hz`).
  - `hyperframes audio`: Integrated loudness `-16.2 LUFS`, short-term max `-11.7 LUFS`, sample/true peak `-1 dBTP`, `0` clipping events (`clipping.count: 0`), classified `voice` (`confidence: 0.9`), active span `0.146 s` to `29.861 s`.
  - **Audio notice:** Sound was verified instrumentally (`hyperframes audio` signal analysis + waveform onset/loudness telemetry) and checked via extracted MP4 frame alignment, not listened to directly by ear in this CLI environment.
- **Decoded MP4 Visual Inspection:** Extracted 5 frames directly from `LebarBook_Launch_30s.mp4` (`1.5 s`, `6.8 s`, `15.5 s`, `24.4 s`, `28.5 s`) via `ffmpeg` and verified ring alignment (`#s1-tap-ring`, `#s3-ring`, `#s4-settle-ring`, `#s4-qr-ring`), smooth `scene6` push wipe (`← सेटिंग्स`), and full centered `scene7` trio thumbnails with zero edge clipping.

## Weakest Shot & Future Iteration
- **Scene 5 (`17.5 s–22.15 s`):** Shows `05_tools.png`, `06_reports_top.png`, and `07_reports_bot.png` (`4.65 s` total, ~`1.5 s` each) cleanly via horizontal/vertical screen slides; adding focused highlight rings around the Attendance Heatmap (`12 सप्ताह`) and PDF Export row (similar to Scenes 1, 3, and 4) could draw even sharper viewer eye-line during voiceover narration.

## Intentional Exceptions & Preview
- **`[data-layout-ignore]`:** Large centered Titanium phone containers (`#s1-phone`..`#s6-phone`, `left: 245px; top: 488px; width: 590px; height: 1210px`) and the bottom 3-screen showcase (`#s7-trio`) use `data-layout-ignore`, while all headlines, English category pills, wordmark, and Play Store CTA sit inside safe bands.
- **`[data-hold]`:** Deliberate reading holds on scene headlines (`.header-box`) and end-card copy (`#s7-safe`) so viewers have time to read real mobile UI screenshots without busy background jitter.
- **Live preview command:** Run `npx hyperframes preview` (with `HYPERFRAMES_BROWSER_PATH` if inspecting locally) inside `launch_video/`.
