# Chord Lover Changelog

All notable user-facing changes to Chord Lover are recorded here.

## Versioning rule

Every change to the Android `version/name` or `version/code` in
`godot/export_presets.cfg` must update this file in the same change. Move the
completed items from **Unreleased** into a new version section, include the
release date, and leave a fresh **Unreleased** section at the top.

## Unreleased

### Added

- Project changelog and a permanent changelog check for future version bumps.
- Band-limited physical-model excitation for smoother breath, pick, reed, and
  mallet noise without random crackling.
- Short continuity tails when an audible voice is retriggered, preventing its
  waveform and filter state from snapping to zero before the new attack.

### Changed

- Retuned Acoustic Guitar (Picked), Flute, Warm Pad, Vibraphone, Trumpet, Low
  Brass Quartet, High Brass Quartet, and Bassoon factory sounds.
- Brass now uses a denser lip-reed harmonic model with mouthpiece and bell
  formants; flute carries sustained breath; bassoon emphasizes clean double-reed,
  wooden-bore, and nasal resonances; vibraphone has a clearer, warmer mallet hit.

## 0.44.1 - 2026-12-11

### Added

- Player-piano viewing for saved performances, including synchronized key,
  inversion, and color-wheel animation.
- Per-recording playback, WAV/MIDI export, rename, and confirmed deletion.
- Low Brass Quartet and High Brass Quartet factory presets.
- Optional sample-accurate chord-attack offset with a 0–50 ms range.
- Expanded reverb controls for decay, pre-delay, low cut, high cut, tone,
  output gain, and early/late response.

### Changed

- The Lover keyboard layout is ten percent larger while preserving its
  proportions and off-screen pivot.
- The top Record button becomes Stop while player-piano viewing is active.
- The recordings library uses normal vertical touch scrolling, including
  drags that begin on a recording row or action button.

### Fixed

- Older WAV-only and event-only recordings remain playable after metadata
  migrations.
- Player-piano playback no longer compounds saved inversions and now tracks
  recorded color changes.
- Inversion editing remains interactive while outside touches are safely
  blocked from dismissing the editor or triggering underlying chords.

## 0.42.1 - 2026-07-17

### Added

- Initial documented Android release baseline with the seven-degree chord
  keyboard, chord colors, inversions, Standard/Radial/Lover/Halo layouts,
  low-latency native audio, sound design, effects, recording, patterns,
  arpeggiation, strumming, and one-shot sample layers.

## Earlier development builds

Local Android artifacts exist for versions 0.28.0 through 0.42.0. Detailed
notes were not recorded at the time, so this changelog does not invent
retroactive release details for them.
