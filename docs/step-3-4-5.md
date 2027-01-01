# Steps 3–5 — Colouring, gallery/parents, learning

Built non-stop on 2027-01-01 after owner said approval is not needed
at every step and asked for full avatar animation (done, see
docs/animation.md).

## Step 3 — Colouring pages and stamps (`lib/colouring.dart`)
- Pages: Seb/Apple, Machli/Fish, Ghar/House, Phool/Flower outlines
- 12 colours, tap-to-place stamps (sitara, dil, phool, sooraj, titli)
- Undo, specific praise, no wrong state or timer
- Same pages and stamps are in the browser demo

## Step 4 — Gallery and parent area (`lib/gallery_parent.dart`)
- Save button on the draw screen; saved artwork appears in Gallery
- Parent gate: press-and-hold 2 seconds + simple maths question
- Parent settings: language Both/Urdu/English, age mode 3–4 / 5–7,
  avatar talk normal/kam/band, sound on/off
- On-device image-file saving wires in with the phone build

## Step 5 — Early learning (`lib/learning.dart`)
- English letters with Urdu word pairs (A — Apple, Seb …)
- Urdu haroof (Alif — Anaar, Bay — Bakri …)
- Numbers 1–10 in Urdu and English (Ek — One … Das — Ten)
- Finger tracing over a big soft character, specific praise

## App shell (`lib/main.dart`)
- Tabs: Draw, Colour, Learn, Gallery; parents behind the lock gate
