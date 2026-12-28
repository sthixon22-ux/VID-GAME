# Verdant Oath — Original Chamber Score

Ten fully original fantasy-adventure cues replace the old three short, simple
oscillator themes. The new compositions use contrasting meters, melodic
phrases, local harmonic color, chamber-ensemble orchestration and percussion.
Every instrument waveform is synthesized independently, from plucked harp/lute
and rounded woodwind/brass tones through bowed strings, bass, chimes and drums.
No outside recordings, game soundtracks, samples, paid services or licensed
melodies were used. The synthesis/composition source is
`tools/compose_verdant_score.py`; the Ogg assets are all that players need.

| Cue | Title | Place / mood |
|---|---|---|
| title | The Unbroken Promise | Opening, title, character creation |
| town | Honeylight Market | Willowbrook, Reedcross, stable, town services |
| woodland | Leaf-Lit Trails | Forest, meadow and canopy adventure |
| river | Reeds in the Current | Mirefen River |
| sanctuary | Stone Remembers | Ancient sanctuaries and most dungeons |
| desert | The Amber Horizon | Sahir and Cinderfall wilderness |
| highland | Over the Silver Ridge | Ironroot, snowy highlands and windswept ridges |
| shadow | Ashes of Memory | Underdeep and darker later regions |
| battle | Blade and Bough | Standard turn-based battle |
| boss | Weight of the Oath | Guardians and boss battles |

Each is a complete 16- or 24-bar loop, roughly 38–49 seconds. Echoes and note
releases wrap around the loop. Godot's native Ogg playback loops from zero,
without a manual finished-signal restart. A 520 ms equal-power crossfade
reuses two players; the outgoing stream is dropped immediately after the
fade. Mute and volume changes use the player's existing settings, and
existing SFX are unchanged.

Regenerate all music with `python tools/compose_verdant_score.py` (requires
NumPy, SciPy and FFmpeg with libvorbis). For a specific cue use
`python tools/compose_verdant_score.py --only title`. The game does not need
these tools or internet access to play the score.

Regression: `godot --headless --path . res://tests/score.tscn` checks stream
imports, native looping, routing, volume/mute, fast transitions and release of
old resources. The headless playback test explicitly invokes the real music
manager under the dummy audio driver, not a simulated music state. Native
Windows speaker output is outside cloud verification.
