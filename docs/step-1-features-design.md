# Step 1 — Features and design

Kids drawing app, ages 3–7, Android + iPhone, Urdu + English human voices.

## 1. App name (approved 2027-01-01)

**Kids Drawing** — approved by the owner, together with the combo feature
plan, Both (Urdu + English) language mode, one warm female human voice,
and animals + fruits as the first colouring set.

## 2. Age modes

Parent chooses once, behind the parent gate. The child never sees settings.

### Chhotay Artist (3–4)

- Free drawing only, very big buttons, no reading anywhere
- 8–12 colours, thick brush default, stamps, happy sounds
- No "wrong" state, no scores, no timers
- Clear/undo protected so one accidental tap cannot erase the artwork

### Baray Artist (5–7)

- Everything above, plus colouring pages and fill tool
- Shapes, letters, Urdu haroof and numbers tracing
- Save artwork to gallery, gentle challenges ("Can you colour the apple red?")

## 3. Screens

1. **Home** — four big picture buttons: Draw, Colour, Learn, My Gallery.
   Tapping a button speaks its name in the chosen language.
2. **Draw** — canvas fills most of the screen; colour circles along the
   bottom; brush, eraser, stamps, undo on one side; all icons, no text needed.
3. **Colour** — grid of outline pictures (animals, fruits, vehicles, home),
   then the same canvas with fill tool.
4. **Learn** — shapes, letters, haroof, numbers; big dotted tracing path,
   human voice says the name, praise when finished.
5. **My Gallery** — saved drawings as big thumbnails; delete/share only
   behind the parent gate.
6. **Parent area** — language (Urdu / English / Both), sound, age mode,
   share/print, about and privacy. Entry: press-and-hold plus a simple
   maths question a 3–7 year old cannot answer.

## 4. Human voices, not robotic

- No text-to-speech anywhere in the child area.
- Short pre-recorded clips by a warm adult human voice (friendly teacher tone),
  bundled inside the app so it works fully offline.
- Same voice artist for Urdu and English if possible, so the child hears one
  familiar person.
- Phrase groups to record:
  - Colours: "Laal", "Red", "Neela", "Blue" … (12 colours × 2 languages)
  - Tools and screens: "Draw", "Rang bharo", "Colour", "Eraser" …
  - Praise: "Shabash!", "Well done!", "Bohat khoob!", "Great job!"
  - Shapes, letters, haroof, numbers
  - Gentle prompts: "Apple ko laal rang do", "Colour the apple red"
- Language modes: Urdu only, English only, or Both
  (tap red → "Laal — Red"). Default: Both, because it quietly teaches
  vocabulary in both languages. Parent can change it.
- Recording needs the voice artist's written consent for app use;
  keep clips short, clean and at consistent volume.

## 5. Design rules for small hands

- Touch targets at least 56–64dp, well spaced; nothing important in corners
- Rounded, friendly font for English; clear Urdu font (Naskh style) for
  haroof so letter shapes are easy to copy
- Bright but not neon colours, white/cream canvas, high contrast outlines
- Icons always paired with voice; text is decoration, never required
- No pop-ups, no ads, no external links, no purchases in the child area
- Works offline; no account, no child name/photo/data collected
- Sound effects soft and short, with parent-controlled mute

## 6. Skills the app builds

- Fine motor control and finger strength (drawing, tracing)
- Hand–eye coordination
- Colour, shape, letter, haroof and number recognition
- Urdu and English listening vocabulary
- Creativity, patience, finishing a task, pride in saved artwork

## 7. Technology recommendation

- **Flutter** — one codebase for Android and iPhone, smooth custom canvas
- Local storage only (drawings and settings on the device)
- Bundled audio files for human voices, no streaming
- Save artwork as PNG for gallery/share/print

## 8. MVP scope

In version 1: Draw, Colour (first picture set), stamps, gallery,
parent gate, Urdu/English/Both human voices, offline, no ads.

Later: full Learn tracing set, more colouring packs, printable sheets,
parent progress view. No social features, ever, for this age group.

## 9. Avatars (added 2027-01-01, owner request)

5 cute, adorable, calm avatars (3 animals + girl Zimal + boy Haroon) in an original 3D animated-film style,
each with its own personality, dialogues, skills and a scripted dialogue
"brain" that appreciates and talks with the child during activities.
Full plan: [avatars.md](avatars.md).

## 10. Step 1 decisions

Approved: name **Kids Drawing**, combo features, Both language mode,
one warm female human voice, animals + fruits first colouring set,
avatars as above. Avatar roster and voice casting: see avatars.md.
