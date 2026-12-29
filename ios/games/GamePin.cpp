// SPDX-License-Identifier: AGPL-3.0-only
#include "GamePin.h"

#include <algorithm>

#include "GameFilter.h"

using namespace Qt::Literals::StringLiterals;

namespace {
constexpr int PIN_LENGTH = 4;
const QString PIN_KEY = u"pin"_s;
}

GamePin::GamePin(const QString &settingsFile, QObject *parent) :
    QObject(parent), m_settings(settingsFile, QSettings::IniFormat)
{
}

GamePin *GamePin::instance()
{
    static GamePin pin(GameFilter::settingsFile());
    return &pin;
}

int GamePin::length() const
{
    return PIN_LENGTH;
}

bool GamePin::isValid(const QString &pin)
{
    return pin.size() == PIN_LENGTH
        && std::all_of(pin.cbegin(), pin.cend(), [](QChar c) { return c >= u'0' && c <= u'9'; });
}

bool GamePin::isChosen() const
{
    return isValid(m_settings.value(PIN_KEY).toString());
}

bool GamePin::choose(const QString &pin)
{
    if (isChosen() || !isValid(pin))
        return false;
    m_settings.setValue(PIN_KEY, pin);
    Q_EMIT chosenChanged();
    return true;
}

bool GamePin::matches(const QString &pin) const
{
    return isChosen() && pin == m_settings.value(PIN_KEY).toString();
}
