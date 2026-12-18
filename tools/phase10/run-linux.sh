#!/usr/bin/env bash
# Supervised, disposable checkout only. Caller supplies independent pins.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
lane=${1:?expected Audit, Debug, Release, ASan or TSan}
case "$lane" in Audit|Debug|Release|ASan|TSan) ;; *) exit 2 ;; esac
: "${CHORD_BASE:?}" "${CHORD_TARGET:?}" "${CHORD_CANDIDATE:?}" "${EXPECTED_TREE:?}"
export CHORD_BASE CHORD_TARGET CHORD_CANDIDATE PYTHONDONTWRITEBYTECODE=1
out=$(mktemp -d "/tmp/chord-$lane.XXXXXXXX")
echo "Private evidence $out"
stage=preflight
finish() {
    code=$?
    printf '%s %s exit=%s\n' "$lane" "$stage" "$code" > "$out/status"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
test "$(id -u)" != 0
test "$(uname -sm)" = 'Linux x86_64'
test "$(git rev-parse HEAD^{tree})" = "$EXPECTED_TREE"
[[ "$CHORD_BASE" =~ ^[0-9a-f]{40}$ && "$CHORD_CANDIDATE" =~ ^[0-9a-f]{40}$ ]]
pin() {
    printf '%s  %s\n' "$2" "$(command -v "$1")" | sha256sum -c - >> "$out/tools.log"
}
pin g++ 6b3696e4dcb85e1c949c732a02befa50e3983ecf94ce7e8e58d9d503b954b79d
pin godot 8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e
if [[ "$lane" != Audit ]]; then
    pin cmake 57452fa01ed0f69552c06d3e25edd0d9375347b982dfb709393526cb45396d6b
    pin ctest 4757644d13a4460c2d46f591ff0693d7c66e73f01b92519850ef4b00cd21554e
    pin ninja 696f9628a79d9ce50314cf9556d7cd1a1d1ec52b8fd52828f6f9db1719565b67
fi
python3 -B scripts/provenance.py > "$out/source.json" 2>"$out/source.err"
if [[ $lane == Audit ]]; then
    stage=audit
    bash scripts/cloud-setup.sh --audit > "$out/audit.log" 2>&1
    record=$(head -n 1 "$out/audit.log")
    [[ "$record" =~ ^/tmp/chord-audit\.[a-zA-Z0-9_-]+/run\.json$ ]]
    stage=readback
    python3 -B scripts/audit_checks.py "$record" > "$out/readback.log" 2>&1
    sha256sum "$record" > "$out/run-digest"
    cat "$out/readback.log"
    echo 'SKIPPED smoke and recordings (no Linux mapping)'
else
    stage=configure
    export TMPDIR="$out/tmp" HOME="$out/home"
    mkdir "$TMPDIR" "$HOME"
    unset CXXFLAGS CPPFLAGS LDFLAGS CPATH CPLUS_INCLUDE_PATH LIBRARY_PATH GCC_EXEC_PREFIX COMPILER_PATH
    config=$lane
    flags=""
    case "$lane" in
        ASan) config=Debug; flags="-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer" ;;
        TSan) config=Debug; flags="-fsanitize=thread -fno-omit-frame-pointer" ;;
    esac
    build="$out/build"
    cmake -S . -B "$build" -G Ninja "-DCMAKE_BUILD_TYPE=$config" \
        "-DCMAKE_CXX_COMPILER=$(command -v g++)" "-DCMAKE_CXX_FLAGS=$flags" \
        -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -DCHORD_LOVER_BUILD_GODOT_EXTENSION=OFF \
        -DCHORD_LOVER_BUILD_TESTS=ON > "$out/configure.log" 2>&1
    stage=build
    cmake --build "$build" --verbose --parallel 2 > "$out/build.log" 2>&1
    ninja -C "$build" -t deps > "$out/headers.log"
    binary="$build/native/chord_lover_core_tests"
    sha256sum "$binary" > "$out/binary.sha256"
    stage=ctest
    ctest --test-dir "$build" --no-tests=error --timeout 120 -V > "$out/tests.log" 2>&1
    grep -Fxq '100% tests passed, 0 tests failed out of 1' "$out/tests.log"
    grep -Fxq '1: All chord_lover core tests passed.' "$out/tests.log"
    sha256sum -c "$out/binary.sha256"
    if grep -Ei 'sanitizer|runtime error:|segmentation fault|aborted|skipped' "$out/tests.log"; then exit 1; fi
    sha256sum "$out/"*.log "$build/compile_commands.json" "$build/CMakeCache.txt" > "$out/inputs.sha256"
fi
stage=completed
echo "$lane completed. Inspect diagnostics, original logs and remaining gates."
