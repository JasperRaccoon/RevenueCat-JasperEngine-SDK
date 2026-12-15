#!/usr/bin/env bash
# Requires the JasperEngine bridge and a dedicated, already booted AVD.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
: "${ANDROID_SERIAL:?set ANDROID_SERIAL to emulator-PORT}"
if [[ ! "$ANDROID_SERIAL" =~ ^emulator-[0-9]+$ ]]; then
    echo "Only a dedicated Android emulator is supported" >&2
    exit 2
fi
if [[ -n "${JASPER_ENGINE:-}" ]]; then
    export JASPER_ANDROID_BRIDGE="${JASPER_ANDROID_BRIDGE:-$JASPER_ENGINE/platform/android/java-bridge}"
    GRADLEW="${GRADLEW:-$JASPER_ENGINE/workspaces/androidstudio/gradlew}"
fi
: "${JASPER_ANDROID_BRIDGE:?set JASPER_ENGINE or JASPER_ANDROID_BRIDGE}"
: "${GRADLEW:?set GRADLEW to the JasperEngine Gradle wrapper}"
if [[ ! -f "$GRADLEW" || ! -d "$JASPER_ANDROID_BRIDGE/java" ]]; then
    echo "Check GRADLEW and JASPER_ANDROID_BRIDGE" >&2
    exit 2
fi
goal=assembleDebug
if [[ "${1:-}" == "--release" ]]; then goal=assembleRelease; fi
python3 "$here/../game/remote_config.py" "$here/build/offline/remote-config.txt"
bash "$GRADLEW" -p "$here" --max-workers="${JOBS:-4}" --console=plain "$goal"
python3 "$here/run.py" "$@"
