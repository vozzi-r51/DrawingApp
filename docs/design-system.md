# Design system — Kids Drawing v2

This file documents what is **actually implemented**, not what we would like to
build. Every value below exists in `lib/design/tokens.dart` or
`lib/design/components/`, and where a rule can be broken by accident there is a
test that fails when it is (`test/home_layout_test.dart`,
`test/build_gates_test.dart`, `test/l10n_test.dart`, `test/nastaliq_test.dart`).

Audience: anyone touching a screen. Three rules cover most of it — **one accent
per screen, nothing smaller than a child's thumb, and no decoration the child
did not ask for.**

---

## 1. Colour — `Palette`

Paper and ink are fixed; accents are per door and never mix on one screen.

| Token | Hex | Used for |
| --- | --- | --- |
| `paper0` | `#FFFBF3` | cards, sheets, the surface a card sits on |
| `paper1` | `#FFF6E9` | app background (every `Scaffold`) |
| `paper2` | `#F6E3C7` | sunken areas, disabled fills, thumbnail placeholder |
| `paperEdge` | `#E8D3B4` | 1 dp cut edge, dividers |
| `paperWhite` | `#FFFFFF` | the drawing paper, labels on a filled accent |
| `ink900` | `#3A2B20` | headings |
| `ink700` | `#4A3728` | body strong, icons |
| `ink500` | `#7A6350` | secondary text, hints |
| `ink300` | `#A8968A` | disabled, broken image, placeholder |
| `primary` / `peachDeep` | `#E85F3C` | Draw door, primary buttons |
| `peach` | `#FF9E7A` | primary light |
| `grape` | `#B79CF0` | Colour door |
| `mint` | `#7FD8A2` | success |
| `sky` | `#7FC4F5` | colouring, information |
| `rose` | `#F79AB8` | pictures |
| `mango` | `#FFC24B` | attention, never a reward |
| `error` | `#C4452F` | destructive actions (delete) |

Rules:

1. Body text keeps **≥ 4.5:1** against its paper; icons **≥ 3:1**.
2. **One accent per screen.** Home is paper plus two accents (one per door, the
   only place two are allowed, because they are the two choices).
3. Colour never carries meaning alone — every state also changes an icon, a
   label or a shape.
4. `mango` is *not* a reward colour. There are no rewards.

The colour-door accents live in `lib/data/pages.dart` with the categories, so a
category is defined in exactly one place.

---

## 2. Space — `Space`

A 4-based scale. No other numbers in layout code.

| Token | dp | Typical use |
| --- | --- | --- |
| `s1` | 4 | inside a chip, between a label and its value |
| `s2` | 8 | icon-to-label, between thumbnails |
| `s3` | 12 | grid gutters, card padding |
| `s4` | 16 | screen edge inset, gaps between doors |
| `s5` | 24 | between sections |
| `s6` | 32 | page padding, hero spacing |
| `s7` | 48 | rare: empty-state breathing room |

---

## 3. Shape and depth — `Radii`, `Elevation`

| Token | dp |
| --- | --- |
| `Radii.sm` | 12 |
| `Radii.md` | 20 |
| `Radii.lg` | 28 (door cards, dialogs) |
| `Radii.pill` | 999 |
| `Radii.canvas` | 24 (the drawing paper) |

`Elevation.e0…e3` are the only shadows. A card gets **one** shadow; two stacked
shadows read as dirt on a cheap screen. Home's doors sit flat on the paper (no
shadow) because their colour already separates them.

---

## 4. Type — `TypeScale`

| Style | Size / height | Use |
| --- | --- | --- |
| `display` | 34 / 40 | a number a parent reads (the gate) |
| `title` | 26 / 32 | door labels |
| `heading` | 20 / 26 | screen titles, sheet titles |
| `body` | 17 / 24 | everything a child might read |
| `caption` | 14 / 20 | secondary lines |
| `micro` | 12 / 16 | version, legal |

Fonts: **Fredoka** for English, **Noto Nastaliq Urdu** for Urdu, both bundled.

`TypeScale.forLanguage(style, urdu: true)` adds **+2 px** optical size and a
**1.55× line height** and removes letter spacing. That is what stops Nastaliq
descenders and diacritics clipping; `test/nastaliq_test.dart` protects the maths.
System text scale is clamped to **0.9 – 1.5**.

Urdu and English are never mixed on a screen: one is chosen, the whole screen
follows, including direction (`Directionality` is set once in `app.dart`).

---

## 5. Interaction — the size rules

| Control | Minimum | Where |
| --- | --- | --- |
| Primary child target | **72 dp** | doors, strip, page tiles, category cards |
| Any tappable child control | 56 dp (`kChildTapTarget`) | tool buttons, swatches |
| Absolute floor | 48 dp (`kMinTapTarget`) | never below this, for anyone |
| Colour swatch | 54 dp (62 when selected) | the canvas colour bar |
| Parent-only control | 48 dp target / 44 dp visual | the one gear on Home |

The gear is the only control on a child-facing screen that is not 72 dp, and it
is deliberately a **parent** control: it opens the grown-up gate. `home_layout_test`
asserts every other target on Home (both doors, the pictures strip) is at least
72 dp.

