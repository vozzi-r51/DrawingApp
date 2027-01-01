# Avatars — Kids Drawing

Approved by owner on 2027-01-01: 3 to 5 cute, adorable, calm avatars in an
original 3D animated-film style (Pixar-inspired look, but **original
characters** — no copied film characters, names or designs). Each avatar has
its own personality, dialogues, skills and a "brain" that talks with the
child during activities, appreciates the child, and guides gently.

App name approved: **Kids Drawing**. One warm female human voice leads the
app; avatar character voices are variations recorded by human artists,
never robotic text-to-speech.

## The five friends (recommendation)

Launch with 3, add the other 2 in the next update so quality stays high.

### 1. Noor — the calm rabbit (main guide, launch)

- Look: soft cream rabbit, long ears with pastel ribbons, tiny paintbrush,
  big gentle eyes, slow blink, calm smile
- Personality: patient, soft-spoken, never hurries the child
- Skill she teaches: colours, calm focus, finishing one thing at a time
- Catchphrase: "Aaram se, rang tumhara dost hai." / "Slowly, colours are your friends."
- Dialogues: "Wah, ye laal rang kitna pyara lag raha hai!" /
  "Wow, this red colour looks so pretty!"
  "Koi baat nahi, ghalti bhi drawing ka hissa hai." /
  "It's okay, mistakes are part of drawing."
- Animations: wave hello, ear wiggle when happy, gentle clap, sleepy yawn
  at break time

### 2. Coco — the talking parrot (language friend, launch)

- Look: round green parrot, rainbow tail feathers, tiny scarf
- Personality: cheerful, repeats words so the child learns them
- Skill: Urdu + English vocabulary — colours, fruits, animals, shapes
- Catchphrase: "Mere saath bolo: Laal — Red!" / "Say it with me: Red — Laal!"
- Dialogues: "Ye seb hai. Apple! Seb ko laal rang dein?" /
  "This is an apple. Seb! Shall we colour it red?"
  "Shabash! Tum ne bilkul sahi rang chuna!" /
  "Well done! You chose exactly the right colour!"
- Animations: head bob while talking, feather flutter, happy spin

### 3. Bholu — the kind bear (shapes and numbers, launch)

- Look: chubby honey-brown bear cub, blue overalls, round belly
- Personality: slow, kind, counts on his fingers, celebrates small steps
- Skill: shapes, numbers 1–10, size (big/small), patience
- Catchphrase: "Ek, do, teen… hum saath gin-te hain." / "One, two, three… let's count together."
- Dialogues: "Ye gol hai, circle! Suraj jaisa gol." /
  "This is round, a circle! Round like the sun."
  "Tum ne teen sitare banaye, shabash!" / "You made three stars, well done!"
- Animations: counting fingers, belly laugh, thumbs up, sitting down calmly

### 4. Luna — the creative cat (imagination, update 1)

- Look: lavender-grey kitten, star hairclip, paint spots on paws
- Personality: dreamy, imaginative, loves stamps and stickers
- Skill: creativity, patterns, mixing colours, storytelling about the drawing
- Catchphrase: "Socho, is drawing mein aur kya ho sakta hai?" /
  "Imagine, what else could be in this drawing?"
- Dialogues: "Neela aur peela mila to hara ban gaya, jadoo!" /
  "Blue and yellow made green, magic!"
  "Tumhari drawing mujhe ek kahani suna rahi hai." /
  "Your drawing is telling me a story."
- Animations: paw painting, tail swish, star sparkle, curious head tilt

### 5. Hathi — the wise elephant (letters and memory, update 1)

- Look: baby elephant, soft grey-blue, tiny round glasses, book under trunk
- Personality: wise, encouraging, remembers what the child practised
- Skill: English letters, Urdu haroof, tracing, memory games
- Catchphrase: "Har harf ek chhota sa dost hai." / "Every letter is a little friend."
- Dialogues: "Ye Alif hai, seedha aur mazboot, tumhari tarah." /
  "This is Alif, straight and strong, just like you."
  "Kal tum ne 'B' seekha tha, aaj phir kar ke dikhao?" /
  "Yesterday you learned 'B', can you show me again today?"
- Animations: trunk wave, ear flap, glasses push-up, proud nod

## Each avatar's "brain" — how they talk during activities

The brain is a **scripted dialogue engine**, not open-ended AI chat.
That is deliberate for ages 3–7: every word an avatar says is written,
recorded by a human, and approved before it reaches a child.

How it works:

1. **Triggers** — the app knows what is happening: app opened, activity
   chosen, colour tapped, first stroke drawn, shape filled, tracing
   finished, undo pressed, drawing saved, child idle for ~20 seconds,
   break time after long play.
2. **Context** — the dialogue uses real details: which colour, which
   picture, how many stars, which letter. Praise is specific, never empty:
   "Tum ne seb ko laal rang diya, shabash!" not just "Good."
3. **Personality filter** — the same moment sounds different per avatar:
   Noor soothes, Coco teaches the word, Bholu counts, Luna imagines,
   Hathi connects to yesterday's learning.
4. **No repetition** — each trigger has several lines per avatar per
   language; the brain rotates them and avoids repeating the last line.
5. **Language** — Urdu, English or Both mode applies to avatars too.
   In Both mode Coco naturally teaches pairs: "Laal — Red!"
6. **Gentle pacing** — avatars do not talk constantly. One short line per
   meaningful moment, calm volume, parent can set avatar talk to
   normal / less / off in the parent area.
7. **Memory (local only)** — the brain remembers on the device: favourite
   colour, last letter practised, drawings saved. No account, no cloud,
   no child data leaves the phone.
8. **Difficulty sense** — if tracing is too hard, Hathi suggests an easier
   letter; if colouring is finished quickly, Luna offers a small challenge.

### Safety rules for avatar dialogue (non-negotiable)

- Never ask the child's name, photo, school, location or any personal thing
- Never say "don't tell your parents", never keep secrets with a child
- Never guilt or sadness to keep the child playing ("I'll miss you" is banned)
- Encourage showing artwork to parents and taking eye breaks
- No scary faces, loud sounds, or sudden movements; calm always
- No open microphone chat with avatars in version 1; if voice input is ever
  added, it needs a separate safety and privacy review first

## Production plan

1. Concept art for all 5 (original designs, 3D animated-film look)
2. Owner approves the 3 launch avatars' looks
3. 3D models, rigging, and a small animation set per avatar:
   idle, wave, talk, clap/celebrate, think, sleepy
4. Render as lightweight transparent animations for Flutter
   (pre-rendered sequences or Rive-style rigs) so phones stay smooth
   and the app size stays small; no heavy real-time 3D engine needed
5. Dialogue writing: trigger × avatar × language line bank
6. Human voice recording: warm female lead voice, gentle character
   variations per avatar, consistent volume, written artist consent
7. Test with real children: do they understand, smile, and stay calm?

## Decisions for owner

1. Avatar roster: Noor, Coco, Bholu at launch + Luna, Hathi later — approved?
2. Animals only (recommended for all cultures), or one human child avatar too?
3. Avatar voices: one female artist doing gentle variations (recommended),
   or a different artist per avatar?
