# Chord Lover

Chord Lover is a landscape mobile instrument for discovering chord progressions by touch. Seven large pads expose the diatonic chords in the selected key; a compact color selector changes chord character without turning the instrument into a settings screen.

The product uses Godot for interaction and presentation and a portable, real-time-safe C++ core for harmony and synthesis.

## Download

[Download Chord Lover v0.44.1 for Android](https://github.com/ararhenriques/Chord-Lover/releases/download/v0.44.1/chord-lover-v0.44.1.apk)

Android may ask you to allow installation from your browser or file manager. The current APK targets 64-bit Android devices.

See [CHANGELOG.md](CHANGELOG.md) for version-by-version development notes.

## Current milestone — 0.44.1

- Major and natural-minor keys in all 12 tonics
- Seven diatonic chord pads
- Base, major/minor, dominant 7th, major/minor 7th, 9th, sus4, 6th/sus2, diminished, and augmented colors
- Inversion-ready chord generation
- Inversion editing keeps the degree keyboard playable while safely blocking unrelated controls
- Player-piano recording view animates the original chord, strum, and release keystrokes on the active layout
- Player-piano playback preserves absolute inversions, animates color-wheel movement, and migrates older event and WAV takes
- Low Brass Quartet and High Brass Quartet factory presets with distinct ensemble voicing, articulation, and room character
- Optional sample-accurate Chord Offset humanization with a persistent 0–50 ms timing window
- Lover keyboard enlarged ten percent around its off-screen playing-corner pivot
- Polyphonic oscillator voices with ADSR envelopes
- A fixed-capacity control queue between UI and audio processing
- Continuous chord-pad glides and a joystick-style chord-color selector
- Horizontal-swipe gain control from -48 dB to +6 dB, with a true 0 dB noon position and double-tap reset
- A minimal settings screen with persistent deterministic voice leading, Single Chord priority, and octave controls
- Real-time-safe C++ WAV recording with an explicit Yes/No export prompt and Android's native Save As flow
- Android low-latency output through Oboe/AAudio
- A dedicated Audio settings page with persistent Low Latency, Balanced, Stable, and Safest buffer choices plus an estimated-latency readout
- Smooth soft-knee output protection, bounded effect feedback, and underrun-resistant Android buffering
- De-zippered voice normalization and click-free rapid releases during chord, color, and strum transitions
- Standard, Radial, Lover, and compact Halo keyboard layouts with persistent left/right-handed workspace mirroring
- Two native one-shot sample layers with internal WAV storage, waveform trimming, root detection, tuning, reverse, forward/ping-pong looping, velocity response, and independent ADSR envelopes
- A searchable sample library with Favorites and per-sample inclusion in the Craft pool
- A compact Character/Motion/Master effects rack with drive, compression, three-band EQ, bit reduction, phaser, flanger, tape movement, and stereo width
- Craft and Chaos preset variation with section locks and 32-step undo/redo history
- Tone, Movement, and Space performance macros
- Classic and Waterfall arpeggiator styles; Waterfall overlaps notes into a sustained cascade
- Four-bar Pattern action mode with factory and saved patterns, a touch-draw step editor, and optional two-row 1/32 sequencing
- Deletion for user-saved patterns with protected factory patterns and two-tap confirmation
- A unified Factory/User pattern-library dropdown with rename support for user-created patterns
- Filter moved into FX with low-pass, high-pass, and band-pass modes plus a touch-responsive frequency-response graph synchronized with cutoff and resonance sliders
- Dedicated three-band FX EQ with draggable Low/Mid/High graph points, synchronized ±12 dB sliders, a combined response curve, and Reset EQ
- Fully two-dimensional parametric EQ points with movable low-shelf, mid-bell, and high-shelf frequencies persisted in presets
- Sensor-aware landscape orientation that rotates between both landscape directions
- Key-button horizontal root-note swiping plus a dismissible Key side sheet with X, outside-tap dismissal, and Clear Inversions
- Inversion-edit protection that absorbs outside taps without closing the Key panel or playing underlying chords
- Live FX auditioning that fades non-Filter/EQ controls over the performance surface while a slider is held, allowing simultaneous keyboard playing
- Musical-division displays for every tempo-synced timing control, plus BPM-synced Phaser, Flanger, and Compressor Release controls in the FX Rack
- Dedicated Compressor, Phaser, and Flanger pages with a soft-knee dynamics engine, parallel compression, six-stage phasing, and feedback-capable flanging
- Original-size FX navigation targets in a touch-scrollable rail, with the compact FX Rack presented as Character
- Pattern Test playback with a moving tick highlight and gap-free nearest-step touch selection
- Native tests and an offline `1-5-6-4` audio renderer

See [docs/product-foundation.md](docs/product-foundation.md) for the interaction model and scope.

## Build the native core on Windows

From a Visual Studio developer shell:

```powershell
cmake -S . -B build
cmake --build build --config Debug
ctest --test-dir build -C Debug --output-on-failure
```

Render a short reference progression:

```powershell
.\build\native\Debug\chord_lover_render_demo.exe .\build\chord-lover-demo.wav
```

The native core deliberately has no dependency on Godot, Android, or iOS. Platform adapters will wrap this same library.

## Android build

The Oboe-enabled ARM64 build is produced with:

```powershell
.\scripts\build-android.ps1 -Configuration Debug
```

The installed device build reports its granted native sample rate and buffer size in the information panel. Follow [docs/android-device-test.md](docs/android-device-test.md) for physical verification.
