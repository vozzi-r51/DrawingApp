# Release 1.3.0 — what changed

**2027-01-01**

## Avatars
All five friends are new close-up, friendly 3D portraits (soft "Pixar-like"
render, warm cream background, face filling the frame), so Zimal and Haroon
no longer look small or distant:

| Friend | Look |
| --- | --- |
| Noor | cream rabbit, pink ear bow, paintbrush behind the ear |
| Coco | green parrot, red scarf, rainbow tail feathers |
| Bobo | honey-brown bear cub, blue denim overalls |
| Zimal | girl, brown wavy hair, pink polka-dot bow, pink hoodie |
| Haroon | boy, curly hair, blue "H" varsity jacket |

Delivered through the usual `ci-assets/**.b64` pipeline; the CI decodes them
into `assets/avatars/individual/` before building.

## Languages
`lib/l10n.dart` holds every translated string (English / اردو) and the app
flips to right-to-left for Urdu. Language is chosen in onboarding and can be
changed later in the parent area.

## Dialogues
`lib/dialogues.dart` contains **50 different lines per friend** (250 total),
grouped by feature, each written in Urdu and English. The six core keys the
rest of the app uses (`greeting`, `praise1-3`, `encourage`, `goodbye`) are
derived from that bank, so the two can never disagree. Urdu speech bubbles
show Urdu text; the recorded English clip still plays underneath.

## Profile and progression
`lib/profile.dart` stores the child's name, age and best friend on the device
and runs an eight-step adventure path. Finishing a step unlocks the next
section; locked tiles show a padlock and a friendly hint.

## Bucket fill
The canvas gained a bucket tool: rasterise the page, flood-fill the tapped
region, keep it as a base layer. It works on free drawing, designs, stories
and colouring pages.

## Renames
"50 Skills" is now **Art Lab** (آرٹ لیب) — same 50 skills, friendlier name.
