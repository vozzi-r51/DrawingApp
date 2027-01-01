# Kids Drawing

A child-friendly drawing and early-learning app for children aged **3 to 7 years**.

- **Platforms:** Android and iPhone (one Flutter codebase)
- **Languages:** Urdu and English
- **Voices:** Each of the 5 characters has their own voice in **Urdu and
  English** (72 + 72 clips) with lip-sync. Urdu uses human-like Microsoft
  neural voices (ur-PK Uzma/Asad, distinct pitch/rate per character) —
  not robotic TTS. Parent language setting: Urdu only, English only, or
  Both (Urdu first, then English). See docs/urdu-voice-clips.md
- **Safety:** No ads, no chat, no external links in the child area, no child account,
  no personal data collection, works offline
- **Parent controls:** Settings, language, sound, sharing and printing sit behind a parent gate

## Age modes

| Mode | Age | Focus |
| --- | --- | --- |
| Chhotay Artist | 3–4 | Free scribbling, big colours, stamps, sounds, praise |
| Baray Artist | 5–7 | Colouring pages, shapes, letter/number tracing, saving artwork |

## Documents

- [Roadmap](ROADMAP.md)
- [Step 1 — Features and design](docs/step-1-features-design.md)
- [Avatars](docs/avatars.md) — 5 calm 3D-style friends (3 animals + girl Zimal + boy Haroon) who talk, appreciate and teach during activities

## Elite upgrade (2027-01-01)

- 5 animated friends with own voices, lip-sync and calm background music
- 1440 ready-made colouring designs (10 categories x 144), searchable
- 50 drawing/colouring skills with stars saved on device
- 3 colouring stories (6 pages each), narrated page by page as the
  child colours
- 5 drawing/colouring games, learning (letters/haroof/numbers),
  persistent gallery, parent gate and settings
- Details: [Elite upgrade](docs/elite-upgrade.md) ·
  [Voice clips](docs/voice-clips.md)

## Status

Elite upgrade built and verified 2027-01-01: `flutter analyze` clean
(info-level deprecations only), 7 tests pass, web release build succeeds.
Android SDK/Gradle are installed locally, but the APK build is blocked in
this environment because Java cannot download Gradle plugin artifacts
through its authenticated egress proxy (see docs/elite-upgrade.md).
Repository: vozzi-r51/DrawingApp ("For kids age 3 to 7").
