#!/usr/bin/env bash
# Offline after fetching #35. No patch is applied to a checkout.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
pin=8d821bb0b98a687b0857b1e9ee28b07940a14b5b
export GIT_NO_REPLACE_OBJECTS=1
test "$(git rev-parse "$pin^{tree}")" = d07d2c1fcb699da7aa5c95e40d3a4d97a1115fec
if [[ $# != 0 && $# != 2 ]]; then exit 2; fi
if [[ $# == 2 ]]; then
    [[ "$1" = /*/run.json && "$2" =~ ^[a-f0-9]{64}$ ]]
    printf '%s  %s\n' "$2" "$1" | sha256sum -c -
fi
out=$(mktemp -d /tmp/chord-proposals.XXXXXXXX)
echo "Retaining disposable copies in $out"
for variant in schema original a32 combined; do
    copy="$out/$variant"
    mkdir "$copy"
    git archive "$pin" | tar -x -C "$copy"
    for patch in schema a32; do
        if [[ $variant == "$patch" || $variant == combined ]]; then
            git -C "$copy" apply --whitespace=error "$PWD/tools/phase10/proposals/$patch.patch"
        fi
    done
    (
        cd "$copy"
        echo "Testing $variant"
        python3 -B scripts/test_evidence_bundle.py
        python3 -B scripts/test_infrastructure_contracts.py
        if [[ -f scripts/test_scheduled_phases.py ]]; then
            python3 -B scripts/test_scheduled_phases.py
        else
            # Run the identical probes using the legacy archive's own reader and data.
            (cd scripts && python3 -B - --legacy < "$out/schema/scripts/test_scheduled_phases.py")
        fi
        if [[ $# == 2 && ( $variant == a32 || $variant == combined ) ]]; then
            python3 -B scripts/test_infrastructure_contracts.py "$1" "$2"
        fi
    )
done
python3 -B tools/phase10/compare_transfer.py "$out" "$@"
