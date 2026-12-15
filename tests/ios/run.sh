#!/usr/bin/env bash
# Requires xcodeproj and a dedicated, already booted simulator.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
: "${SIMULATOR_ID:?set SIMULATOR_ID to the UDID of the dedicated iOS simulator}"
if [[ -n "${JASPER_ENGINE:-}" ]]; then
    export JASPER_APPLE_BRIDGE="${JASPER_APPLE_BRIDGE:-$JASPER_ENGINE/platform/apple}"
fi
: "${JASPER_APPLE_BRIDGE:?set JASPER_ENGINE or JASPER_APPLE_BRIDGE}"
if [[ ! -f "$JASPER_APPLE_BRIDGE/JasperNative.m" || ! -f "$JASPER_APPLE_BRIDGE/JasperNative.h" ]]; then
    echo "Check JASPER_APPLE_BRIDGE" >&2
    exit 2
fi
if ! [[ "$SIMULATOR_ID" =~ ^[0-9a-fA-F-]{36}$ ]] ||
   ! xcrun simctl list devices booted | grep -F "($SIMULATOR_ID) (Booted)" >/dev/null; then
    echo "Only a booted iOS simulator is supported" >&2
    exit 2
fi
python3 "$here/../game/remote_config.py" "$here/build/offline/remote-config.txt"
export JASPER_RC_STOREKIT=0
if [[ "${1:-}" == "--storekit" ]]; then export JASPER_RC_STOREKIT=1; fi
ruby "$here/project.rb"
xcrun simctl uninstall "$SIMULATOR_ID" dev.jasper.rcsmoke 2>/dev/null || true
derived=${DERIVED_DATA:-$here/build/DerivedData}
options=(-project "$here/Smoke.xcodeproj" -scheme Smoke
         -destination "platform=iOS Simulator,id=$SIMULATOR_ID" -derivedDataPath "$derived"
         -clonedSourcePackagesDirPath "${PACKAGE_CACHE:-$here/build/Packages}" -jobs "${JOBS:-4}")
if [[ "$JASPER_RC_STOREKIT" == 1 ]]; then
    xcodebuild "${options[@]}" -configuration Debug -parallel-testing-enabled NO \
        -only-testing:StoreKitTests/StoreKitTests/testLocalPurchases test
    exit 0
fi
if [[ "${1:-}" == "--release" ]]; then
    xcodebuild "${options[@]}" -configuration Release build
    xcrun simctl install "$SIMULATOR_ID" "$derived/Build/Products/Release-iphonesimulator/Smoke.app"
    xcrun simctl launch "$SIMULATOR_ID" dev.jasper.rcsmoke
    data=$(xcrun simctl get_app_container "$SIMULATOR_ID" dev.jasper.rcsmoke data)
    for i in {1..30}; do
        if [[ -f "$data/tmp/status.txt" ]] && grep -Fxq 'PASS release' "$data/tmp/status.txt"; then
            echo 'PASS release guard'
            exit 0
        fi
        sleep 1
    done
    echo "Release guard did not pass" >&2
    exit 1
fi
method=testNativeBridge
if [[ "${1:-}" == "--game" ]]; then
    : "${JASPER_GAME_APP:?set JASPER_GAME_APP to the simulator Debug game built from tests/game/create.py}"
    if [[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$JASPER_GAME_APP/Info.plist")" != dev.jasper.rcgame ]] ||
        ! grep -aFq 'JasperRCFixture' "$JASPER_GAME_APP/JasperEngine"; then
        echo "Expected the isolated JasperEngine game with RevenueCatFixtures" >&2
        exit 2
    fi
    xcrun simctl install "$SIMULATOR_ID" "$JASPER_GAME_APP"
    method=testExportedGame
fi
xcodebuild "${options[@]}" -configuration Debug -parallel-testing-enabled NO \
    "-only-testing:OfflineUITests/OfflineUITests/$method" test
