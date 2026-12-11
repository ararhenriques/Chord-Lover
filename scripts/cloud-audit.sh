#!/usr/bin/env bash
# Exercise only the committed sources with the tools already on PATH.
set -Eeuo pipefail
cd "$(dirname -- "$0")/.."
for tool in git g++ ar python3 godot timeout tar; do
    command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
    "$tool" --version | sed -n '1p'
done

revision=$(git rev-parse HEAD)
work=$(mktemp -d /tmp/chord-audit.XXXXXXXX)
echo "Auditing $revision in $work"
git archive "$revision" native godot | tar -x -C "$work"
cd "$work"
export HOME="$work" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache" XDG_DATA_HOME="$work/data"
mkdir build
cd build
flags=(-std=c++17 -g -fPIC -I../native/include)
g++ "${flags[@]}" -c ../native/src/{harmony,sample_data,synth_engine,wav_recorder}.cpp
ar rcs core.a ./*.o
g++ "${flags[@]}" ../native/tests/core_tests.cpp core.a -o core_tests
timeout 120 ./core_tests
g++ "${flags[@]}" ../native/tools/render_demo.cpp core.a -o render_demo
timeout 60 ./render_demo demo.wav
python3 - <<'PY'
import wave
with wave.open("demo.wav", "rb") as wav:
    frames = wav.getnframes()
    if (wav.getnchannels(), wav.getsampwidth(), wav.getframerate()) != (2, 2, 48000):
        raise SystemExit("Unexpected WAV format")
    data = wav.readframes(frames)
    if len(data) != frames * 4 or not any(data):
        raise SystemExit("Truncated or silent WAV")
    print(f"PASS WAV ({frames} frames)")
PY

echo "SKIP smoke and recordings (no Linux GDExtension mapping)"
run_godot() {
    local log="$1.log"
    shift
    timeout 90 godot --headless --path "$work/godot" "$@" >"$log" 2>&1 ||
        { cat "$log" >&2; return 1; }
}
run_godot import --editor --import
for suite in gesture icon sound_designer; do
    run_godot "$suite" --script "res://tests/${suite}_test.gd"
    grep -E '^Chord Lover .* tests? passed\.$' "$suite.log" ||
        { cat "$suite.log" >&2; exit 1; }
done
echo "PASS audit. WAV and logs in $work/build"
