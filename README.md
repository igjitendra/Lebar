# Lebar Book (लेबर बुक)

Offline-first Android Flutter app for workers to track **Daily/Monthly Attendance (हाजिरी)**, **Overtime (ओवरटाइम)**, **Advances (एडवांस/खर्ची)**, **Timestamped Photo Proofs**, and **Roommate Expense Splitting (रूम बुक)** — inspired by the offline-first `hive_ce_flutter` + `provider` architecture of [InlitX/streak](https://github.com/InlitX/streak).

## Features (Core MVP)

1. **Lebar Book (हाजिरी, ओवरटाइम और प्रूफ)**
   - Color-coded monthly calendar (`P` Present, `HD` Half Day, `A` Absent) with OT hours & proof-photo indicators.
   - 1-tap Today quick-mark bar + Day Entry bottom sheet (`+1h / +2h / +4h` OT, Advance `₹`, Notes).
   - Photo Proof pipeline: camera/gallery capture, isolate resize (`<= 1080px`) & JPEG compression, automatic bottom black timestamp strip (`dd MMM yyyy • hh:mm a`), and full-screen zoom viewer.
   - Daily Wage (`दिहाड़ी`) and Monthly Salary (`मासिक वेतन`) modes with per-entry rate snapshots so historical months stay accurate when rates change.
2. **Room Book (रूम का खर्चा और हिसाब)**
   - Multiple rooms + 6-character room invite code sharing + archived month history.
   - Quick expense logging (`राशन`, `सब्ज़ी`, `गैस`, `बिजली`, `किराया`, `दूध`, etc.), Paid By selector, custom **Split Among** checkboxes (exclude members when away at village), and optional bill photos.
   - Paise-exact net balance calculation & greedy minimum-transaction settlement (`अमित ➔ राहुल को ₹450 देगा`), one-tap **Paid / चुकता** recording, WhatsApp text & Hindi/English image card sharing, and **Close & Archive Month**.
3. **Reports & Settings (रिपोर्ट, बैकअप और सेटिंग्स)**
   - 6-month Earnings vs Room Expense vs Advance bar chart (`fl_chart`).
   - Contractor Attendance PDF generator (`pdf` package) with embedded photo proofs + WhatsApp share (`share_plus`).
   - Instant **हिंदी / English (Hinglish)** switch, Light/Dark/System theme, Fingerprint/PIN App Lock (`local_auth`), and full `.zip` backup & restore including all proof & bill images.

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
