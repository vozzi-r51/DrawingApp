# Avatar animation

Owner asked 2027-01-01 for full avatar animation and non-stop work
without approval at every step.

## Animation set per avatar

1. Idle — gentle bobbing, blinking, breathing scale
2. Wave — greeting wave with head tilt
3. Talk — mouth movement + soft pulse while the human voice line plays
4. Celebrate — happy jump and clap on praise
5. Think — head tilt, slower motion (for tracing help)
6. Sleepy — slow blink for break time

## What exists now

- Full 3D character animation clips DONE for all five final designs
  (Noor, Coco, Bobo, Zimal, Haroon): wave, bounce, clap, talk, blink.
  Silent loop-friendly MP4s in assets/avatars/animations/.
- In-app motion: `lib/avatar_animation.dart` (`AnimatedAvatar`) —
  idle bob, wave tilt, talk pulse, celebrate jump.
- Browser demo: animated avatar header + all 5 friends selectable,
  each with idle animation, celebrate jump on praise, talk pulse.

## Rules

- Calm and loving only: no scary faces, loud sounds or sudden moves.
- Avatars never talk constantly; parent can set talk normal/less/off.
- Scripted lines only, human-recorded voices, no open AI chat.
