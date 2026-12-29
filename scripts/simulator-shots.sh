#!/usr/bin/env bash
# Arranca la app en un iPad simulado y deja en shots/ una captura y el log del menú y de unas
# actividades. Falla si la app no sigue viva al hacer la captura.
set -euo pipefail
cd "$(dirname "$0")/.."

ACTIVITIES="menu memory/Memory.qml sudoku/Sudoku.qml land_safe/LandSafe.qml geography/Geography.qml"
app=build-iphonesimulator/GCompris.app
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
mkdir -p shots

udid=$(xcrun simctl list devices available -j |
  jq -r '[.devices | to_entries[] | select(.key | test("iOS-18")) | .value[] | select(.name | startswith("iPad (A16)"))][0].udid')
xcrun simctl boot "$udid"
xcrun simctl bootstatus "$udid"
xcrun simctl install "$udid" "$app"

failed=0
for activity in $ACTIVITIES; do
  name=${activity%%/*}
  args=()
  [ "$activity" = menu ] || args=(--launch "$activity")
  SIMCTL_CHILD_QT_FORCE_STDERR_LOGGING=1 xcrun simctl launch --terminate-running-process \
    --stdout="$PWD/shots/$name.out" --stderr="$PWD/shots/$name.log" \
    "$udid" "$bundle" ${args[@]+"${args[@]}"} || failed=1
  sleep 10
  xcrun simctl io "$udid" screenshot "shots/$name.png"
  if ! xcrun simctl spawn "$udid" launchctl list | grep -q "$bundle"; then
    echo "La app se ha cerrado: $activity" >&2
    failed=1
  fi
done
cp ~/Library/Logs/DiagnosticReports/gcompris* shots/ 2>/dev/null || true
exit $failed
