/// When a recorded clip may play.
///
/// Every clip in `assets/audio` is an English recording: the same handful of
/// warm lines (greeting, praise, encouragement…) reused across the 50 scripted
/// lines of each friend. Showing an Urdu bubble over an English voice is a
/// small lie to a child who cannot read yet — the voice is the part they
/// understand, and it says something the text does not.
///
/// So until Urdu recordings exist, Urdu mode is silent: the friend still
/// appears, still shows the Urdu line, and the music and sound effects carry
/// on. This is the one place that decides it, so the day Urdu clips arrive the
/// rule changes in a single function.
bool voiceClipAllowed({required bool isUrdu, required bool voiceOn}) {
  if (!voiceOn) return false;
  // No Urdu recordings yet. Keep the friend silent rather than wrong.
  if (isUrdu) return false;
  return true;
}
