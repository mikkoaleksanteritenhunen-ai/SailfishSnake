import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    property var appSettings
    property var navigationWindow

    function text(english, finnish) {
        if (appSettings && appSettings.language === "fi") {
            return finnish
        }
        return english
    }

    Item {
        anchors.fill: parent

        Repeater {
            model: 7

            Rectangle {
                width: 8 + (index % 3) * 5
                height: width
                radius: width / 2
                x: page.width * (0.12 + (index * 0.137) % 0.78)
                color: page.appSettings.colorTheme === "neon" ? "#39ffb6" : Theme.highlightColor
                opacity: 0.09

                NumberAnimation on y {
                    loops: Animation.Infinite
                    from: page.height + 35 + index * 55
                    to: -50
                    duration: 9000 + index * 1500
                    easing.type: Easing.InOutSine
                }
            }
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height
        clip: true

        Column {
            id: content

            width: page.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: page.text("Snake", "Matopeli")
                description: page.text(
                    "A classic game for Sailfish OS",
                    "Klassinen matopeli Sailfish OS:lle"
                )
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 2 * Theme.horizontalPageMargin
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap

                text: page.text(
                    "Eat the food, grow longer and avoid the walls and your tail.",
                    "Syö ruoka, kasva ja vältä seiniä sekä omaa häntääsi."
                )

                color: Theme.secondaryColor
            }

            Column {
                width: parent.width
                spacing: Theme.paddingSmall

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: page.text("Best score: %1", "Ennätys: %1")
                          .arg(page.appSettings.highScore)
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeLarge
                }

                Button {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: page.text("Start game", "Aloita peli")

                    onClicked: {
                        page.navigationWindow.pageStack.push(Qt.resolvedUrl("MainPage.qml"), {
                            "appSettings": page.appSettings,
                            "navigationWindow": page.navigationWindow
                        })
                    }
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Settings", "Asetukset")

                onClicked: {
                    page.navigationWindow.pageStack.push(Qt.resolvedUrl("SettingsPage.qml"), {
                        "appSettings": page.appSettings,
                        "navigationWindow": page.navigationWindow
                    })
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Statistics & awards", "Tilastot ja palkinnot")

                onClicked: {
                    page.navigationWindow.pageStack.push(Qt.resolvedUrl("StatsPage.qml"), {
                        "appSettings": page.appSettings,
                        "navigationWindow": page.navigationWindow
                    })
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("About", "Tietoja")

                onClicked: {
                    page.navigationWindow.pageStack.push(Qt.resolvedUrl("AboutPage.qml"), {
                        "appSettings": page.appSettings
                    })
                }
            }

            TextSwitch {
                text: page.text("Background music", "Taustamusiikki")
                checked: page.appSettings.musicEnabled
                onCheckedChanged: page.appSettings.musicEnabled = checked
            }

            Rectangle {
                width: Math.min(112, parent.width - 2 * Theme.horizontalPageMargin)
                height: width * 16 / 12
                anchors.horizontalCenter: parent.horizontalCenter
                radius: Theme.paddingSmall
                color: "#081725"
                border.width: 2
                border.color: Theme.highlightColor

                SnakeBotPreview {
                    anchors.fill: parent
                    anchors.margins: 4
                }
            }
        }
    }
}
