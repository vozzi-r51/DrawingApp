<!-- PRE-v2 DRAFT. The product was replaced in P1 (docs/audit-v2.md): the
     listing below still describes skills, games, stories, avatars, voices and
     landscape. Do not paste it into Play Console. It is re-cut in P5, together
     with the screenshots, which must now be PORTRAIT. -->

# Play Store listing — text and assets

Copy-paste material for the Play Console. Everything here is true of the
current build; the character counts are checked by
`test/store_assets_test.dart` against Play's limits.

Assets in this folder:

| File | Use | Play limit |
| --- | --- | --- |
| `play-icon-512.png` | App icon (512×512, 32-bit PNG) | 1 MB |
| `feature-graphic-1024x500.png` | Feature graphic | 15 MB |

Regenerate them with `python3 tool/store/make_store_images.py`. They are drawn
from the launcher art and the bundled fonts, so the icon in the store and the
icon on the home screen cannot drift apart.

## Store record

| | |
| --- | --- |
| Package | `com.vozzi.kidsdrawing` |
| This release | `1.5.0+28` (from `pubspec.yaml`) |
| Category | Educational |
| Orientation | **Landscape** — the app is held sideways; screenshots must match |
| Platforms | Android (this release); iOS later |
| Price | Free, no ads, no in-app purchases |

## Title (max 30)

Kids Drawing: Colour & Learn

## Short description (max 80)

Draw, colour and learn in English and Urdu. Ages 3–7. Offline, no ads.

## Full description (max 4000)

A calm, offline drawing app for children aged 3 to 7 — in English and in Urdu.

DRAW
A big, soft canvas with 12 colours, four brush sizes, stamps and an eraser. A
tap leaves a dot, a drag leaves a line, and a bucket fills a shape with colour.
Undo works on everything, including fills.

COLOUR
32 hand-drawn colouring pages and a growing Art Library of vector animals that
a child can fill region by region.

LEARN
Letters and numbers to trace, 50 Art Lab skills, and colouring stories
narrated page by page by five friends: Noor the rabbit, Coco the parrot, Bobo
the bear, Zimal and Haroon.

URDU AND ENGLISH
Switch language any time: the whole app, every label, and right-to-left
layout. Urdu is set in proper Nastaliq, not a borrowed system font.

MADE FOR SMALL HANDS
· No ads, no in-app purchases, no accounts, no chat, no links out.
· No internet needed at all — drawing, saving and stories work in airplane
  mode.
· Nothing is collected and nothing leaves the phone.
· Preferred sizes and big touch targets for ages 3–7.
· A parent area (behind a grown-up question) with progress, volume and
  language.
· Urdu has no voice recordings yet, so in Urdu the friends show their line
  silently rather than speaking English over Urdu words.

Kids Drawing keeps a child's drawings in the app's own folder on the device.
Saving a picture never uploads anything.

## Full description — اردو (max 4000)

۳ سے ۷ سال کے بچوں کے لیے ایک پُرسکون، آف لائن ڈرائنگ ایپ — اردو اور انگریزی میں۔

ڈرائنگ
نرم اور بڑا کینوس، ۱۲ رنگ، چار برش، مہریں اور مٹانے والا۔ ایک ٹیپ سے بندیا بنتی ہے،
اُنگلی کھینچنے سے لکیر، اور بالٹی سے شکل میں رنگ بھر جاتا ہے۔ ہر قدم واپس بھی ہو سکتا ہے۔

رنگ بھرنا
۳۲ ہاتھ سے بنائی گئی رنگ بھرنے کی تصویریں، اور جانوروں کی آرٹ لائبریری جسے بچہ حصہ
حصہ رنگ سکتا ہے۔

سیکھنا
حروف اور گنتی لکھنے کی مشق، آرٹ لیب کی ۵۰ مہارتیں، اور کہانیاں جو پانچ دوست صفحہ صفحہ
سُنانے ہیں: نور، کوکو، بوبو، زِمَل اور ہارون۔

اردو اور انگریزی
زبان کسی بھی وقت بدلی جا سکتی ہے: پورا ایپ، ہر لفظ، اور دائیں سے بائیں ترتیب۔ اردو
نسخ نہیں بلکہ اصل نستعلیق میں لکھی جاتی ہے۔

چھوٹے ہاتھوں کے لیے
· کوئی اشتہار نہیں، کوئی خریداری نہیں، کوئی اکاؤنٹ نہیں، کوئی چیٹ نہیں، باہر کوئی لنک
  نہیں۔
· انٹرنیٹ کی ضرورت نہیں — ڈرائنگ، محفوظ کرنا اور کہانیاں ہوائی جہاز کے موڈ میں بھی
  چلتی ہیں۔
· کچھ بھی جمع نہیں ہوتا اور کچھ بھی فون سے باہر نہیں جاتا۔
· والدین کے لیے الگ حصہ (بڑے کے سوال کے پیچھے): پیش رفت، آواز اور زبان۔
· اردو میں ابھی آواز ریکارڈ نہیں ہوئی، اِس لیے اردو میں دوست خاموشی سے اپنی بات
  دکھاتے ہیں۔

## Category and tags

- Category: **Educational** (also fits Art & Design; Educational matches the
  age band and the Designed for Families programme).
- Tags: drawing, colouring, urdu, kids, offline.
- Contact email: a real address is required — add the one you monitor.
- Privacy policy URL: host `docs/privacy-policy.md` and paste the link.

## Content rating questionnaire

Answer these as written, not as optimistically:

| Question | Answer |
| --- | --- |
| Violence, blood, scary content | No |
| Sexuality or nudity | No |
| Profanity or crude humour | No |
| Alcohol, tobacco, drugs, gambling | No |
| Simulated gambling, real-money purchases | No |
| User-generated content shared with others | No — drawings stay on the device |
| Users can interact or share location | No |
| Personally identifiable information collected | No |
| Ads | No |
| Digital purchases | No |
| Target age group | 5 and under, and 6–8 |

Expected outcome: **Everyone / Everyone 10 and under**, no interactive elements.

## Data safety

- Data collected: **none**.
- Data shared: **none**.
- Data processed ephemerally: **none** (the app never talks to a server).
- Security practices: nothing to declare because nothing is transmitted;
  tick "no data collected" and stop.
- Deletion request URL: not required when no data is collected, but the
  privacy policy explains how a parent deletes everything (uninstall, or
  clear app storage).

## Screenshots still to take

Play needs at least two phone screenshots and, for the tablet listing, 7" and
10". **They must be landscape (16:9)**: the app is locked to landscape, so a
portrait screenshot would misrepresent it. Take them on the device pass — the checklist in
`docs/device-checklist.md` produces exactly the states worth showing:
Home in English, a colouring page in Urdu, a finished drawing in the Gallery,
and the parent report.
