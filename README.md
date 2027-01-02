# Kids Drawing

A drawing and colouring app for children aged **3 to 7**, in English and Urdu,
offline, portrait, Android.

> Open → draw or colour → see your picture. That is the whole app.

P1 of the v2 rebuild is in progress: the old product (skills, games, stories,
the world map, avatars, voices, stars, the unlock chain, landscape) has been
removed and replaced by three screens and one parent area.
Read `docs/audit-v2.md` for the audit and `docs/plan-v2.md` for the plan.

## What is in the app

| | |
| --- | --- |
| **Home** | one waving pixel-pencil mascot, a big **Draw** door, a big **Colour** door, the newest pictures, and a settings button behind a grown-up gate |
| **Draw** | blank paper, 12 colours, brush / eraser / bucket / undo, three brush sizes, save |
| **Colour** | seven doors (Animals, Birds, Sea, Machines, Space, Patterns, More) → 40 line-art pages, every one open from the first launch |
| **My Pictures** | the child's own saved pictures, delete one or all (parent area) |
| **For parents** | language (English / اردو), delete all pictures, privacy policy, version |

Nothing is locked, and the app is silent: there are no voices, no music and no
sound switch that would control nothing. There are no scores, stars, badges,
timers, streaks or daily jobs. No adverts, no analytics, no accounts, and the release APK asks for **no
permission at all** — not even INTERNET.

## Build and test

CI does this on every push (`.github/workflows/build-apk.yml`, 15 steps):
decode the binary assets, generate a throwaway signing key, `flutter analyze`,
`flutter test`, build the release APK and AAB, then prove the merged manifest
has no INTERNET permission and the version matches `pubspec.yaml`.

There is no Flutter SDK in this workspace, so **all build and test results in
the phase reports come from a CI run id** — never from a local run.

## Where things live

```
lib/screens/     home, canvas, colour doors, colour pages, gallery, parent area
lib/store/       settings (language, sound) and pictures (one PNG folder)
lib/canvas/      the drawing engine — canvas, isolate fill, file store, palette
lib/data/        the seven doors and the forty pages
lib/design/      tokens, theme, component library
tool/mascot/     make_pencil.py — the mascot, reproducible
docs/            audit, plan, privacy policy, device checklist, store material
```

## Platform

Android only for now. There is no iOS build, and nothing in the app requires
one: no network, no accounts, no platform services beyond a private folder.
