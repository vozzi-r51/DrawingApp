# Kids Drawing

A child-friendly drawing and early-learning app for children aged **3 to 7 years**.

- **Platforms:** Android (what ships), plus a web build. **No iOS build yet** —
  see the platform note below.
- **Languages:** Urdu (اردو) and English, switchable any time — the whole
  layout flips to right-to-left in Urdu, and **every** child-facing line is
  translated: games, Art Lab (all 50 skills), stories (all 24 pages), the
  learning tracker and the story reader
- **Voices:** Each of the 5 characters has their own English voice
  (72 clips) with lip-sync animation while speaking. Urdu has **no recordings
  yet**, so in Urdu the friends are silent rather than speaking English under
  Urdu text ("audio clips baad mein"). See docs/voice-clips.md
- **Dialogues:** **50 approved lines per friend** (250 in total), grouped by
  feature — drawing, colouring, quick fill, games, stories, Art Lab,
  learning, praise, encouragement, mistakes, goodbye — each line written in
  **Urdu and English**. Scripted only, never open-ended chat.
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

- 5 animated friends (Noor, Coco, Bobo, Zimal, Haroon) with close-up 3D
  portraits, own voices, lip-sync and **72 scripted lines each** — ten for
  every game, story, Art Lab and learning moment, all bilingual
- Soft **3D look** across the whole app: warm gradient backgrounds, layered
  depth cards, pressable buttons, per-section colour identities — and every
  activity screen (all 10 games, the story reader, Art Lab activities and the
  learning board) sits on its own 3D gradient with a floating app bar
- **Onboarding** with an offline child profile (name, age, best friend,
  language) — stored on the device only, no account, no photo
- **Adventure path:** each finished step unlocks the next activity
  (draw → quick colour → designs → stories → games → Art Lab → learn →
  gallery), with a "you unlocked something new" message
- Smooth drawing canvas: 12 colours named aloud, 3 brush sizes,
  **bucket / quick fill**, stamps, eraser, undo, save to gallery
- **32 hand-drawn colouring pages** (replacing the old procedural
  outlines) across Animals, Birds, Jungle, Scenery, Fairies, Superheroes,
  Machines, Fruits & Food, Sea Life and Space (3-4 pages in every category). Thick black outlines on pure
  white, large fill-friendly regions, searchable, bilingual titles, and every
  page opens in the canvas with one-tap bucket fill.
- **Vector Art Engine (new, prototype):** a hand-authored SVG baby elephant
  with 37 regions (30 independently colourable) painted entirely from code —
  no raster images, no image services, ~22 KB of source, crisp at any zoom.
  Tap-to-fill with exact `Path.contains` hit-testing, palette plus any custom
  colour, brush and eraser on their own layer, undo/redo, pinch-zoom and pan,
  save/restore on the device and PNG export. The existing colouring pages are
  untouched; see `docs/vector-engine.md`.
- **Guided colouring** on every page: three gentle steps ("fill the big
  shapes", "now the small bits", "add your own touch") with the same 1-2-3
  bar as the games — a brush stroke and a bucket fill both count, finished
  steps are remembered on the device, and one lamp tap switches the guide
  off for free colouring
- **Quick Colour** uses the same canvas: four very simple first pages
  (apple, fish, house, flower) for the littlest artists
- 50 drawing/colouring skills, **each with three gentle steps** (the skill's own
  prompt, then two small stretches for its group) and stars saved on device
- 4 colouring stories (6 pages each, **24 hand-drawn pages**), narrated page
  by page as the child colours and fully bilingual: *Noor and the Lost Star*,
  *Haroon and the Rainbow Rocket*, *Zimal and the Fairy Garden* and
  *Bobo and the Honey Hunt*
- 10 child-friendly games (Colour by Number, Guess the Colour, Shape Hunt,
  Memory Match, Finish the Picture, Bubble Pop, Odd One Out, **Count and Tap**,
  **First Letter**, **Pattern Path**) — each with its own animated friend and
  its own 3D colour world, and **three gentle levels** in all ten (more
  choices, more rounds, a fading guide — same forgiving rules)
  (Noor, Coco, Bobo, Zimal, Haroon talk and react while the child plays) —
  plus learning (letters and numbers tracing), a persistent gallery, the
  parent gate and settings
- **Today's job** on the home screen: one small activity (a colouring page, an
  Art Lab skill, a story, a game or a drawing prompt) picked by the date, so it
  changes every day with no network and no account — plus a gentle 🔥 streak
  that never punishes a missed day
- **Art show-off view:** tap a saved drawing and it opens in a warm paper
  frame with the child's own name under it, one picture per page (swipe
  between drawings) with a friend standing beside it
- **Reward badges:** a shelf of 12 trophies earned from real progress
  (first drawing, ten stars, three days in a row, a whole story…) with plain
  progress bars — earned badges are never taken away
- **Parent report:** the parent area opens with "what your child has
  finished" — stars, drawings saved, first steps ticked off, story pages read
  and Art Lab skills practised — read from the device, never uploaded

## Documents

- [Roadmap](ROADMAP.md)
- [Elite upgrade](docs/elite-upgrade.md)
- [Voice clips](docs/voice-clips.md)
- [Avatars](docs/avatars.md)

## Status

**Platform: Android only for now.** The app builds and is signed for Android
(`com.vozzi.kidsdrawing`); `ios/` contains a leftover asset folder and cannot
be built — see [ios/README.md](ios/README.md). No iPhone or iPad build is
promised to a parent until an Xcode project exists.

Release process: [docs/release-signing.md](docs/release-signing.md) (keystore,
Play App Signing, what CI proves) and
[docs/play-families.md](docs/play-families.md) (Designed for Families
checklist). Store material (icon, feature graphic, listing text in English and
Urdu, privacy policy) lives in [docs/store/](docs/store/listing.md) and
[docs/privacy-policy.md](docs/privacy-policy.md).

Fonts are bundled, not borrowed: Fredoka (English) and Noto Nastaliq Urdu
(Urdu) live in `ci-assets/fonts/` with their OFL licences and are declared in
`pubspec.yaml`, so Urdu looks the same on every device. Nastaliq gets extra
leading in the theme, and drawing canvases stay left-to-right in both
languages. Urdu has no voice recordings yet, so the friends stay silent in
Urdu rather than speaking English under Urdu text.

**Shipping 1.5.0? Start with [`docs/ship-checklist.md`](docs/ship-checklist.md)**
and the release notes in [`docs/release-1.5.0.md`](docs/release-1.5.0.md). Three
blockers stand between the code and the store, and all three need a person with a
phone or an account.

Release 1.4.0 (2027-01-01) — `1.4.0+27`, `com.vozzi.kidsdrawing`, adaptive
icon, R8 + split APKs, real signing, Android-only stated plainly. Notes:
[docs/release-1.4.0.md](docs/release-1.4.0.md).

Release 1.3.0 (2027-01-01): Urdu + English, 50 lines per friend,
close-up 3D avatars, 3D theme, onboarding, offline profile, unlock path
and bucket fill. Verified with
`flutter analyze`, `flutter test` and `flutter build web --release`.
Android APK: binary assets are stored base64-encoded under
ci-assets/ and decoded in CI before building. The workflow file
is ready at docs/github-actions-build-apk.yml; copy it to
.github/workflows/build-apk.yml in the GitHub web UI to enable
automatic APK builds (the Muse GitHub App lacks workflows
permission to create it directly).
Repository: vozzi-r51/DrawingApp ("For kids age 3 to 7").
