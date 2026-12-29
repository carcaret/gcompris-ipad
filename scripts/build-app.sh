#!/usr/bin/env bash
# Compila la app sin firmar: build-app.sh iphoneos|iphonesimulator. Deja el .app en
# build-<sdk>/GCompris.app. Necesita Qt para iOS en QT_ROOT_DIR, y upstream/ y data/ ya preparados.
set -euo pipefail
cd "$(dirname "$0")/.."

sdk=$1
case $sdk in
  iphoneos) arch=arm64 ;;
  iphonesimulator) arch=x86_64 ;;   # Qt no trae simulador para arm64: va con Rosetta
  *) echo "SDK desconocido: $sdk" >&2; exit 1 ;;
esac
build=build-$sdk

"$QT_ROOT_DIR/bin/qt-cmake" -S ios -B "$build" -G Xcode \
  -DCMAKE_OSX_SYSROOT="$sdk" -DCMAKE_OSX_ARCHITECTURES="$arch" \
  -DBUILD_NUMBER="${BUILD_NUMBER:-1}"
xcodebuild -project "$build/gcompris-ipad.xcodeproj" -target gcompris -configuration Release \
  -sdk "$sdk" -arch "$arch" -parallelizeTargets \
  CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO build > "$build/xcodebuild.log" 2>&1 || {
    grep -E 'error:|Undefined symbols|ld: |BUILD FAILED' -A6 "$build/xcodebuild.log" | head -150
    exit 1
  }

app=$(find "$build" -maxdepth 3 -name '*.app' -type d | head -1)
rm -rf "$build/GCompris.app"
cp -R "$app" "$build/GCompris.app"
cp -R data/rcc data/translations "$build/GCompris.app/"
du -sh "$build/GCompris.app"
