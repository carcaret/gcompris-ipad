# GCompris para iPad

Compilación no oficial de [GCompris](https://gcompris.net) para iPad, de uso doméstico. GCompris no
publica versión para iOS; este repo pone lo que falta para compilarla sobre una versión fija del
original (`upstream.env`). No tiene relación con el proyecto GCompris ni con KDE.

**Estado:** prueba de compilación (2026-12-29).

## Cómo está hecho

- `scripts/fetch-upstream.sh`: descarga GCompris en `upstream/` y aplica `patches/`.
- `scripts/build-data.sh` (Linux): actividades, traducciones, voces en español e inglés e icono, en `data/`.
- `scripts/build-app.sh iphoneos|iphonesimulator` (macOS): la app sin firmar, con el CMake de `ios/`.
- `scripts/simulator-shots.sh`: la arranca en un iPad simulado y saca capturas.
- `.github/workflows/build.yml`: todo lo anterior en cada push.

Versiones: Qt 6.8.3 (la 6.9 cambia Charts por Graphs y Quick 3D) y Xcode 16.4 (los SDK posteriores
exigen escenas de UIKit).

## Licencia

AGPL-3.0, como GCompris (`LICENSE`). El código de GCompris y sus recursos son de sus autores.
