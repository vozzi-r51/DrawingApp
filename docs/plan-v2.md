# Kids Drawing — Plan v2 (from zero)

**How to use this file:** copy it, change anything you want (especially every
line marked ✏️), and send it back. Nothing in the app will be deleted until you
return the edited plan. This document is the whole plan; there is no other spec.

---

## 0. Aap ki baatein, requirements ki shakal mein

Aap ne jo kaha, wohi app ka spec hai:

| Aap ne kaha | Plan mein yeh ban gaya |
| --- | --- |
| "Har cheez lock hai" | **Koi lock nahi.** Ek bhi cheez locked nahi hogi — na page, na tool, na section. Pehle din hi sab kuch khula. |
| "Onboarding garbage hai" | **Onboarding khatam.** App seedha khulta hai. Language aur naam optional, parent area ke andar. |
| "Landscape totally khatam karo, portrait hi sahi tha" | **Sirf portrait.** Manifest aur `main()` dono se landscape nikal do. Har screen portrait ke liye. |
| "UI pr kaam nahi hua, kids friendly nahi" | **3 screens, 2 taps.** Home par sirf 3 bade buttons. Bache ko padhna na pade — sirf tasveerein. |
| "Sab avatars delete, sirf aik pixel-style cartoon avatar" | **Aik mascot.** Pixel art, 2 poses. Baqi 5 characters, animations, voices — delete. |
| "50 skill wala bhinkhtama karo" | **Skills system delete.** Na skills, na stars, na XP, na badges, na daily jobs. |

---

## 1. App aik line mein

> Aik drawing aur colouring app bachon (3–7 saal) ke liye: kholo, kuch banao
> ya rango, aur apni tasveer gallery mein dekho — bas.

Sirf 3 kaam: **Draw · Colour · My Pictures.** Iske ilawa kuch nahi.

---

## 2. Rules (yeh 10 nahi todenge)

1. **Koi lock nahi.** Har page, har brush, har colour — shuru se khula.
2. **Sirf portrait.** Landscape ka code hi na rahe.
3. **2 taps rule.** Koi bhi activity kholne ke liye 2 tap se zyada nahi.
4. **Bachon ko padhna na pade.** Har button par bada icon + chhoti Urdu/English line.
5. **Chhote haath ke liye:** har button ≥ 72 dp, ek screen par 3 se zyada cheezein nahi.
6. **Koi score nahi.** Na stars, na marks, na "you lost". Sirf tasveer.
7. **Exit confirmation.** Bacha ghalti se bahar na jaye (parent gate).
8. **Offline, no ads, no internet permission.** Jaisa ab hai — waisa hi rahega.
9. **Urdu first-class.** Nastaliq font, RTL layout, har screen par.
10. **Aik mascot.** Sirf aik pixel-style cartoon, do poses.

---

## 3. Screens (total: 3 + 1 parent sheet)

### 3.1 Home
```
┌──────────────────────────────┐
│      [ mascot, waving ]      │   ← ek mascot, chhota, upar
│                              │
│  ┌────────────────────────┐  │
│  │      ✏️  DRAW          │  │   ← 45% screen height
│  └────────────────────────┘  │
│  ┌────────────────────────┐  │
│  │      🎨  COLOUR        │  │   ← 45%
│  └────────────────────────┘  │
│                              │
│   🖼️  My Pictures       ( )  │   ← chhoti strip, neeche
│                        ⚙️     │   ← parent gate, kona
└──────────────────────────────┘
```
- Do bade cards: **Draw**, **Colour**. Text ki jagah icon + 1 lafz.
- Neeche patli strip: **My Pictures** (aakhri 5 tasveerein thumbnails, tap = gallery).
- Kona: chhota ⚙️ → parent gate (maths sawal) → parent sheet.
- Koi progress bar, koi count, koi "today's adventure" — kuch nahi.

### 3.2 Draw
```
┌──────────────────────────────┐
│ ←        [ canvas ]       ✓  │   ← ✓ = save (bada, hara)
│                              │
│   ⬤ 12 colours (2 rows)      │
│   [brush] [eraser] [bucket]  │
│   [undo]                     │
└──────────────────────────────┘
```
- Safed canvas, poora bacha hua area.
- 12 colours, bade gol buttons (≥ 56 dp), selected par safed ring.
- 3 tools: brush, eraser, bucket (fill). Brush size: 1 slider ya 3 sizes (✏️).
- Undo (aik button, 20 steps).
- Save: tasveer gallery mein + folder mein PNG.
- Koi brush pack, koi textures, koi layers, koi stamps? ✏️ (neeche sawal)

