// SPDX-License-Identifier: AGPL-3.0-only
#include <QTemporaryDir>
#include <QTest>

#include "GameFilter.h"
#include "GamePin.h"

class TestGamePin : public QObject
{
    Q_OBJECT

private:
    QScopedPointer<QTemporaryDir> m_dir;

    QString settings() const { return m_dir->filePath("games.conf"); }

private Q_SLOTS:
    void init() { m_dir.reset(new QTemporaryDir); }

    void nothingMatchesUntilOneIsChosen()
    {
        GamePin pin(settings());
        QVERIFY(!pin.isChosen());
        QVERIFY(!pin.matches(""));
        QVERIFY(!pin.matches("0000"));
    }

    void onlyFourDigits_data()
    {
        QTest::addColumn<QString>("text");
        for (const char *text : { "", "123", "12345", "12a4", "12 4" })
            QTest::newRow(text) << QString(text);
    }

    void onlyFourDigits()
    {
        QFETCH(QString, text);
        GamePin pin(settings());
        QVERIFY(!pin.choose(text));
        QVERIFY(!pin.isChosen());
    }

    void chosenOnceAndKept()
    {
        {
            GamePin pin(settings());
            QVERIFY(pin.choose("0427"));
            QVERIFY(!pin.choose("9999"));
        }
        GamePin pin(settings());
        QVERIFY(pin.isChosen());
        QVERIFY(pin.matches("0427"));
        QVERIFY(!pin.matches("427"));
        QVERIFY(!pin.matches("9999"));
    }

    // Los dos guardan en el mismo fichero: ninguno pisa lo del otro.
    void sharesTheFileWithTheFilter()
    {
        {
            GameFilter filter(AGES_FILE, settings());
            GamePin pin(settings());
            QVERIFY(pin.choose("0427"));
            filter.setAges(7, 9);
        }
        QCOMPARE(GameFilter(AGES_FILE, settings()).minAge(), 7);
        QVERIFY(GamePin(settings()).matches("0427"));
    }
};

QTEST_GUILESS_MAIN(TestGamePin)
#include "tst_gamepin.moc"
