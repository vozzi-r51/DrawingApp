# Roadmap — Kids Drawing App (ages 3–7)

Decisions locked on 2027-01-01:

- Android **and** iPhone → Flutter, one codebase
- Urdu **and** English, with warm pre-recorded **human** voices, never robotic TTS
- Child-friendly first: no ads, no chat, no external links, no child data, offline

## Step 1 — Features and design (done)

- Finalise MVP feature list and what waits for later versions
- Age modes: 3–4 and 5–7
- Screens, layout, colours, fonts, big touch targets
- Voice plan: phrase list in Urdu and English, recorded by a human voice artist
- Safety and parent-gate rules
- Avatars: 5 cute, calm, original 3D-style friends (3 animals + girl Zimal + boy Haroon) with own dialogues,
  skills and a scripted dialogue brain (see docs/avatars.md)
- Done when: owner approves features, screens and app name
  (approved 2027-01-01: Kids Drawing, combo features, avatars added)

## Step 2 — Drawing canvas (MVP core, in progress)

- All 5 final avatars approved 2027-01-01; canvas code and browser demo
  built (see docs/step-2-canvas.md)

- Flutter project setup (Android + iOS)
- Smooth finger drawing canvas, 12 big colours, 3 brush sizes
- Eraser, undo, clear with child-safe confirmation
- Human voice labels for colours and tools, Urdu / English / Both modes
- First avatar (Noor) on screen: greeting, colour praise, calm guidance
- Done when: a child can open the app and draw with no reading needed

## Step 3 — Colouring pages and stamps (code done)

- Colouring pages: animals, fruits, vegetables, vehicles, home
- Fill tool for closed shapes
- Stamps/stickers: star, heart, flower, animals, vehicles
- Done when: 5–7 mode can colour a page start to finish

## Step 4 — Gallery and parent area (code done)

- Save artwork as image, in-app gallery
- Parent gate (press-and-hold + simple maths question)
- Parent settings: language, sound on/off, age mode, share/print artwork
- Done when: nothing outside the child area is reachable by a child

## Step 5 — Early learning (code done)

- Shapes tracing and naming (circle, square, triangle…)
- English letters A–Z and Urdu haroof tracing with human voice
- Numbers 1–10 in English and Urdu
- Praise phrases in both languages
- Done when: each activity speaks, shows and lets the child trace

## Step 6 — Testing with real children

- Test with 3–4 and 5–7 age groups, watch where fingers miss or get stuck
- Fix touch targets, speed, sounds and confusion points
- Parent feedback round

## Step 7 — Store release

- Google Play Families policy and Apple Kids Category compliance
- Privacy policy: no data collection, no ads
- Store listing in English and Urdu, screenshots, age rating
- Release Android first, then iPhone


## Elite upgrade (done 2027-01-01)

Owner-ordered full professional upgrade: own character voices with
lip-sync, calm music, 1440 designs (10 categories x 144), 50 skills,
3 narrated colouring stories, 5 games, persistent gallery.
See docs/elite-upgrade.md. Urdu neural voice added 2027-01-01 (72 clips). Remaining:
real-children testing (Step 6), store release (Step 7).