Feedback on press is a material ripple plus a 2 dp drop — never a sound (there
is no audio in the app) and never a score.

---

## 6. Components (`lib/design/components/`)

| Component | What it is for | Key parameters |
| --- | --- | --- |
| `AppButton` | the only button: pill, ink outline, 3 dp thickness edge, presses down | `label, onPressed, size (hero/primary/standard), variant (filled/tonal/outline/ghost), icon, accent, expand, loading, locked` |
| `AppIconButton` | icon-only action with a 48 dp hit area | `icon, onPressed, size, selected, accent, semanticLabel` |
| `AppTile` | a tappable card with art, title, subtitle | `title, subtitle, art, size, accent, selected, onTap, trailing` |
| `PaperSheet` | the bottom sheet shell (28 dp top corners, grabber) | `title, body, child, action, leading, heightFactor` |
| `EmptyState` | nothing-here state with an invitation | `message, art, actionLabel, onAction` |
| `LoadingState` / `ErrorState` | the honest middle and bad ends | `message, onRetry` |
| `PaperChip` / `PaperTag` / `PaperRibbon` | small labels and ribbons | text, colour |

Screens on Home build their own two "door" cards (`_DoorCard` in
`lib/screens/home.dart`) rather than `AppTile`: a door is not a list row — it is
half the screen, its icon scales with it (30 % of the card height, clamped
28–72 dp), and it carries one word.

Deliberately **not** in the library: `ProgressRibbon` was deleted with the
product it served. There are no progress bars, no stars, no badges, no streaks
and no timers anywhere in the app (R6).

---

## 7. Home layout — the vertical budget

The one screen where the numbers had to be measured rather than chosen.

```
360×740 phone with 72 dp of system bars  →  668 dp of usable height
 8   top breathing room
72   mascot (96 when the screen is ≥ 700 dp)
12   gap
···  two doors, flexing 1:1, separated by 16
72   pictures strip (88 when ≥ 700 dp)
 8   bottom breathing room
```

| usable height | mascot | strip | each door |
| --- | --- | --- | --- |
| 740 (no insets) | 96 | 88 | 256 |
| 668 | 72 | 72 | **240** |
| 568 | 72 | 72 | 190 |
| 496 | 72 | 72 | 154 |

So "240 dp doors" is what a door *is* on a real 360×740 phone — and it is
arrived at by flexing, not by hard-coding, so the same screen cannot overflow a
shorter phone. A fixed 240 would need 868 dp and would break 140 dp on a
360×640 handset. The doors are never taller than the space they are given and
never below 132 dp on any phone we support; `home_layout_test.dart` walks
360×740, 360×640, 320×568, 412×915 and a 1.3 text scale and fails on any
overflow or any vertical scroll.

---

## 8. The mascot

One character, no more: a pixel pencil, two poses (`pencil-wave`, `pencil-happy`).

* **32×32 grid, scaled ×8 with nearest-neighbour** → 256×256, `FilterQuality.none`
  in the app. Smooth scaling would turn deliberate squares into mush.
* Drawn by `tool/mascot/make_pencil.py`, so the two poses cannot drift apart and
  changing the smile is a one-line change. There is no illustrator on this
  project and the app does not pretend otherwise.
* Home shows the wave pose at 72–96 dp; the happy pose is shown for 0.8 s after
  a save.
* **Motion:** one `AnimationController`, 2 s loop, ±3.2°, a `Transform` inside a
  `RepaintBoundary` — no layout work, no repaint of the bitmap, no third-party
  animation package.
* **Reduced motion:** with Android's "Remove animations" on
  (`MediaQuery.disableAnimations`), the controller stops and the pencil is still.
  `home_layout_test.dart` asserts both behaviours.

---

## 9. What is deliberately absent

| Absent | Why |
| --- | --- |
| Progress bars, percentages, counters | R6; a child's reward is their own picture |
| Stars, badges, streaks, daily jobs | R6 |
| Locks, padlocks, "finish 3 to open" | R1 — everything is available on first launch |
| Emoji as icons (230 characters in the old app) | one visual language; a gate in `build_gates_test` fails if emoji return to `lib/` |
| Audio, voices, music, a sound switch | removed in P1 (D3b); a switch that controls nothing is a lie |
| Onboarding | R3 — the app opens on Home |
| Tooltips on the two doors | the icon and the one word are the instruction |

---

## 10. How the system is enforced

| Rule | Test |
| --- | --- |
| Home does not scroll or overflow at any supported size | `home_layout_test` |
| Every child target on Home ≥ 72 dp | `home_layout_test` |
| Mascot animates, and stops under reduced motion | `home_layout_test` |
| Every string exists in both languages, and Urdu is really Urdu | `l10n_test` |
| Urdu line box is taller than Latin, doors fit one line | `nastaliq_test` |
| No emoji icons, no `print`, no stale assets, no INTERNET, version lockstep | `build_gates_test` |
| Portrait only — no `landscape` anywhere in `lib/` | `portrait_test` |
