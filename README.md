# Kids Drawing

A child-friendly drawing and early-learning app for children aged **3 to 7 years**.

- **Platforms:** Android and iPhone (one Flutter codebase), plus web build
- **Language:** English only
- **Voices:** Each of the 5 characters has their own English voice
  (72 clips) with lip-sync animation while speaking.
  See docs/voice-clips.md
- **Music:** Calm background music loop, ducks under voices,
  parent mute and volume control
- **Safety:** No ads, no chat, no external links in the child area,
  no child account, no personal data collection, works offline
- **Parent controls:** Settings and sound sit behind a parent gate

## Age modes

| Mode | Age | Focus |
| --- | --- | --- |
| Little Artist | 3-4 | Free scribbling, big colours, stamps, sounds, praise |
| Big Artist | 5-7 | Colouring pages, shapes, letter/number tracing, saving artwork |

## Features

- 5 animated friends (Noor, Coco, Bobo, Zimal, Haroon) with own
  voices, lip-sync, praise and encouragement so children stay engaged
- Smooth drawing canvas: 12 colours named aloud, 3 brush sizes,
  stamps, eraser, undo, save to gallery
- 1440 ready-made colouring designs (10 categories x 144):
  Animals, Birds, Jungle, Mountains and Scenery, Fairies and
  Dressing, Superheroes, Machines and Vehicles, Fruits and Food,
  Sea Life, Space. Searchable, with thumbnails
- 50 drawing/colouring skills with stars saved on device
- 3 colouring stories (6 pages each), narrated page by page as the
  child colours
- 5 drawing/colouring games, learning (English letters and numbers
  tracing), persistent gallery, parent gate and settings

## Documents

- [Roadmap](ROADMAP.md)
- [Elite upgrade](docs/elite-upgrade.md)
- [Voice clips](docs/voice-clips.md)
- [Avatars](docs/avatars.md)

## Status

English-only release 1.2.0 (2027-01-01). Verified with
`flutter analyze`, `flutter test` and `flutter build web --release`.
Android APK: binary assets are stored base64-encoded under
ci-assets/ and decoded in CI before building. The workflow file
is ready at docs/github-actions-build-apk.yml; copy it to
.github/workflows/build-apk.yml in the GitHub web UI to enable
automatic APK builds (the Muse GitHub App lacks workflows
permission to create it directly).
Repository: vozzi-r51/DrawingApp ("For kids age 3 to 7").
