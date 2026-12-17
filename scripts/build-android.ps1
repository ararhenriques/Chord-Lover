param(
    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Debug',

    [ValidateSet('arm64-v8a')]
    [string]$Abi = 'arm64-v8a'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$sdkRoot = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$ndkRoot = Join-Path $sdkRoot 'ndk\28.1.13356709'
$toolchain = Join-Path $ndkRoot 'build\cmake\android.toolchain.cmake'
$buildDirectory = Join-Path $projectRoot ("build-android-" + $Configuration.ToLowerInvariant())
$godotCppSource = Join-Path $projectRoot 'build\_deps\godot_cpp-src'

$sdkCmake = Join-Path $sdkRoot 'cmake\3.22.1\bin\cmake.exe'
$cmake = if (Test-Path -LiteralPath $sdkCmake) { Get-Item -LiteralPath $sdkCmake } else { Get-Command cmake -ErrorAction SilentlyContinue }
if (-not $cmake) {
    $bundledCmake = 'C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
    if (Test-Path -LiteralPath $bundledCmake) {
        $cmake = Get-Item -LiteralPath $bundledCmake
    }
}

$sdkNinja = Join-Path $sdkRoot 'cmake\3.22.1\bin\ninja.exe'
$ninja = if (Test-Path -LiteralPath $sdkNinja) { Get-Item -LiteralPath $sdkNinja } else { Get-Command ninja -ErrorAction SilentlyContinue }
if (-not $ninja) {
    $bundledNinja = 'C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe'
    if (Test-Path -LiteralPath $bundledNinja) {
        $ninja = Get-Item -LiteralPath $bundledNinja
    }
}

if (-not $cmake) { throw 'CMake was not found.' }
if (-not $ninja) { throw 'Ninja was not found.' }
if (-not (Test-Path -LiteralPath $toolchain)) { throw "Android NDK r28b was not found at $ndkRoot" }
if (-not (Test-Path -LiteralPath $godotCppSource)) { throw 'Configure the desktop build once so the pinned godot-cpp source is available.' }

$extensionDirectory = Join-Path $projectRoot "godot\addons\chord_lover\bin\android\$Configuration\$Abi"
foreach ($output in @($buildDirectory, $extensionDirectory)) {
    if (Test-Path -LiteralPath $output) { throw "Existing output at $output. Use a fresh disposable project." }
}

& $cmake.FullName `
    -S $projectRoot `
    -B $buildDirectory `
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON `
    -G Ninja `
    "-DCMAKE_MAKE_PROGRAM=$($ninja.FullName)" `
    "-DCMAKE_TOOLCHAIN_FILE=$toolchain" `
    "-DANDROID_ABI=$Abi" `
    -DANDROID_PLATFORM=android-29 `
    -DANDROID_STL=c++_static `
    "-DCMAKE_BUILD_TYPE=$Configuration" `
    "-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP=$godotCppSource" `
    -DCHORD_LOVER_BUILD_TESTS=OFF `
    -DCHORD_LOVER_BUILD_DEMO=OFF

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $cmake.FullName --build $buildDirectory --target chord_lover_godot --parallel 8
exit $LASTEXITCODE
