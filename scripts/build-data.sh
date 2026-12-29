#!/usr/bin/env bash
# Prepara en data/ lo que va dentro de la app y no depende de iOS: actividades y núcleo (rcc),
# traducciones, voces e icono. Corre en Linux con Qt de escritorio en el PATH o en CMAKE_PREFIX_PATH.
set -euo pipefail
cd "$(dirname "$0")/.."

ASSETS="words,es,en,music"   # lo que la app lleva ya descargado; el resto lo baja ella
JOBS=$(nproc)

# iOS no trae descodificador de ogg: aac, como en la versión de macOS. Los ogg se borran porque, si
# los ve, el CMake original intenta convertirlos él con avconv, que ya no existe.
find upstream/src -name '*.ogg' -print0 |
  xargs -0 -P "$JOBS" -I{} sh -c 'ffmpeg -nostdin -v error -y -i "$1" -c:a aac "${1%.ogg}.aac" && rm "$1"' _ {}

cmake -S upstream -B build-data -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCOMPRESSED_AUDIO=aac -DBUILD_SERVER=OFF -DQML_BOX2D_MODULE=disabled
cmake --build build-data --parallel "$JOBS" --target \
  createShareFolders rcc_core rcc_menu rcc_activities all_activities BuildTranslationsgcompris_qt

share=$(dirname "$(find build-data -type d -name rcc -path '*share*' | head -1)")
rm -rf data
mkdir -p data
cp -R "$share/rcc" "$share/translations" data/
python3 upstream/tools/download-assets.py "$ASSETS" aac data/rcc

icons=data/Assets.xcassets/AppIcon.appiconset
mkdir -p "$icons"
rsvg-convert -w 1024 -h 1024 -b white upstream/images/gcompris-store-icon.svg -o "$icons/icon.png"
cat > "$icons/Contents.json" <<'JSON'
{
  "images": [{"filename": "icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
  "info": {"author": "gcompris-ipad", "version": 1}
}
JSON