### 3.3 Colour
```
┌──────────────────────────────┐
│ ←      [ 6 bade category     │
│          cards, icons only ] │   ← 2 columns × 3 rows
└──────────────────────────────┘
        ↓ tap
┌──────────────────────────────┐
│ ←    [ pages grid, 2 cols ]  │
└──────────────────────────────┘
        ↓ tap
┌──────────────────────────────┐
│ ←      [ page to colour ] ✓  │
│   ⬤ colours (same 12)        │
│   [bucket] [brush] [eraser]  │
└──────────────────────────────┘
```
- Category cards par sirf icon + 1 lafz (یا بالکل بغیر لفظ — ✏️).
- Page open = 2 taps (Colour → category → page). ✅ rule ke andar.
- Colouring: bucket fill primary (bacha tap kare, rang bhar jaye), brush optional.
- Har page khula — koi page locked nahi, koi "pehle 3 karo" nahi.

### 3.4 Parent sheet (⚙️ ke peeche)
Sirf 5 cheezein:
- Language: English / اردو
- Sound: on / off
- **Delete all pictures** (confirm ke saath)
- Privacy policy
- App version

Koi report, koi stats, koi stars summary — nahi.

---

## 4. Onboarding: khatam

- Pehli baar app khulti hai → **seedha Home**.
- Language default: device language (Urdu device = Urdu), warna English. Parent sheet se badal sakte hain.
- Koi naam poochne ki zaroorat nahi. Mascot ka greeting naam ke baghair: "Hi!" / "ہیلو!"

✏️ **Sawal 1:** Naam poochna hai ya nahi? (mera mashwara: nahi)

---

## 5. Mascot: aik pixel-style cartoon

- **1 mascot, 2 poses** (idle/wave, happy). Koi aur character nahi.
- Style: pixel art, 32×32 grid, ×8 nearest-neighbour scale — crisp, retro, unique.
- Kahaan dikhega: sirf Home ke upar (wave), aur save hone par chhota "happy" (optional).
- Banega: script se (reproducible), PNG + WebP, 120×120 aur 240×240.
- Koi awaaz nahi (agar aap chahein to baad mein — audio aap ne defer kiya hua hai).

✏️ **Sawal 2:** Mascot kya ho? (a) bacha, (b) billi, (c) robot, (d) pencil character, (e) aap batayein: ______
✏️ **Sawal 3:** Pixel style kitna? (a) 32×32 blocky retro, (b) 16×16 bohat blocky

---

## 6. Content (Colour section)

Abhi **40 colouring pages** maujood hain (Pattern aur Space wale bhi). Plan:
- 6 categories, sirf icons: Animals 🦁 · Birds 🐦 · Sea 🐠 · Machines 🚜 ·
  Space 🚀 · Patterns 🧩 (+ Food/Scenery/Fairies/Superheroes ✏️).
- Pages ka art waisa hi rahega (1024×1024 line art) — woh theek hai, sirf
  navigation badal raha hai.
- Shape aur Space walay 8 generated pages rahenge.

✏️ **Sawal 4:** Categories kitni? (a) 6, (b) 10 (jo abhi hain), (c) sirf 4 sab se aasan

---

## 7. Jo delete hoga (aap ki ijazat ke baad)

| Cheez | Files | Kyun |
| --- | --- | --- |
| 50 skills | `lib/skills_data.dart`, `lib/skills_screen.dart` (~2k lines) | "bhinkhtama karo" |
| 5 characters + animations | `lib/characters.dart`, `lib/avatar_animation.dart`, `assets/avatars/*`, `mod lib/dialogues.dart` | sirf 1 mascot |
| Voices/audio | `assets/audio/voices/*`, `lib/audio_service.dart` (hissa) | koi awaaz nahi |
| Adventure path + locks | `lib/profile.dart` ka `kAdventure`, `unlockedSections`, home card | koi lock nahi |
| Stars / badges / daily | `lib/badges.dart`, `lib/badges_screen.dart`, `lib/daily.dart`, `ProgressStore` ka stars hissa | koi score nahi |
| World map + islands | `lib/islands.dart`, `lib/world_map_screen.dart`, `lib/island_screen.dart`, `lib/island_art.dart` | 3-screen app |
| Stories | `lib/stories_data.dart`, `lib/stories_screen.dart`, `assets/art/stories/*` | drawing/colouring app |
| Games (10) | `lib/games.dart` | drawing/colouring app |
| Letters/numbers tracing | `lib/learning.dart` | drawing/colouring app |
| Landscape | manifest ka `sensorLandscape`, `main()` ka `SystemChrome` | portrait only |
| Parent report | `lib/parent_report.dart` | koi stats nahi |

