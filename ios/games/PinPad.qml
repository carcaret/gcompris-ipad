// Teclado del PIN: la primera vez se elige (se ven las cifras y se confirma); después, se pide.
//
// SPDX-License-Identifier: AGPL-3.0-only
import QtQuick
import core 1.0
import gcompris.games 1.0

import "qrc:/gcompris/src/core"

Column {
    id: pad
    spacing: GCStyle.baseMargins

    signal accepted

    readonly property bool choosing: !GamePin.chosen
    property string digits: ""
    onVisibleChanged: digits = ""

    function press(key: string) {
        if(key === "⌫")
            digits = digits.slice(0, -1);
        else if(key === "OK") {
            if(GamePin.choose(digits))
                accepted();
        }
        else if(digits.length < GamePin.length)
            digits += key;

        if(!choosing && digits.length === GamePin.length) {
            if(GamePin.matches(digits))
                accepted();
            else
                wrong.restart();
        }
    }

    GCText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: pad.choosing ? "Elige un PIN" : "PIN"
        fontSize: largeSize
    }

    Row {
        id: boxes
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: GCStyle.halfMargins

        Repeater {
            model: GamePin.length

            Rectangle {
                required property int index
                width: 50 * ApplicationInfo.ratio
                height: width
                radius: GCStyle.halfMargins
                color: GCStyle.lightBg

                GCText {
                    anchors.centerIn: parent
                    text: pad.digits.length <= parent.index ? "" : pad.choosing ? pad.digits[parent.index] : "●"
                    fontSize: largeSize
                }
            }
        }

        transform: Translate { id: shake }
        SequentialAnimation {
            id: wrong
            loops: 2
            NumberAnimation { target: shake; property: "x"; to: 12 * ApplicationInfo.ratio; duration: 60 }
            NumberAnimation { target: shake; property: "x"; to: -12 * ApplicationInfo.ratio; duration: 120 }
            NumberAnimation { target: shake; property: "x"; to: 0; duration: 60 }
            onFinished: pad.digits = ""
        }
    }

    Grid {
        anchors.horizontalCenter: parent.horizontalCenter
        columns: 3
        spacing: GCStyle.halfMargins

        Repeater {
            model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "⌫", "0", "OK"]

            GCButton {
                required property string modelData
                width: 80 * ApplicationInfo.ratio
                height: 60 * ApplicationInfo.ratio
                theme: "highContrast"
                text: modelData
                enabled: !wrong.running
                // Al pedirlo no hace falta OK: se comprueba con la última cifra
                opacity: modelData !== "OK" ? 1 : !pad.choosing ? 0 : pad.digits.length === GamePin.length ? 1 : 0.4
                onClicked: pad.press(modelData)
            }
        }
    }
}
