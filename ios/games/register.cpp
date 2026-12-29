// Pone GameFilter a disposición del QML de GCompris: import gcompris.games 1.0
//
// SPDX-License-Identifier: AGPL-3.0-only
#include <QCoreApplication>
#include <QQmlEngine>

#include "GameFilter.h"

static void registerGameFilter()
{
    qmlRegisterSingletonType<GameFilter>("gcompris.games", 1, 0, "GameFilter", [](QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(GameFilter::instance(), QJSEngine::CppOwnership);
        return GameFilter::instance();
    });
}
Q_COREAPP_STARTUP_FUNCTION(registerGameFilter)