**Honest note:** yeh ~10–14k lines aur 40+ tests delete karega. Jo delete hota
hai woh git history mein rehta hai, wapas laana mumkin hai — lekin test suite
chhota ho jayega aur woh tests jo delete hui cheezon ko test karte hain, unhe
bhi hatana padega. Isi liye aap ka "haan" zaroori hai.

✏️ **Sawal 5:** Games rakhne hain? (a) sab delete, (b) 3 sab se aasan rakho (Bubble Pop, Colour by Number, Memory Match), (c) sab rakho
✏️ **Sawal 6:** Stories rakhni hain? (a) delete, (b) rakho

---

## 8. Jo bachega

- Drawing canvas engine (brush, undo, save) — theek kaam karta hai.
- Bucket fill engine (flood fill, background isolate) — **yeh app ki jaan hai**.
- 40 colouring pages ka art.
- Urdu/English system + Nastaliq font.
- Store material (icon, feature graphic, listing, privacy policy).
- CI (analyze + tests + signed build + "no internet permission" gate).

---

## 9. Build order (har phase ship hone layak)

| Phase | Kaam | Khatam hone ki nishani |
| --- | --- | --- |
| **P1 — Portrait + cleaning** | Landscape nikalo, portrait lock; skills/games/stories/map/locks/avatars delete; ek mascot banao | App khulti hai, 3 screens, kuch lock nahi, tests green |
| **P2 — Home** | 3-button home (Draw, Colour, My Pictures), parent ⚙️ | Bacha 2 tap mein canvas tak |
| **P3 — Draw** | Canvas polish: 12 colours, brush/eraser/bucket, undo, save | 1 tasveer banao → gallery mein aaye |
| **P4 — Colour** | Category icons + page grid + fill-first colouring | 1 page rang bharo → save |
| **P5 — My Pictures + parent** | Gallery (bade thumbnails), delete, language, sound | Sab kaam karta hai, device test |

Har phase ke baad: CI green + aap ko report + aap ka "next".

---

## 10. Main kya kar sakta hoon / nahi

**Kar sakta hoon:** saara code, portrait layout, pixel mascot (script se), 40
pages ka re-organization, tests, CI.

**Nahi kar sakta:** asli phone par test (aap ke paas hai), awaaz/voice (aap ne
defer kiya), hand-drawn art (main procedural/pixel bana sakta hoon, painter
nahi hoon).

---

## 11. "Kids friendly" ko kaise naapenge

Release se pehle 3 sawal, agar kisi ka jawab "nahi" ho to ship nahi:
1. Kya 4 saal ka bacha bina padhe Draw tak pahunch sakta hai? (2 tap)
2. Kya kisi screen par 3 se zyada bade buttons hain? (nahi hona chahiye)
3. Kya koi cheez locked hai? (nahi)

---

## 12. Aap ke faisle (✏️ — yeh bhar ke wapas bhejein)

1. ✏️ Naam poochna hai? **nahi** / haan
2. ✏️ Mascot: bacha / billi / robot / pencil / ______
3. ✏️ Pixel style: 32×32 / 16×16
4. ✏️ Categories: 6 / 10 / 4
5. ✏️ Games: delete / 3 rakho / sab rakho → **mera mashwara: delete**
6. ✏️ Stories: delete / rakho → **mera mashwara: delete**
7. ✏️ Brush size: 3 fixed / slider
8. ✏️ Colours: 12 / 16
9. ✏️ Urdu pehle ya English pehle (default language)?
10. ✏️ App ka naam badalna hai? Abhi: **Kids Drawing** → ______

---

*Yeh plan v2 hai. Purana sab (islands, skills, stories, games, locks, avatars,
landscape) is plan ke saath khatam ho jata hai — jab aap kahein.*
