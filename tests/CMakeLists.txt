# Tests de lo propio (ios/games), con Qt de escritorio. Necesita upstream/ ya descargado.
#
# SPDX-License-Identifier: AGPL-3.0-only
cmake_minimum_required(VERSION 3.21)
project(gcompris-ipad-tests CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
set(ROOT ${CMAKE_SOURCE_DIR}/..)

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Test)
enable_testing()

foreach(name GameFilter GamePin)
  string(TOLOWER ${name} test)
  add_executable(tst_${test} tst_${test}.cpp
    ${ROOT}/ios/games/GameFilter.cpp ${ROOT}/ios/games/GameFilter.h
    ${ROOT}/ios/games/GamePin.cpp ${ROOT}/ios/games/GamePin.h)
  target_include_directories(tst_${test} PRIVATE ${ROOT}/ios/games)
  target_compile_definitions(tst_${test} PRIVATE
    AGES_FILE="${ROOT}/ios/games/ages.txt"
    ACTIVITIES_FILE="${ROOT}/upstream/src/activities/activities.txt")
  target_link_libraries(tst_${test} PRIVATE Qt6::Core Qt6::Test)
  add_test(NAME ${test} COMMAND tst_${test})
endforeach()
