# Lebar Book (लेबर बुक)

Offline-first Android Flutter app for workers to track **Daily/Monthly Attendance (हाजिरी)**, **Overtime (ओवरटाइम)**, **Advances (एडवांस/खर्ची)**, **Timestamped Photo Proofs**, and **Roommate Expense Splitting (रूम बुक)** — inspired by the offline-first `hive_ce_flutter` + `provider` architecture of [InlitX/streak](https://github.com/InlitX/streak).

## Features (Core MVP)

1. **Lebar Book (हाजिरी, ओवरटाइम और प्रूफ)**
   - Color-coded monthly calendar (`P` Present, `HD` Half Day, `A` Absent) with OT hours & proof-photo indicators.
   - 1-tap Today quick-mark bar + Day Entry bottom sheet (`+1h / +2h / +4h` OT, Advance `₹`, Notes).
   - Photo Proof pipeline: camera/gallery capture, isolate resize (`<= 1080px`) & JPEG compression, automatic bottom black timestamp strip (`dd MMM yyyy • hh:mm a`), and full-screen zoom viewer.
   - Daily Wage (`दिहाड़ी`) and Monthly Salary (`मासिक वेतन`) modes with per-entry rate snapshots so historical months stay accurate when rates change.
   - **Salary Account (पगार का हिसाब):** record salary received/paid per work month; pending balance carries forward month to month (starting from the first recorded payment).
   - **Voice Entry (🎤):** say "आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची" — uses Android's built-in speech screen (no mic permission) and confirms before saving.
   - **Attendance Match (QR):** contractor and worker exchange a month's attendance by QR/code and see exactly which days differ.
2. **Room Book (रूम का खर्चा और हिसाब)**
   - Multiple rooms + 6-character room invite code sharing + archived month history.
   - Quick expense logging (`राशन`, `सब्ज़ी`, `गैस`, `बिजली`, `किराया`, `दूध`, etc.), Paid By selector, custom **Split Among** checkboxes (exclude members when away at village), and optional bill photos.
   - Paise-exact net balance calculation & greedy minimum-transaction settlement (`अमित ➔ राहुल को ₹450 देगा`), one-tap **Paid / चुकता** recording, WhatsApp text & Hindi/English image card sharing, and **Close & Archive Month**.
3. **Reports & Settings (रिपोर्ट, बैकअप और सेटिंग्स)**
   - 6-month Earnings vs Room Expense vs Advance bar chart (`fl_chart`).
   - Contractor Attendance PDF generator (`pdf` package) with embedded photo proofs + WhatsApp share (`share_plus`).
   - **8 languages** — हिंदी, English, বাংলা, नेपाली, اردو (RTL), العربية (RTL), മലയാളം, தமிழ் — and a **currency picker** (₹, AED, SAR, QAR, KWD, OMR, BHD, NPR, BDT, PKR, LKR, MYR, SGD, USD, EUR, GBP). Translations live in `tool/i18n/tr/*.tsv` (see `tool/i18n/gen_translations.py`).
   - Light/Dark/System theme, Light/Dark/System theme, Fingerprint/PIN App Lock (`local_auth`), and full `.zip` backup & restore including all proof & bill images.
   - Optional **AES password** on backups and a weekly **backup reminder** so records are not lost with the phone.

## Building Locally or via GitHub Actions

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

Or push to GitHub on `main` / `master`: `.github/workflows/build-apk.yml` automatically analyzes, tests, and creates signed `LebarBook.apk` and `LebarBook.aab` releases.

## Support, Website & Legal
- **Website:** https://lebarbook.procsctools.in
- **Support & Help:** https://lebarbook.procsctools.in/support.html · `contact@procsctools.in`
- **Privacy Policy:** https://lebarbook.procsctools.in/privacy.html · [PRIVACY_POLICY.md](PRIVACY_POLICY.md)
- **Terms of Use:** https://lebarbook.procsctools.in/terms.html
