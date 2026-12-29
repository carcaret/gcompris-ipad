// SPDX-License-Identifier: AGPL-3.0-only
#include <QSignalSpy>
#include <QTemporaryDir>
#include <QTest>

#include "GameFilter.h"

class TestGameFilter : public QObject
{
    Q_OBJECT

private:
    QScopedPointer<QTemporaryDir> m_dir;

    QString path(const QString &name) const { return m_dir->filePath(name); }

    static QStringList lines(const QString &fileName)
    {
        QFile file(fileName);
        if (!file.open(QFile::ReadOnly | QFile::Text))
            return {};
        QStringList list = QString::fromUtf8(file.readAll()).split('\n', Qt::SkipEmptyParts);
        list.removeIf([](const QString &line) { return line.startsWith('#'); });
        return list;
    }

private Q_SLOTS:
    void init()
    {
        m_dir.reset(new QTemporaryDir);
        QFile ages(path("ages.txt"));
        QVERIFY(ages.open(QFile::WriteOnly));
        ages.write("# comentario\ncolors 2\nalign4 5\nsudoku 6\nwordsgame 7 oculto\nchess 7\nbinary_bulb 10\n");
    }

    void agesComeFromTheTable()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        QCOMPARE(filter.age("sudoku"), 6);
        QCOMPARE(filter.age("sudoku/Sudoku.qml"), 6);
        QCOMPARE(filter.youngest(), 2);
        QCOMPARE(filter.oldest(), 10);
    }

    void startsFromSixYearsUp()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        QCOMPARE(filter.minAge(), 6);
        QCOMPARE(filter.maxAge(), 10);
        QVERIFY(!filter.isVisible("align4/Align4.qml"));
        QVERIFY(filter.isVisible("sudoku/Sudoku.qml"));
        QVERIFY(filter.isVisible("binary_bulb"));
        QVERIFY(!filter.isVisible("wordsgame"));
    }

    void agesAreInclusive()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        QSignalSpy changed(&filter, &GameFilter::changed);
        filter.setAges(5, 6);
        QCOMPARE(changed.count(), 1);
        QVERIFY(!filter.isVisible("colors"));
        QVERIFY(filter.isVisible("align4"));
        QVERIFY(filter.isVisible("sudoku"));
        QVERIFY(!filter.isVisible("chess"));
        filter.setAges(5, 6);
        QCOMPARE(changed.count(), 1);
    }

    void choosingByHandBeatsTheAge()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        filter.setVisible("align4/Align4.qml", true);
        filter.setVisible("sudoku", false);
        filter.setVisible("wordsgame", true);
        QVERIFY(filter.isVisible("align4"));
        QVERIFY(!filter.isVisible("colors"));
        filter.setAges(6, 7);
        QVERIFY(filter.isVisible("align4"));
        QVERIFY(!filter.isVisible("sudoku"));
        QVERIFY(filter.isVisible("wordsgame"));
    }

    void backToTheDefaultFollowsTheAgeAgain()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        filter.setVisible("sudoku", false);
        filter.setVisible("sudoku", true);
        filter.setAges(7, 10);
        QVERIFY(!filter.isVisible("sudoku"));
    }

    void choicesSurviveARestart()
    {
        {
            GameFilter filter(path("ages.txt"), path("games.conf"));
            filter.setAges(4, 8);
            filter.setVisible("chess", false);
        }
        GameFilter filter(path("ages.txt"), path("games.conf"));
        QCOMPARE(filter.minAge(), 4);
        QCOMPARE(filter.maxAge(), 8);
        QVERIFY(!filter.isVisible("chess"));
    }

    void unknownGamesAreVisible()
    {
        GameFilter filter(path("ages.txt"), path("games.conf"));
        QCOMPARE(filter.age("nueva"), 0);
        QVERIFY(filter.isVisible("nueva/Nueva.qml"));
    }

    // Al subir de versión de GCompris, avisa de las actividades nuevas (o quitadas) sin edad.
    void theTableHasEveryActivity()
    {
        QStringList activities = lines(ACTIVITIES_FILE);
        QStringList withAge;
        for (const QString &line : lines(AGES_FILE)) {
            const QStringList words = line.split(' ');
            QVERIFY2(words[1].toInt() > 0, qPrintable(line));
            QVERIFY2(words.size() == 2 || words[2] == "oculto", qPrintable(line));
            withAge << words[0];
        }
        activities.sort();
        withAge.sort();
        QVERIFY(!activities.isEmpty());
        QCOMPARE(withAge, activities);
    }
};

QTEST_GUILESS_MAIN(TestGameFilter)
#include "tst_gamefilter.moc"
