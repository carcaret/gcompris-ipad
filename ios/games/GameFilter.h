// Qué juegos salen en el menú: los de la edad elegida, salvo los que se muestran u ocultan a mano.
//
// SPDX-License-Identifier: AGPL-3.0-only
#pragma once

#include <QHash>
#include <QObject>
#include <QSettings>

class GameFilter : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int minAge READ minAge NOTIFY changed)
    Q_PROPERTY(int maxAge READ maxAge NOTIFY changed)
    Q_PROPERTY(int youngest READ youngest CONSTANT)
    Q_PROPERTY(int oldest READ oldest CONSTANT)

public:
    /// agesFile: la tabla de edades (ages.txt). settingsFile: dónde se guarda lo elegido.
    GameFilter(const QString &agesFile, const QString &settingsFile, QObject *parent = nullptr);

    /// El de la app, con su tabla y sus ajustes.
    static GameFilter *instance();
    /// Donde guarda la app lo elegido en Ajustes > Juegos.
    static QString settingsFile();

    int minAge() const;
    int maxAge() const;
    int youngest() const { return m_youngest; }
    int oldest() const { return m_oldest; }

    // `activity` es el nombre de la actividad, solo ("sudoku") o como lo da ActivityInfo
    // ("sudoku/Sudoku.qml"). Una que no esté en la tabla tiene edad 0 y se ve siempre.
    Q_INVOKABLE int age(const QString &activity) const;
    Q_INVOKABLE bool isVisible(const QString &activity) const;
    Q_INVOKABLE void setVisible(const QString &activity, bool visible);
    Q_INVOKABLE void setAges(int minAge, int maxAge);

Q_SIGNALS:
    void changed();

private:
    struct Game
    {
        int age = 0;
        bool hidden = false;
    };

    void loadAges(const QString &agesFile);
    bool isVisibleByDefault(const QString &name) const;

    QHash<QString, Game> m_games;
    int m_youngest = 0;
    int m_oldest = 0;
    QSettings m_settings;
};
