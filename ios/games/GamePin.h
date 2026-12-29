// El PIN de Ajustes > Juegos. Se elige la primera vez y se guarda solo en el aparato.
//
// SPDX-License-Identifier: AGPL-3.0-only
#pragma once

#include <QObject>
#include <QSettings>

class GamePin : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool chosen READ isChosen NOTIFY chosenChanged)
    Q_PROPERTY(int length READ length CONSTANT)

public:
    explicit GamePin(const QString &settingsFile, QObject *parent = nullptr);

    /// El de la app.
    static GamePin *instance();

    bool isChosen() const;
    int length() const;

    /// Fija el PIN. Solo si aún no hay y son `length` cifras; si no, devuelve false.
    Q_INVOKABLE bool choose(const QString &pin);
    Q_INVOKABLE bool matches(const QString &pin) const;

Q_SIGNALS:
    void chosenChanged();

private:
    static bool isValid(const QString &pin);

    QSettings m_settings;
};
