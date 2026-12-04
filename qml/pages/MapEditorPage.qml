import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    property var appSettings
    property var navigationWindow
    property int columns: 17
    property int rows: 23
    property var wallCells: []

    function text(english, finnish) {
        return appSettings.language === "fi" ? finnish : english
    }

    function toggleCell(cell) {
        var updated = wallCells.slice()
        var existing = updated.indexOf(cell)
        if (existing >= 0)
            updated.splice(existing, 1)
        else
            updated.push(cell)
        wallCells = updated
    }

    Component.onCompleted: {
        try {
            wallCells = JSON.parse(appSettings.customMapWalls || "[]")
        } catch (error) {
            wallCells = []
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height
        clip: true

        Column {
            id: content
            width: page.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: page.text("Custom map", "Oma kartta")
                description: page.text("Tap cells to add or remove obstacles.",
                                       "Lisää tai poista esteitä napauttamalla ruutuja.")
            }

            Item {
                id: mapGrid
                width: content.width - 2 * Theme.horizontalPageMargin
                height: width * page.rows / page.columns
                x: Theme.horizontalPageMargin

                Grid {
                    anchors.fill: parent
                    columns: page.columns
                    rows: page.rows

                    Repeater {
                        model: page.columns * page.rows

                        Rectangle {
                            property int cellX: index % page.columns
                            property int cellY: Math.floor(index / page.columns)
                            property bool boundary: cellX === 0 || cellX === page.columns - 1
                                || cellY === 0 || cellY === page.rows - 1
                            property bool startingPath: cellY === Math.floor(page.rows / 2)
                                && cellX >= Math.floor(page.columns / 2) - 2
                                && cellX <= Math.floor(page.columns / 2) + 2
                            property bool selected: page.wallCells.indexOf(index) >= 0

                            width: mapGrid.width / page.columns
                            height: mapGrid.height / page.rows
                            color: boundary ? Theme.secondaryColor
                                : startingPath ? Theme.rgba(Theme.highlightColor, 0.35)
                                : selected ? Theme.highlightColor
                                : Theme.rgba(Theme.primaryColor, 0.06)
                            border.width: 1
                            border.color: Theme.rgba(Theme.highlightColor, 0.3)

                            MouseArea {
                                anchors.fill: parent
                                enabled: !parent.boundary && !parent.startingPath
                                onClicked: page.toggleCell(index)
                            }
                        }
                    }
                }
            }

            Label {
                width: content.width - 2 * Theme.horizontalPageMargin
                x: Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                text: page.text("The outer border and starting lane are protected. Tap other cells to add or remove walls.",
                                "Ulkoreuna ja lähtökaista ovat suojattuja. Lisää tai poista muita seiniä napauttamalla.")
                color: Theme.secondaryColor
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Clear obstacles", "Tyhjennä esteet")
                onClicked: page.wallCells = []
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Save map", "Tallenna kartta")
                onClicked: {
                    page.appSettings.customMapWalls = JSON.stringify(page.wallCells)
                    page.navigationWindow.pageStack.pop()
                }
            }
        }
    }
}
