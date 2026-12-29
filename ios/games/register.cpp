// Pone GameFilter y GamePin a disposición del QML de GCompris: import gcompris.games 1.0
//
// SPDX-License-Identifier: AGPL-3.0-only
#include <QCoreApplication>
#include <QQmlEngine>

#include "GameFilter.h"
#include "GamePin.h"

template<typename T>
static void registerSingleton(const char *name)
{
    qmlRegisterSingletonType<T>("gcompris.games", 1, 0, name, [](QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(T::instance(), QJSEngine::CppOwnership);
        return T::instance();
    });
}

static void registerGames()
{
    registerSingleton<GameFilter>("GameFilter");
    registerSingleton<GamePin>("GamePin");
}
Q_COREAPP_STARTUP_FUNCTION(registerGames)
