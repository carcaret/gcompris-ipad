#!/usr/bin/env bash
# Arranca la app en un iPad simulado y deja en shots/ una captura y el log del menú y de unas
# actividades. Falla si alguna no llega a abrirse o si la app se cierra.
set -euo pipefail
cd "$(dirname "$0")/.."

# Cada una prueba algo distinto: land_safe, Box2D; geography, imágenes grandes; click_on_letter, voces;
# sketch, dibujo; piano_composition, el sintetizador.
ACTIVITIES="menu memory sudoku land_safe geography click_on_letter sketch piano_composition"
app=build-iphonesimulator/GCompris.app
bundle=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Info.plist")
mkdir -p shots

udid=$(xcrun simctl list devices available -j |
  jq -r '[.devices | to_entries[] | select(.key | test("iOS-18")) | .value[] | select(.name | startswith("iPad (A16)"))][0].udid')
# simctl con tope: a veces se queda colgado y se llevaba por delante el trabajo entero.
simctl() {
  local seconds=$1
  shift
  perl -e 'alarm shift; exec @ARGV' "$seconds" xcrun simctl "$@"
}

# Espera (como mucho 60 s) a que salga un texto en el log de la app.
wait_for() {
  for _ in $(seq 60); do
    grep -q "$1" "$2" 2>/dev/null && return
    sleep 1
  done
  echo "No ha salido «$1» en $2" >&2
  return 1
}

simctl 60 boot "$udid"
simctl 300 bootstatus "$udid"
simctl 120 install "$udid" "$app"

failed=0
for name in $ACTIVITIES; do
  args=(--locale es_ES)
  ready="Get voices"
  if [ "$name" != menu ]; then
    args+=(--launch "$name")
    ready="Start activity"
  fi
  echo "== $name"
  SIMCTL_CHILD_QT_FORCE_STDERR_LOGGING=1 simctl 60 launch --terminate-running-process \
    --stdout="$PWD/shots/$name.out" --stderr="$PWD/shots/$name.log" \
    "$udid" "$bundle" "${args[@]}" || failed=1
  wait_for "$ready" "shots/$name.log" || failed=1
  sleep 5   # lo que tarda en dibujarse
  simctl 30 io "$udid" screenshot "shots/$name.png" || failed=1
  if ! pgrep -f 'GCompris.app/gcompris' > /dev/null; then   # es un proceso más del Mac
    echo "La app se ha cerrado: $name" >&2
    failed=1
  fi
done
cp ~/Library/Logs/DiagnosticReports/gcompris* shots/ 2>/dev/null || true
exit $failed
