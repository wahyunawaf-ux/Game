# V51 Audio Report

## Buses (created in code, no editor layout needed)
`Master` (default) ← `Music`, `SFX`. Music players are assigned to the
Music bus, the SFX tone player to SFX. Volumes are adjustable in
Settings (Music/SFX cycles of 0/−6/−12 dB, persisted).

## Music system (all original, generated at runtime — no audio files)
- **Exploration/menu/shelter:** looping generative pad (Am–F–C–G, sine
  partials, slow swells) starts at game start and underlies the menu.
- **Danger:** a second generative arpeggio layer whose volume/pitch rise
  with nearest-enemy proximity threat (0→1), replacing the earlier
  proximity pulse tones (which still exist as the heartbeat cue).
- **Storm theme:** pad gains +2 dB and the whole mix follows the weather.
- **Night theme:** pad pitch drops to 0.97 at night (warmer/darker).
- **Shelter warmth:** near a heat source with no threat, pad swells +1.5 dB.
- **Dynamic Music toggle** (Settings→Audio) disables threat layering.
Transitions are gain/pitch ramps over ~0.4 s (threat smoothing), so themes
crossfade rather than switch abruptly. Loop points are sample-exact
(loop_end = frame count), avoiding clicks.

## SFX / ambience
Footstep tones vary by surface zone (snow/cave stone/ice), cave tones get
baked echo taps, meteor tones get a metallic partial, storm lightning and
UI clicks use the tone synth. No external audio files are used anywhere.

## Licensing
All music/SFX are synthesized by project code at runtime — original work,
no third-party tracks, no license conflicts. Nothing to attribute.
