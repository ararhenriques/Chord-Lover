#!/usr/bin/env bash

# Reproducible Codex Cloud bootstrap for Chord Lover.
# Target: Ubuntu/Debian x86_64. This installs only development toolchains and
# generated build artifacts; it does not modify application source files.

set -Eeuo pipefail

readonly GODOT_VERSION="4.7"
readonly GODOT_CHANNEL="stable"
readonly GODOT_LINUX_SHA256="0b1a6c54c2c619c12e169fe9241edda4b81080b519451cec2984bf0d2c6cb73c"
readonly GODOT_TEMPLATES_SHA256="9714459dc071907c0f3d5f17d608faf69e7cda21331fc5d39c4503ffa4e99eec"
readonly GODOT_CPP_COMMIT="60b5a4196de8442b43b32ba68ebe1e79cfcb762f"
readonly OBOE_COMMIT="a81bb9f87d4105b84b682685d3bfbb5beca371d1"
readonly ANDROID_COMMAND_LINE_TOOLS_VERSION="20.0"
readonly ANDROID_COMMAND_LINE_TOOLS_BUILD="14742923"
readonly ANDROID_COMMAND_LINE_TOOLS_SHA1="48833c34b761c10cb20bcd16582129395d121b27"
readonly ANDROID_PLATFORM_TOOLS_VERSION="37.0.0"
readonly ANDROID_PLATFORM_TOOLS_SHA256="198ae156ab285fa555987219af237b31102fefe8b9d2bc274708a8d4f2865a07"
readonly ANDROID_NDK_VERSION="28.1.13356709"
readonly ANDROID_CMAKE_VERSION="3.22.1"
readonly INSTALL_EXPORT_TEMPLATES="${CHORD_LOVER_INSTALL_EXPORT_TEMPLATES:-0}"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# Dispatch before the full installer reads HOME or creates any directories.
if [[ $# -eq 1 && $1 == --audit ]]; then
    exec bash "$SCRIPT_DIR/cloud-audit.sh"
elif (( $# )); then
    echo "Usage: bash scripts/cloud-setup.sh [--audit]" >&2
    exit 2
fi

TOOLS_ROOT="${CHORD_LOVER_TOOLS_ROOT:-${HOME}/.local/share/chord-lover}"
DEPS_ROOT="${TOOLS_ROOT}/sources"
CACHE_ROOT="${XDG_CACHE_HOME:-${HOME}/.cache}/chord-lover"
BIN_ROOT="${HOME}/.local/bin"
ANDROID_HOME="${ANDROID_HOME:-${HOME}/.local/share/android-sdk}"
ANDROID_SDK_ROOT="${ANDROID_HOME}"
ANDROID_NDK_HOME="${ANDROID_HOME}/ndk/${ANDROID_NDK_VERSION}"
GODOT_ROOT="${TOOLS_ROOT}/godot/${GODOT_VERSION}.${GODOT_CHANNEL}"
GODOT_BIN="${GODOT_ROOT}/godot"
GODOT_TEMPLATE_ROOT="${XDG_DATA_HOME:-${HOME}/.local/share}/godot/export_templates/${GODOT_VERSION}.${GODOT_CHANNEL}"
ENV_FILE="${TOOLS_ROOT}/environment.sh"
GODOT_CPP_SOURCE="${DEPS_ROOT}/godot-cpp"
OBOE_SOURCE="${DEPS_ROOT}/oboe"

if [[ "$(uname -s)" != "Linux" ]]; then
    printf 'ERROR: scripts/cloud-setup.sh supports Linux only.\n' >&2
    exit 2
fi

if [[ "$(uname -m)" != "x86_64" ]]; then
    printf 'ERROR: the pinned Godot binary is x86_64; detected %s.\n' "$(uname -m)" >&2
    exit 2
fi

run_as_root() {
    if [[ "$(id -u)" -eq 0 ]]; then
        "$@"
    else
        sudo -n "$@"
    fi
}

install_system_packages() {
    local packages=(
        build-essential
        ca-certificates
        cmake
        curl
        file
        git
        ninja-build
        openjdk-17-jdk-headless
        python3
        unzip
        zip
    )

    if [[ -x /usr/local/bin/cloud-agent-packages ]]; then
        run_as_root /usr/local/bin/cloud-agent-packages update
        run_as_root /usr/local/bin/cloud-agent-packages install "${packages[@]}"
    elif command -v apt-get >/dev/null 2>&1; then
        run_as_root apt-get update
        run_as_root apt-get install -y --no-install-recommends "${packages[@]}"
    else
        printf 'ERROR: a Debian-compatible package installer is required.\n' >&2
        exit 3
    fi
}

download_and_verify_sha256() {
    local url="$1"
    local destination="$2"
    local expected="$3"

    if [[ ! -f "${destination}" ]] || ! printf '%s  %s\n' "${expected}" "${destination}" | sha256sum --check --status; then
        rm -f -- "${destination}"
        curl --fail --location --retry 4 --retry-all-errors --output "${destination}" "${url}"
    fi
    printf '%s  %s\n' "${expected}" "${destination}" | sha256sum --check --status
}

download_and_verify_sha1() {
    local url="$1"
    local destination="$2"
    local expected="$3"

    if [[ ! -f "${destination}" ]] || ! printf '%s  %s\n' "${expected}" "${destination}" | sha1sum --check --status; then
        rm -f -- "${destination}"
        curl --fail --location --retry 4 --retry-all-errors --output "${destination}" "${url}"
    fi
    printf '%s  %s\n' "${expected}" "${destination}" | sha1sum --check --status
}

install_godot() {
    local base_url="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_CHANNEL}"
    local editor_archive="${CACHE_ROOT}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_linux.x86_64.zip"
    local templates_archive="${CACHE_ROOT}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_export_templates.tpz"
    local extracted_editor="${GODOT_ROOT}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_linux.x86_64"

    mkdir -p -- "${GODOT_ROOT}" "${GODOT_TEMPLATE_ROOT}"
    if [[ ! -x "${GODOT_BIN}" ]] || \
       [[ "$("${GODOT_BIN}" --version 2>/dev/null || true)" != 4.7.stable.* ]]; then
        download_and_verify_sha256 \
            "${base_url}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_linux.x86_64.zip" \
            "${editor_archive}" \
            "${GODOT_LINUX_SHA256}"
        unzip -oq "${editor_archive}" -d "${GODOT_ROOT}"
        install -m 0755 "${extracted_editor}" "${GODOT_BIN}"
        rm -f -- "${editor_archive}"
    fi

    if [[ "${INSTALL_EXPORT_TEMPLATES}" == "1" ]] && \
       { [[ ! -f "${GODOT_TEMPLATE_ROOT}/version.txt" ]] || \
         [[ "$(tr -d '\r\n' < "${GODOT_TEMPLATE_ROOT}/version.txt")" != "${GODOT_VERSION}.${GODOT_CHANNEL}" ]]; }; then
        download_and_verify_sha256 \
            "${base_url}/Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}_export_templates.tpz" \
            "${templates_archive}" \
            "${GODOT_TEMPLATES_SHA256}"
        rm -rf -- "${GODOT_TEMPLATE_ROOT}"
        mkdir -p -- "${GODOT_TEMPLATE_ROOT}"
        unzip -qj "${templates_archive}" 'templates/*' -d "${GODOT_TEMPLATE_ROOT}"
        rm -f -- "${templates_archive}"
    fi

    ln -sfn "${GODOT_BIN}" "${BIN_ROOT}/godot"
    ln -sfn "${GODOT_BIN}" "${BIN_ROOT}/godot4"
}

install_android_sdk() {
    local archive="${CACHE_ROOT}/commandlinetools-linux-${ANDROID_COMMAND_LINE_TOOLS_BUILD}_latest.zip"
    local command_line_root="${ANDROID_HOME}/cmdline-tools/${ANDROID_COMMAND_LINE_TOOLS_VERSION}"
    local sdkmanager="${command_line_root}/bin/sdkmanager"
    local extraction_root="${CACHE_ROOT}/android-command-line-tools-${ANDROID_COMMAND_LINE_TOOLS_VERSION}"

    mkdir -p -- "${ANDROID_HOME}/cmdline-tools"
    if [[ ! -x "${sdkmanager}" ]]; then
        download_and_verify_sha1 \
            "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_COMMAND_LINE_TOOLS_BUILD}_latest.zip" \
            "${archive}" \
            "${ANDROID_COMMAND_LINE_TOOLS_SHA1}"
        rm -rf -- "${extraction_root}" "${command_line_root}"
        mkdir -p -- "${extraction_root}"
        unzip -q "${archive}" -d "${extraction_root}"
        mv -- "${extraction_root}/cmdline-tools" "${command_line_root}"
        rm -f -- "${archive}"
    fi
    ln -sfn "${ANDROID_COMMAND_LINE_TOOLS_VERSION}" "${ANDROID_HOME}/cmdline-tools/latest"

    set +o pipefail
    yes | "${sdkmanager}" --sdk_root="${ANDROID_HOME}" --licenses >/dev/null
    local license_status=$?
    set -o pipefail
    if [[ "${license_status}" -ne 0 ]]; then
        printf 'ERROR: Android SDK license acceptance failed.\n' >&2
        exit "${license_status}"
    fi

    local platform_tools_archive="${CACHE_ROOT}/platform-tools_r${ANDROID_PLATFORM_TOOLS_VERSION}-linux.zip"
    if [[ ! -f "${ANDROID_HOME}/platform-tools/source.properties" ]] || \
       ! grep -q "Pkg.Revision=${ANDROID_PLATFORM_TOOLS_VERSION}" "${ANDROID_HOME}/platform-tools/source.properties"; then
        download_and_verify_sha256 \
            "https://dl.google.com/android/repository/platform-tools_r${ANDROID_PLATFORM_TOOLS_VERSION}-linux.zip" \
            "${platform_tools_archive}" \
            "${ANDROID_PLATFORM_TOOLS_SHA256}"
        rm -rf -- "${ANDROID_HOME}/platform-tools"
        unzip -q "${platform_tools_archive}" -d "${ANDROID_HOME}"
        rm -f -- "${platform_tools_archive}"
    fi

    # The non-preview packages mirror the currently verified Windows SDK.
    "${sdkmanager}" --sdk_root="${ANDROID_HOME}" \
        'build-tools;35.0.1' \
        'build-tools;36.0.0' \
        'cmake;3.22.1' \
        'ndk;28.1.13356709' \
        'platforms;android-35' \
        'platforms;android-36'
}

ensure_dependency_checkout() {
    local url="$1"
    local declared_ref="$2"
    local commit="$3"
    local destination="$4"

    local name
    name=$(basename -- "$destination")
    if [[ ! -e "$destination" && ! -L "$destination" ]]; then
        mkdir -- "$destination"
        git -C "$destination" init --quiet
        git -C "$destination" remote add origin "$url"
        git -C "$destination" fetch --depth 1 origin "$commit"
        git -C "$destination" checkout --quiet --detach FETCH_HEAD
    fi
    echo "Verifying $declared_ref at $commit"
    python3 -B "$SCRIPT_DIR/provenance.py" "$name" "$destination" "$commit" >/dev/null
}

prepare_dependency_sources() {
    mkdir -p -- "${DEPS_ROOT}"
    ensure_dependency_checkout \
        'https://github.com/godotengine/godot-cpp.git' \
        'godot-cpp 4.5 branch' \
        "${GODOT_CPP_COMMIT}" \
        "${GODOT_CPP_SOURCE}"
    ensure_dependency_checkout \
        'https://github.com/google/oboe.git' \
        'Oboe 1.10.0 tag' \
        "${OBOE_COMMIT}" \
        "${OBOE_SOURCE}"
}

write_environment_file() {
    local java_home
    java_home="$(dirname -- "$(dirname -- "$(readlink -f "$(command -v javac)")")")"
    JAVA_HOME="${java_home}"

    mkdir -p -- "${TOOLS_ROOT}" "${BIN_ROOT}"
    cat > "${ENV_FILE}" <<EOF
# Generated by Chord Lover scripts/cloud-setup.sh. Contains no credentials.
export ANDROID_HOME='${ANDROID_HOME}'
export ANDROID_SDK_ROOT='${ANDROID_SDK_ROOT}'
export ANDROID_NDK_HOME='${ANDROID_NDK_HOME}'
export JAVA_HOME='${JAVA_HOME}'
export GODOT_BIN='${GODOT_BIN}'
export GODOT_CPP_SOURCE='${GODOT_CPP_SOURCE}'
export OBOE_SOURCE='${OBOE_SOURCE}'
export PATH='${BIN_ROOT}:${ANDROID_HOME}/cmdline-tools/${ANDROID_COMMAND_LINE_TOOLS_VERSION}/bin:${ANDROID_HOME}/platform-tools:${ANDROID_HOME}/cmake/${ANDROID_CMAKE_VERSION}/bin:'"\${PATH}"
EOF

    # Persist for interactive shells without duplicating the block on reruns.
    local begin_marker='# >>> chord-lover cloud environment >>>'
    local end_marker='# <<< chord-lover cloud environment <<<'
    local profile="${HOME}/.profile"
    touch "${profile}"
    python3 - "${profile}" "${ENV_FILE}" "${begin_marker}" "${end_marker}" <<'PY'
from pathlib import Path
import sys

profile = Path(sys.argv[1])
env_file = sys.argv[2]
begin = sys.argv[3]
end = sys.argv[4]
text = profile.read_text(encoding="utf-8")
block = f"{begin}\n[ -f '{env_file}' ] && . '{env_file}'\n{end}"
if begin in text and end in text:
    prefix, remainder = text.split(begin, 1)
    _, suffix = remainder.split(end, 1)
    text = prefix.rstrip() + "\n\n" + block + suffix
else:
    text = text.rstrip() + "\n\n" + block + "\n"
profile.write_text(text, encoding="utf-8")
PY

    # Export into this setup process as well.
    # shellcheck disable=SC1090
    source "${ENV_FILE}"
}

write_godot_editor_settings() {
    local settings_root="${XDG_CONFIG_HOME:-${HOME}/.config}/godot"
    local settings_file="${settings_root}/editor_settings-4.7.tres"
    mkdir -p -- "${settings_root}"
    python3 - "${settings_file}" "${JAVA_HOME}" "${ANDROID_HOME}" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
java_home = sys.argv[2].replace("\\", "/")
android_home = sys.argv[3].replace("\\", "/")
if path.exists():
    lines = path.read_text(encoding="utf-8").splitlines()
else:
    lines = ['[gd_resource type="EditorSettings" format=3]', '', '[resource]']

settings = {
    "export/android/java_sdk_path": java_home,
    "export/android/android_sdk_path": android_home,
}
for key, value in settings.items():
    replacement = f'{key} = "{value}"'
    for index, line in enumerate(lines):
        if line.startswith(f"{key} ="):
            lines[index] = replacement
            break
    else:
        lines.append(replacement)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
}

check_fresh_outputs() {
    local output
    for output in "$REPO_ROOT/build/cloud-linux" "$REPO_ROOT/build/cloud-android-debug" \
                  "$REPO_ROOT/godot/addons/chord_lover/bin" "$REPO_ROOT/godot/.godot"; do
        if [[ -e "$output" || -L "$output" || "$(realpath -m -- "$output")" != "$output" ]]; then
            echo "Existing or linked output, use a fresh disposable checkout: $output" >&2
            exit 4
        fi
    done
}

prepare_builds() {
    check_fresh_outputs
    export PYTHONDONTWRITEBYTECODE=1
    local host_build="${REPO_ROOT}/build/cloud-linux"
    local android_build="${REPO_ROOT}/build/cloud-android-debug"
    local android_cmake="${ANDROID_HOME}/cmake/${ANDROID_CMAKE_VERSION}/bin/cmake"
    local android_ninja="${ANDROID_HOME}/cmake/${ANDROID_CMAKE_VERSION}/bin/ninja"

    cmake -S "${REPO_ROOT}" -B "${host_build}" -G Ninja \
        -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
        -DCMAKE_BUILD_TYPE=Debug \
        -DCHORD_LOVER_BUILD_TESTS=ON \
        -DCHORD_LOVER_BUILD_DEMO=ON \
        -DCHORD_LOVER_BUILD_GODOT_EXTENSION=ON \
        "-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP=${GODOT_CPP_SOURCE}"
    cmake --build "${host_build}" --parallel

    "${android_cmake}" -S "${REPO_ROOT}" -B "${android_build}" -G Ninja \
        "-DCMAKE_MAKE_PROGRAM=${android_ninja}" \
        "-DCMAKE_TOOLCHAIN_FILE=${ANDROID_NDK_HOME}/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI=arm64-v8a \
        -DANDROID_PLATFORM=android-29 \
        -DANDROID_STL=c++_static \
        -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
        -DCMAKE_BUILD_TYPE=Debug \
        "-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP=${GODOT_CPP_SOURCE}" \
        "-DFETCHCONTENT_SOURCE_DIR_OBOE=${OBOE_SOURCE}" \
        -DCHORD_LOVER_BUILD_TESTS=OFF \
        -DCHORD_LOVER_BUILD_DEMO=OFF \
        -DCHORD_LOVER_BUILD_GODOT_EXTENSION=ON
    "${android_cmake}" --build "${android_build}" --target chord_lover_godot --parallel
}

main() {
    check_fresh_outputs
    mkdir -p -- "${CACHE_ROOT}" "${BIN_ROOT}"
    install_system_packages
    prepare_dependency_sources
    write_environment_file
    install_godot
    install_android_sdk
    write_environment_file
    write_godot_editor_settings
    prepare_builds

    printf '\nChord Lover cloud toolchain is prepared.\n'
    printf 'Environment: source %s\n' "${ENV_FILE}"
    printf 'Godot:      %s\n' "$("${GODOT_BIN}" --version)"
    printf 'Host build: %s\n' "${REPO_ROOT}/build/cloud-linux"
    printf 'Android:    %s\n' "${REPO_ROOT}/build/cloud-android-debug"
    printf 'Tests are intentionally not run by setup; use docs/CLOUD_SETUP.md.\n'
}

main "$@"
