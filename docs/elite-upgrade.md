# Elite upgrade — what was built (2027-01-01)

Owner spec: `docs/elite-upgrade-spec.md`. Full permission, non-stop work.

## Characters, voices, lip-sync
- Five final animated friends on Home: Noor, Coco, Bobo, Zimal, Haroon.
  Tap one and they greet the child in their OWN generated English voice
  (distinct voice per character), with lip-sync animation synced to
  audio playback state, plus English + Roman Urdu speech bubble.
- 72 voice clips bundled (`assets/audio/voices/<character>/`):
  per character greeting, 3 praise lines, encouragement, goodbye;
  12 colour names for Noor and Coco; story narration for all 3 stories.
  Inventory and voices: `docs/voice-clips.md`.
- **Urdu voice honesty:** Urdu is not a supported TTS language, so no
  Urdu audio was generated or claimed. Urdu lines are on screen as
  text and ready for human recording (`docs/voice-lines.md`).
- Scripted dialogues only (`lib/characters.dart`) — no open AI chat.

## Calm background music
- `assets/audio/music/calm_loop.mp3`: 64s seamless music-box loop,
  generated locally, low volume, ducks under voices.
- Parent mute + volume slider; quick music toggle in the app bar.

## Designs — 1440 ready-made colouring pages
- 10 categories × 144 designs: Animals, Birds, Jungle,
  Mountains & Scenery, Fairies & Dressing, Superheroes,
  Machines & Vehicles, Fruits & Food, Sea Life, Space.
- Every design has an English + Roman Urdu name and a distinct
  procedural outline scene (seeded variations: subjects, settings,
  decorations). Searchable and browsable with thumbnails.
- Interest categories are choices for every child, never locked.

## 50 skills
- `lib/skills_data.dart`: exactly 50 drawing/colouring skills across
  fine motor, lines & shapes, colours, patterns, nature, animals &
  people, imagination and storytelling. Each has an activity prompt
  (English + Roman Urdu), a guiding character, and stars saved
  on device with voice praise on completion.

## Colouring stories (3 × 6 pages)
- Noor and the Lost Star, Haroon and the Rainbow Rocket,
  Zimal and the Fairy Garden.
- Colour a page (coverage detected from drawing), then the narrator
  tells that part in their own voice with lip-sync and bilingual
  text; the next page unlocks. Progress persists.

## Games (5)
- Colour by Number, Guess the Colour, Shape Hunt,
  Memory Colour Match, Finish the Picture (symmetry).
- Gentle praise via character voices; no timers or punishing scores.

## Drawing, learning, gallery, parents
- Smooth shared canvas (repaint boundaries, stroke thinning):
  12 colours named aloud, 3 brush sizes, stamps, eraser, undo, save.
- Quick Colour pages, Learn (letters, Urdu haroof, numbers tracing).
- Gallery persists on device (shared_preferences JSON strokes),
  view and delete saved artwork.
- Parent gate (press-and-hold + maths) protects settings:
  language, age mode, talk amount, voices, music mute/volume.
- Safety: no ads, chat or external links in the child area, no child
  data, fully offline.

## Verification
- `flutter analyze`: no errors/warnings (only material deprecation
  infos on Flutter 3.50).
- `flutter test`: 7 tests pass, including catalog counts
  (144/category), 50 skills, stories, dialogues, app smoke test.
- `flutter build web --release`: succeeds.
- Android APK: not yet produced in this environment. OpenJDK 17,
  Android SDK (platforms 35/36, build-tools 35.0.1/36.1.0,
  platform-tools) and Gradle 9.5 were installed and the Gradle daemon
  was made to run, but Gradle cannot download its plugin/dependency
  artifacts here: Java HTTPS connections through this environment's
  authenticated egress proxy are reset (curl works, Java does not),
  so `assembleDebug` stops at plugin resolution
  (`org.gradle.kotlin.kotlin-dsl:6.5.7` not found). On a normal
  network, `flutter build apk --debug` should work with the same
  SDK setup.

## Honest limitations
- Urdu voice awaits human recording (lines ready).
- Designs are procedural outlines, not 1440 hand-drawn illustrations;
  each is a distinct named colourable scene.
- Avatar lip-sync is animated squash/nod synced to playback, not
  phoneme-accurate mouth shapes; full animation MP4s exist in
  `assets/avatars/animations/` but are not yet embedded as video
  players in-app (keeps the app light).
- Gallery saves stroke data on device, not exported PNG files yet.
- iOS build needs a Mac/Xcode; Android/web build here.
