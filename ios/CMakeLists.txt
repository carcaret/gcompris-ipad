# GCompris para iPad: el código de upstream/ enlazado estáticamente con Qt para iOS.
#
# El CMake original da por hecho que compilar en un Mac es compilar para macOS, así que aquí hay uno
# propio, solo con la app. Los datos (rcc, traducciones, icono) los prepara scripts/build-data.sh y
# los mete en el .app scripts/build-app.sh.
#
# SPDX-License-Identifier: AGPL-3.0-only
cmake_minimum_required(VERSION 3.21)
project(gcompris-ipad C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

set(UPSTREAM ${CMAKE_SOURCE_DIR}/../upstream)
set(DATA ${CMAKE_SOURCE_DIR}/../data)
set(BUNDLE_ID "com.carcaret.gcompris" CACHE STRING "Identificador de la app")
set(BUILD_NUMBER "1" CACHE STRING "Número de compilación")

file(STRINGS ${UPSTREAM}/CMakeLists.txt version_lines REGEX "^set\\(GCOMPRIS_(MAJOR|MINOR)_VERSION [0-9]+\\)")
foreach(line ${version_lines})
  string(REGEX MATCH "GCOMPRIS_(MAJOR|MINOR)_VERSION ([0-9]+)" _ ${line})
  set(GCOMPRIS_${CMAKE_MATCH_1} ${CMAKE_MATCH_2})
endforeach()
set(GCOMPRIS_VERSION ${GCOMPRIS_MAJOR}.${GCOMPRIS_MINOR})
math(EXPR GCOMPRIS_VERSION_CODE "${GCOMPRIS_MAJOR}*10000 + ${GCOMPRIS_MINOR}*100")
string(TIMESTAMP BUILD_DATE %Y%m)

find_package(Qt6 6.8 REQUIRED COMPONENTS
  Core Gui Widgets Qml Quick QuickControls2 QuickTemplates2 QmlWorkerScript
  Network Svg Multimedia Sensors Charts)
qt_policy(SET QTP0002 NEW)

configure_file(config.h.in ${CMAKE_BINARY_DIR}/generated/config.h @ONLY)

# --- Box2D (física de tres actividades) ---
file(GLOB_RECURSE BOX2D_SOURCES ${UPSTREAM}/external/qml-box2d/Box2D/*.cpp)
file(GLOB QML_BOX2D_SOURCES ${UPSTREAM}/external/qml-box2d/*.cpp ${UPSTREAM}/external/qml-box2d/*.h)
add_library(box2d STATIC ${BOX2D_SOURCES} ${QML_BOX2D_SOURCES})
target_include_directories(box2d PUBLIC ${UPSTREAM}/external/qml-box2d ${UPSTREAM}/external/qml-box2d/Box2D)
target_compile_definitions(box2d PRIVATE QT_STATICPLUGIN)
target_link_libraries(box2d PUBLIC Qt6::Core Qt6::Qml Qt6::Quick)

# --- La app ---
set(CORE ${UPSTREAM}/src/core)
file(GLOB CORE_SOURCES ${CORE}/*.cpp ${CORE}/*.h ${CORE}/synth/*.cpp ${CORE}/synth/*.h)
list(FILTER CORE_SOURCES EXCLUDE REGEX "ApplicationAndroid")

qt_add_executable(gcompris MACOSX_BUNDLE
  ${CORE_SOURCES}
  box2d.cpp
  games/GameFilter.cpp
  games/GameFilter.h
  games/GamePin.cpp
  games/GamePin.h
  games/register.cpp
  ${DATA}/Assets.xcassets)
set_source_files_properties(${DATA}/Assets.xcassets PROPERTIES MACOSX_PACKAGE_LOCATION Resources)

qt_add_resources(gcompris games PREFIX /games BASE games FILES
  games/ages.txt games/GameList.qml games/PinPad.qml)

target_include_directories(gcompris PRIVATE ${CMAKE_BINARY_DIR}/generated ${CORE} games)
target_compile_definitions(gcompris PRIVATE
  QT_USE_QSTRINGBUILDER QT_NO_CAST_TO_ASCII QT_NO_URL_CAST_FROM_STRING QT_NO_KEYWORDS QT_NO_FOREACH)
target_link_libraries(gcompris PRIVATE box2d
  Qt6::Core Qt6::Gui Qt6::Widgets Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::QuickTemplates2
  Qt6::QmlWorkerScript Qt6::Network Qt6::Svg Qt6::Multimedia Qt6::Sensors Qt6::Charts)
if(CMAKE_OSX_SYSROOT MATCHES "simulator")
  # El FFmpeg de Qt no trae simulador para x86_64, lo único que trae el resto de Qt.
  qt_import_plugins(gcompris EXCLUDE Qt6::QFFmpegMediaPlugin)
else()
  qt_add_ios_ffmpeg_libraries(gcompris)
endif()

set_target_properties(gcompris PROPERTIES
  MACOSX_BUNDLE_INFO_PLIST ${CMAKE_SOURCE_DIR}/Info.plist.in
  MACOSX_BUNDLE_GUI_IDENTIFIER ${BUNDLE_ID}
  MACOSX_BUNDLE_SHORT_VERSION_STRING ${GCOMPRIS_VERSION}
  MACOSX_BUNDLE_BUNDLE_VERSION ${BUILD_NUMBER}
  XCODE_ATTRIBUTE_PRODUCT_BUNDLE_IDENTIFIER ${BUNDLE_ID}
  XCODE_ATTRIBUTE_TARGETED_DEVICE_FAMILY "2"
  XCODE_ATTRIBUTE_ASSETCATALOG_COMPILER_APPICON_NAME AppIcon)
