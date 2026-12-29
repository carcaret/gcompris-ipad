// Página de los ajustes, con PIN: el rango de edad y los juegos, para mostrar u ocultar cada uno.
//
// SPDX-License-Identifier: AGPL-3.0-only
import QtQuick
import core 1.0
import gcompris.games 1.0

import "qrc:/gcompris/src/core"

Rectangle {
    id: page
    color: GCStyle.configBg
    z: 10000
    anchors.fill: parent
    visible: false
    focus: visible

    signal close
    onClose: parent.forceActiveFocus()
    Keys.onEscapePressed: close()

    // Al abrirla y no antes: los títulos dependen del idioma elegido.
    property var games: []
    property bool unlocked: false
    onVisibleChanged: {
        unlocked = false;
        if(visible)
            games = sortedGames();
    }

    function sortedGames(): var {
        var list = [];
        for(var i = 0; i < ActivityInfoTree.menuTreeFull.length; i++) {
            var activity = ActivityInfoTree.menuTreeFull[i];
            list.push({
                name: activity.name,
                title: activity.title.replace(/\u00ad/g, ""),
                icon: "qrc:/gcompris/src/activities/" + activity.icon,
                age: GameFilter.age(activity.name)
            });
        }
        return list.sort((a, b) => a.age - b.age || a.title.localeCompare(b.title));
    }

    Rectangle {
        id: header
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: GCStyle.baseMargins
        }
        height: cancel.height + GCStyle.baseMargins
        radius: GCStyle.baseMargins
        color: GCStyle.lightBg

        GCText {
            anchors.centerIn: parent
            text: "Juegos"
            fontSize: largeSize
            font.weight: Font.DemiBold
        }

        GCButtonCancel {
            id: cancel
            apply: page.unlocked
            anchors.top: undefined
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: GCStyle.tinyMargins
            onClose: page.close()
        }
    }

    Rectangle {
        id: panel
        anchors {
            top: header.bottom
            bottom: parent.bottom
            left: header.left
            right: header.right
            topMargin: GCStyle.halfMargins
            bottomMargin: GCStyle.baseMargins
        }
        radius: GCStyle.baseMargins
        color: GCStyle.lightTransparentBg
        border.color: GCStyle.whiteBorder
        border.width: GCStyle.midBorder

        PinPad {
            anchors.centerIn: parent
            visible: !page.unlocked
            onAccepted: page.unlocked = true
        }

        GCText {
            id: ageLabel
            visible: page.unlocked
            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                margins: GCStyle.baseMargins
            }
            text: "De %1 a %2 años".arg(ageSlider.first.value).arg(ageSlider.second.value)
            fontSize: mediumSize
        }

        GCRangeSlider {
            id: ageSlider
            visible: page.unlocked
            anchors {
                top: ageLabel.bottom
                horizontalCenter: parent.horizontalCenter
                topMargin: GCStyle.halfMargins
            }
            width: Math.min(400 * ApplicationInfo.ratio, parent.width - 2 * GCStyle.baseMargins)
            from: GameFilter.youngest
            to: GameFilter.oldest
            first.onMoved: GameFilter.setAges(first.value, second.value)
            second.onMoved: GameFilter.setAges(first.value, second.value)
            Component.onCompleted: setValues(GameFilter.minAge, GameFilter.maxAge)
        }

        GridView {
            id: grid
            visible: page.unlocked
            anchors {
                top: ageSlider.bottom
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: GCStyle.baseMargins
            }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            maximumFlickVelocity: page.height * 3
            readonly property int columns: Math.max(1, Math.floor(width / (105 * ApplicationInfo.ratio)))
            cellWidth: Math.floor(width / columns)
            cellHeight: 125 * ApplicationInfo.ratio
            model: page.games
            // Abre por la edad elegida, no por los juegos que quedan fuera
            onModelChanged: positionViewAtIndex(Math.max(0, page.games.findIndex(game => game.age >= GameFilter.minAge)), GridView.Beginning)

            delegate: Item {
                id: cell
                required property var modelData
                property bool shown: GameFilter.isVisible(modelData.name)
                width: grid.cellWidth
                height: grid.cellHeight

                Connections {
                    target: GameFilter
                    function onChanged() { cell.shown = GameFilter.isVisible(cell.modelData.name) }
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: GCStyle.tinyMargins
                    radius: GCStyle.halfMargins
                    color: GCStyle.lightBg
                    opacity: cell.shown ? 1 : 0.5
                }

                Image {
                    id: icon
                    anchors {
                        top: parent.top
                        horizontalCenter: parent.horizontalCenter
                        topMargin: GCStyle.baseMargins * 1.4
                    }
                    source: cell.modelData.icon
                    height: parent.height * 0.42
                    width: height
                    sourceSize.height: height
                    fillMode: Image.PreserveAspectFit
                    opacity: cell.shown ? 1 : 0.35
                }

                GCText {
                    anchors {
                        top: icon.bottom
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                        margins: GCStyle.halfMargins
                    }
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: cell.modelData.title
                    fontSize: smallSize
                    fontSizeMode: Text.Fit
                    minimumPointSize: 6
                    wrapMode: Text.WordWrap
                    opacity: icon.opacity + 0.15
                }

                GCText {
                    anchors {
                        left: parent.left
                        top: parent.top
                        margins: GCStyle.halfMargins * 1.3
                    }
                    text: cell.modelData.age + "+"
                    fontSize: smallSize
                    opacity: icon.opacity + 0.15
                }

                Image {
                    anchors {
                        right: parent.right
                        top: parent.top
                        margins: GCStyle.halfMargins * 1.3
                    }
                    source: "qrc:/gcompris/src/core/resource/" + (cell.shown ? "apply.svg" : "cancel.svg")
                    width: 24 * ApplicationInfo.ratio
                    height: width
                    sourceSize.height: height
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: GameFilter.setVisible(cell.modelData.name, !cell.shown)
                }
            }
        }
    }
}
