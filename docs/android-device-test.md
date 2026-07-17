# Android device test

This test records the Godot mixer baseline and verifies the replacement Oboe/AAudio path on the same device.

## Build assumptions

- Godot 4.7 stable
- Android ARM64
- Android SDK Platform 35 and Build Tools 35.0.1
- NDK r28b (`28.1.13356709`)
- JDK 17
- Built-in speaker or wired output; Bluetooth is excluded from latency evaluation

Build the native library with:

```powershell
.\scripts\build-android.ps1 -Configuration Debug
```

The resulting library is placed at:

```text
godot/addons/chord_lover/bin/android/Debug/arm64-v8a/libchord_lover_godot.so
```

## Functional pass

- App opens and remains locked to landscape.
- All seven pads begin sound on touch-down and release independently.
- Holding two pads and releasing one does not silence notes still owned by the other.
- A held finger can glide across pads without a silent gap or stuck chord.
- A second finger can steer around the color wheel while a chord remains held.
- Changing color retunes held pads immediately.
- Key and major/minor changes update all seven names and pitches.
- Every chord color produces the expected name and pitch set.
- Record captures the native synth output, Stop finalizes a RIFF/WAVE file, and Android's Save As flow opens.
- Backgrounding and returning produces neither a crash nor a burst of stale audio.
- Audio focus behaves sensibly when another app, call, or notification interrupts.

## Latency measurement

Use a short-attack saw patch at moderate volume. Record the finger, screen, and phone speaker together using a 240 fps camera. For ten isolated taps:

1. Identify the first frame where the fingertip visibly compresses the pad.
2. Identify sound onset in the recording's audio waveform.
3. Convert the offset to milliseconds and record all ten samples.
4. Report median, worst case, and spread.

Targets:

- Median touch-to-sound: under 30 ms
- Preferred result: under 20 ms
- Tap-to-tap spread: under 5 ms
- No clicks, dropouts, or stuck notes during a 60-second playing session

The acoustic method includes touch processing, application scheduling, audio buffering, DAC, and speaker delay. That is intentional: it measures what the player feels.

## Samsung SM-N975U result

- The Godot/OpenSL baseline used a 44.1 kHz, 1,764-frame track; Android reported roughly 106 ms of output latency.
- The Oboe build was granted an exclusive AAudio stream at 48 kHz.
- The hardware burst is 48 frames; the app uses a 192-frame double buffer, or 4 ms at 48 kHz.
- The recorder produced a finalized 1.53 MB RIFF/WAVE file with no audio-thread file I/O.
- A physical touch-to-speaker camera measurement remains the final end-to-end metric; buffer size alone excludes touch, DAC, and speaker delay.

Do not add effects or additional play modes until this tactile build passes a sustained manual playing session.
