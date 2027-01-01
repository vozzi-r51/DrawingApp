# Step 2 — Drawing canvas (MVP core)

Status: started 2027-01-01, after owner approved all 5 final avatars
(Noor, Coco, Bobo, Zimal, Haroon).

## What is built

- `lib/main.dart` — Flutter drawing screen (Android + iPhone, one codebase)
  - Smooth finger canvas with round brush strokes
  - 12 big colours (56–64dp touch targets), named in Urdu and English
  - 3 brush sizes, eraser, undo, clear with child-safe confirmation
  - Language mode: Both (default) / Urdu / English
  - Noor (final design) on screen with a speech bubble; scripted dialogue
    brain only — greeting, first-stroke praise, colour names, undo and
    clear lines. No open AI chat with children.
  - Voice: exact Urdu/English lines are held in `VoiceLabels`/`NoorLines`
    for the human voice artist to record. No robotic TTS in the child area.
- `pubspec.yaml` — Flutter project file; final avatar images listed as assets
- `prototype/index.html` — browser demo of the same canvas so the owner can
  try colours, brush, eraser, undo and Noor's lines before a phone build

## Still needed for a phone build

- Flutter SDK + Android Studio / Xcode on the build machine
  (`flutter create .` once to generate android/ and ios/ folders)
- Avatar PNGs are local assets; they are not yet in this GitHub repo
  because the current push route only carries text files
- Recorded human voice clips (one warm female artist) wired to the lines
- Test with real children (Step 6)

## Done when

A child can open the app and draw with no reading needed.
