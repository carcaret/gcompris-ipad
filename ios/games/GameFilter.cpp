// SPDX-License-Identifier: AGPL-3.0-only
#include "GameFilter.h"

#include <QFile>
#include <QStandardPaths>
#include <QTextStream>

using namespace Qt::Literals::StringLiterals;

namespace {
constexpr int DEFAULT_MIN_AGE = 6;
const QString MIN_AGE_KEY = u"minAge"_s;
const QString MAX_AGE_KEY = u"maxAge"_s;
const QString HIDDEN_WORD = u"oculto"_s;

QString activityName(const QString &activity)
{
    return activity.section(u'/', 0, 0);
}

QString visibleKey(const QString &name)
{
    return u"visible/"_s + name;
}
}

GameFilter::GameFilter(const QString &agesFile, const QString &settingsFile, QObject *parent) :
    QObject(parent), m_settings(settingsFile, QSettings::IniFormat)
{
    loadAges(agesFile);
}

GameFilter *GameFilter::instance()
{
    static GameFilter filter(u":/games/ages.txt"_s, settingsFile());
    return &filter;
}

QString GameFilter::settingsFile()
{
    return QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation) + u"/games.conf"_s;
}

void GameFilter::loadAges(const QString &agesFile)
{
    QFile file(agesFile);
    if (!file.open(QFile::ReadOnly | QFile::Text)) {
        qWarning("No se puede leer la tabla de edades %s", qPrintable(agesFile));
        return;
    }
    QTextStream in(&file);
    for (QString line; in.readLineInto(&line);) {
        const QStringList words = line.split(u' ', Qt::SkipEmptyParts);
        if (words.size() < 2 || line.startsWith(u'#'))
            continue;
        const Game game { words[1].toInt(), words.value(2) == HIDDEN_WORD };
        m_games.insert(words[0], game);
        m_youngest = m_youngest == 0 ? game.age : qMin(m_youngest, game.age);
        m_oldest = qMax(m_oldest, game.age);
    }
}

int GameFilter::minAge() const
{
    return m_settings.value(MIN_AGE_KEY, DEFAULT_MIN_AGE).toInt();
}

int GameFilter::maxAge() const
{
    return m_settings.value(MAX_AGE_KEY, m_oldest).toInt();
}

int GameFilter::age(const QString &activity) const
{
    return m_games.value(activityName(activity)).age;
}

bool GameFilter::isVisibleByDefault(const QString &name) const
{
    const auto game = m_games.constFind(name);
    if (game == m_games.constEnd())
        return true;
    return !game->hidden && minAge() <= game->age && game->age <= maxAge();
}

bool GameFilter::isVisible(const QString &activity) const
{
    const QString name = activityName(activity);
    return m_settings.value(visibleKey(name), isVisibleByDefault(name)).toBool();
}

void GameFilter::setVisible(const QString &activity, bool visible)
{
    const QString name = activityName(activity);
    // Lo que coincide con lo que tocaría por edad no se guarda: así vuelve a seguir a la edad.
    if (visible == isVisibleByDefault(name))
        m_settings.remove(visibleKey(name));
    else
        m_settings.setValue(visibleKey(name), visible);
    Q_EMIT changed();
}

void GameFilter::setAges(int minAge, int maxAge)
{
    if (minAge == this->minAge() && maxAge == this->maxAge())
        return;
    m_settings.setValue(MIN_AGE_KEY, minAge);
    m_settings.setValue(MAX_AGE_KEY, maxAge);
    Q_EMIT changed();
}
