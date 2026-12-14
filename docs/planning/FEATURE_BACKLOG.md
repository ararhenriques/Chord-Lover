# Feature backlog

Owner-requested ideas awaiting scope and implementation approval. This is not an amendment to the approved V2 specification. Milestone and priority suggestions are provisional.

## FB-001 — Programmable motion gestures

- Captured: 2026-12-13
- Status: Proposed; owner requested feature, implementation scope not approved.
- Candidate placement: WS08 / M5 creative expansion, P4 (provisional).

### Owner request

Programmable device tilt gestures. Example: tilt right transposes the key up a perfect fifth (+7 semitones); tilt left transposes the key down a perfect fourth (-5 semitones). Both reach the same pitch class; register behavior and whether opposite circle-of-fifths directions are intended remain open. Preserve the owner's example rather than silently changing it.

### Candidate supporting functionality (not approved requirements)

- Configurable gesture-to-action mappings using device motion sensors; discrete threshold actions with neutral rearming, and optional continuous parameter modulation.
- Candidate actions: key/scale, chord color, inversion, octave, voicing bank, play type, arpeggiator direction, preset, effect toggle, macro/filter modulation, recording and future looping controls.
- Calibration, sensitivity, dead zones, hysteresis, smoothing, accidental activation prevention, orientation/handedness handling, enable/disable and profiles.
- Immediate or beat-quantized triggering; recording and replay of accepted musical changes.
- Consider a shared action-dispatch/modulation interface for touch, motion, MIDI and future controllers; no architectural mandate yet.

### Dependencies and open questions

Input routing, musical timing, parameter control, recording contracts, Android sensor availability and future iOS portability. Determine gesture axes, transposition/register semantics, held-note behavior, sensor loss/lifecycle handling, latency and battery cost through design and device evidence. Owner selects mappings and scope before implementation.

No change to Phase 6 approval, existing release gates or current Phase 7 assignment. Revisit during input architecture work and M5 scope selection.
