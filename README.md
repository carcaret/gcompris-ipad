# GCompris para iPad

Compilación no oficial de [GCompris](https://gcompris.net) para iPad, de uso doméstico. GCompris no
publica versión para iOS; este repo pone lo que falta para compilarla sobre una versión fija del
original (`upstream.env`). No tiene relación con el proyecto GCompris ni con KDE.

**Estado:** funciona en un iPad real (2026-12-29).

## Qué cambia respecto al original

- **Ajustes > Juegos**, con un PIN que se elige la primera vez: el rango de edad y la lista de juegos, para mostrar u ocultar cada uno. Lo que
  se elige a mano manda sobre la edad. De entrada salen los de 6 a 10 años.
- No pregunta al empezar si descargar voces, imágenes y música cuando ya van dentro de la app.

## Cómo está hecho

- `scripts/fetch-upstream.sh`: descarga GCompris en `upstream/` y aplica `patches/`.
- `scripts/build-data.sh` (Linux): actividades, traducciones, voces en español e inglés e icono, en `data/`.
- `scripts/build-app.sh iphoneos|iphonesimulator` (macOS): la app sin firmar, con el CMake de `ios/`.
- `ios/games/`: el filtro de juegos (`GameFilter`), su PIN (`GamePin`), su página (`GameList.qml`) y las edades (`ages.txt`, una
  estimación: GCompris solo da dificultad). `patches/0002-game-filter.patch` lo engancha en el menú y
  los ajustes. Al subir de versión, `tests/` falla si alguna actividad nueva no tiene edad.
- `scripts/simulator-shots.sh`: la arranca en un iPad simulado y saca capturas.
- `scripts/ci-publish.sh`: publica la `.ipa` sin firmar como release `latest`.
- `.github/workflows/build.yml`: en cada push a `master`, compila para el iPad y publica; en las PR,
  compila también para el simulador y saca capturas.

Versiones: Qt 6.8.3 (la 6.9 cambia Charts por Graphs y Quick 3D) y Xcode 16.4 (los SDK posteriores
exigen escenas de UIKit).

## Licencia

AGPL-3.0, como GCompris (`LICENSE`). El código de GCompris y sus recursos son de sus autores.
