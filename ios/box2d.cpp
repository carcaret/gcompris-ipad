// Registra Box2D al arrancar: en las demás plataformas es un plugin de QML que se carga de una
// carpeta, y en iOS todo va enlazado dentro de la app.
//
// SPDX-License-Identifier: AGPL-3.0-only
#include <QCoreApplication>

#include "box2dplugin.h"

static void registerBox2D()
{
    Box2DPlugin().registerTypes("Box2D");
}
Q_COREAPP_STARTUP_FUNCTION(registerBox2D)
