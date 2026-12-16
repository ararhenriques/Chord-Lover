# Chord Lover development checks

- Any change to `version/name` or `version/code` in
  `godot/export_presets.cfg` must update `CHANGELOG.md` in the same change.
  Move completed entries out of **Unreleased** into a dated version section
  and leave a fresh **Unreleased** section at the top.
- Any change that touches recording, recording metadata, export, audio lifecycle, or player-piano behavior must run the recording playback regression test before handoff:
  `.\.tools\godot-4.7\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/recordings_test.gd`
- Recording verification must cover actual playback progress, not only creation of a playback state. Keep coverage for saved-WAV playback, synchronized player-piano events, event-only fallback, and legacy audio-only takes.
- When an Android device is connected, recording changes also require an on-device playback check after installing the updated APK.

## V2 planning

Before V2 work, apply the [owner decisions](docs/planning/PRODUCT_DECISIONS.md) and [product specification](docs/planning/V2_PRODUCT_SPECIFICATION.md). Follow the [strategy](docs/planning/DEVELOPMENT_STRATEGY.md) and [roadmap](docs/planning/DEVELOPMENT_ROADMAP.md). Check [pending evidence](docs/planning/OPEN_DECISIONS.md) and [traceability](docs/planning/REQUIREMENTS_TRACEABILITY.md) before treating an audit recommendation as scope. Cite requirement IDs and record tests, limitations and lessons for independent review. Historical test obligations above remain in effect.

Use the [project knowledge index](docs/infrastructure/KNOWLEDGE_INDEX.md) to find subsystem references, evidence and the proposed Phase 7.6 contribution process.
