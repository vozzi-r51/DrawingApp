# Elite upgrade — what was built (2027-01-01)

Owner spec: `docs/elite-upgrade-spec.md`. Full permission, non-stop work.
English-only release 1.2.0: the app, voices and text are English only.

## Characters, voices, lip-sync
- Five final animated friends on Home: Noor, Coco, Bobo, Zimal, Haroon.
  Tap one and they greet the child in their OWN English voice
  (distinct voice per character), with lip-sync animation synced to
  audio playback state and an English speech bubble.
- 72 English clips (`assets/audio/voices/<character>/`):
  per character greeting, 3 praise lines, encouragement, goodbye;
  12 colour names for Noor and Coco; story narration for all 3
  stories. Inventory: `docs/voice-clips.md`.
- Scripted dialogues only (`lib/characters.dart`) — no open AI chat.

## Calm background music
- `assets/audio/music/calm_loop.mp3`: 64s seamless music-box loop,
  generated locally, low volume, ducks under voices.
- Parent mute + volume slider; quick music toggle in the app bar.

## Designs — 1440 ready-made colouring pages
- 10 categories x 144 designs: Animals, Birds, Jungle,
  Mountains and Scenery, Fairies and Dressing, Superheroes,
  Machines and Vehicles, Fruits and Food, Sea Life, Space.
- Every design has an English name and a distinct procedural
  outline scene (seeded variations: subjects, settings,
  decorations). Searchable and browsable with thumbnails.
- Interest categories are choices for every child, never locked.

## 50 skills
- `lib/skills_data.dart`: exactly 50 drawing/colouring skills across
  fine motor, lines and shapes, colours, patterns, nature, animals
  and people, imagination and storytelling. Each has an English
  activity prompt, a guiding character, and stars saved on device
  with voice praise on completion.

## Colouring stories (3 x 6 pages)
- Noor and the Lost Star, Haroon and the Rainbow Rocket,
  Zimal and the Fairy Garden.
- Colour a page (coverage detected from drawing), then the narrator
  tells that part in their own voice with lip-sync and English
  text; the next page unlocks. Progress persists.

## Games (5)
- Colour by Number, Guess the Colour, Shape Hunt,
  Memory Colour Match, Finish the Picture (symmetry).
- Gentle praise via character voices; no timers or punishing scores.

## Drawing, learning, gallery, parents
- Smooth shared canvas (repaint boundaries, stroke thinning):
  12 colours named aloud, 3 brush sizes, stamps, eraser, undo, save.
- Quick Colour pages, Learn (English letters and numbers tracing).
- Gallery persists on device (shared_preferences JSON strokes),
  view and delete saved artwork.
- Parent gate (press-and-hold + maths) protects settings:
  age mode, talk amount, voices, music mute/volume.
- Safety: no ads, chat or external links in the child area, no child
  data, fully offline.

## Verification
- `flutter analyze`: no errors/warnings (only material deprecation
  infos on Flutter 3.50).
- `flutter test`: all tests pass, including catalog counts
  (144/category), 50 skills, stories, dialogues, app smoke test.
- `flutter build web --release`: succeeds; packaged as
  Kids-Drawing-App.zip for delivery.
- Android APK: local sandbox Java networking is broken (Gradle
  cannot download artifacts here), so the APK is built by GitHub
  Actions. Binary assets
  (avatar PNGs, voice MP3s, music) are stored base64-encoded under
  `ci-assets/` and decoded in CI before `flutter build apk --debug`;
  the APK is uploaded as a workflow artifact. The workflow file
  is at `docs/github-actions-build-apk.yml` and must be copied to
  `.github/workflows/build-apk.yml` via the GitHub web UI, because
  the Muse GitHub App has no workflows permission (403).

## Honest limitations
- Designs are procedural outlines, not 1440 hand-drawn illustrations;
  each is a distinct named colourable scene.
- Avatar lip-sync is animated squash/nod synced to playback, not
  phoneme-accurate mouth shapes; full animation MP4s exist locally
  in `assets/avatars/animations/` but are not embedded as video
  players in-app (keeps the app light).
- Gallery saves stroke data on device, not exported PNG files yet.
- iOS build needs a Mac/Xcode.
