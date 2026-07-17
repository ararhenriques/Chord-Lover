# Product foundation

## Product promise

Chord Lover should help somebody move from silence to a chord progression in seconds. It should feel like playing an instrument, not configuring music software.

The first interaction loop is:

1. Pick a key and major or minor family.
2. Play any of seven diatonic chord pads.
3. Select a chord color when a different mood is wanted.
4. Keep playing; visual information explains what happened without interrupting touch.

This takes inspiration from the immediacy of dedicated chord instruments while using an original visual language and interaction design.

## Landscape layout

The supplied sketch establishes three clear regions:

- **Information panel, upper left:** current chord name is primary; scale degree, notes, inversion, and optional functional role are secondary.
- **Chord color selector, lower left:** `Base` sits at the center of eight musically named colors: major/minor, dominant 7th, major/minor 7th, 9th, sus4, 6th/sus2, diminished, and augmented.
- **Performance surface, right:** four large lower pads for degrees 1, 3, 5, and 7, with three raised pads for degrees 2, 4, and 6. Key, Record, Sound, swipe gain, and Settings are quiet top-level controls above the pads.

The asymmetric `2 4 6 / 1 3 5 7` layout is retained because it is recognizable by position and easier to play without reading seven labels in a row.

## Minimalism rules

- The chord pads occupy most of the screen and remain playable whenever a lightweight overlay is open.
- Labels describe musical results, not implementation parameters.
- The current chord name is the only large text.
- Advanced parameters appear through progressive disclosure; the performance view never becomes a conventional synth panel.
- Animation communicates touch, sustain, and movement. It does not decorate idle controls.
- Every essential action works with one touch; menus are reserved for selection, not performance.

## Tactile behavior

- Sound begins on touch-down, not touch release.
- Each pad visibly compresses immediately, before waiting for audio feedback.
- Multiple pads can be held at once using independent touch IDs.
- Sliding through the visual gaps sustains the current chord until the finger reaches another pad; the destination is acquired before the previous chord is released.
- The color selector behaves like a joystick: its center selects Base and dragging radially selects the nearest color without lifting.
- Changing color immediately retunes every held pad, so one finger can play while another steers harmony.
- The gain knob responds to horizontal swipes: left attenuates, right boosts, its indicator points straight up at exactly 0 dB, and a double tap resets it to 0 dB.
- Single Chord mode uses last-touched priority. A new chord takes over immediately; releasing it resumes the most recently played chord that is still physically held.
- Touch targets must remain generous on small phones and clear notches, rounded corners, and gesture areas.

## Musical model

For a major scale, the seven base triads are:

`I major · ii minor · iii minor · IV major · V major · vi minor · vii° diminished`

For a natural-minor scale, they are:

`i minor · ii° diminished · III major · iv minor · v minor · VI major · VII major`

Chord colors operate from the chord root:

| Color | Major-family result | Minor/diminished-family result |
| --- | --- | --- |
| Base | Diatonic triad | Diatonic triad |
| Major / Minor | Minor triad | Major triad |
| Dominant 7th | 1–3–5–b7 | 1–3–5–b7, with a major 3rd |
| Major / Minor 7th | Major 7th | Minor 7th |
| 9th | Major add9 | Minor add9 |
| Sus4 | Sus4 | Sus4 |
| 6th / Sus2 | Major 6th | Sus2 |
| Diminished | Diminished | Diminished |
| Augmented | Augmented | Augmented |

The implementation stores intervals rather than note-name spellings. Display spelling will be a separate policy so a key can later prefer flats or sharps without changing MIDI pitches.

When Voice Leading is enabled, the portable harmony engine assigns every degree and chord color a deterministic voicing referenced to the tonic root position. The same pad therefore produces the same MIDI notes regardless of the previously played chord, while the complete chord set remains tightly grouped around the selected octave. Degree 1 is deliberately anchored to root position so tonic resolutions remain stable.

## Milestone boundaries

### Milestone 1 — playable foundation

- Portable C++ harmony engine and synth
- Sine/saw oscillator options, ADSR, and gain
- Seven-pad polyphony
- Major and natural-minor families
- The nine chord-color states
- Minimal Godot landscape performance surface
- Real-time-safe WAV capture and native Save As export
- Explicit post-recording Yes/No export decision

### Milestone 2 — mobile feel

- Physical Android latency testing
- Native Android output through Oboe/AAudio
- Continuous chord and color gestures
- Horizontal-swipe master gain and persistent audio settings
- Automatic smooth voice leading
- Optional Single Chord performance mode
- Persistent octave stepper for choosing the chord register
- App suspend/resume and audio-focus handling
- iOS adapter validation using Core Audio

### Milestone 3 — musical depth

- Manual inversion controls
- Strum and arpeggio modes
- Tempo and metronome
- A small, curated sound set and reverb/delay
- Progression capture before a full audio looper

### Later candidates

- Multitrack looper, drums, sequencer, sampling, MIDI, scale families, slash chords, presets, and teaching modes

These remain candidates until the core chord-playing loop feels excellent on physical phones.
