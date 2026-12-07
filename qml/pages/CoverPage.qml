import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: cover

    property var appSettings
    property int columns: 12
    property int rows: 16

    Column {
        anchors.centerIn: parent
        width: parent.width - 24
        spacing: 8

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: cover.appSettings && cover.appSettings.language === "fi"
                ? "MATOBOTTI" : "SNAKE BOT"
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeSmall
        }

        Label {
            id: bestScoreLabel
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: cover.appSettings && cover.appSettings.language === "fi"
                ? "Paras tulos: " + (cover.appSettings ? cover.appSettings.highScore : 0)
                : "Best score: " + (cover.appSettings ? cover.appSettings.highScore : 0)
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeMedium
        }

        Item {
            id: board
            width: Math.min(parent.width, Math.max(100, (parent.height - 110) * cover.columns / cover.rows))
            height: width * cover.rows / cover.columns
            anchors.horizontalCenter: parent.horizontalCenter

            Rectangle {
                anchors.fill: parent
                color: "#081725"
                border.width: 2
                border.color: "#65e6d5"
            }

            SnakeBotPreview {
                id: botPreview
                anchors.fill: parent
                columns: cover.columns
                rows: cover.rows
                animationEnabled: cover.visible
            }
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: cover.appSettings && cover.appSettings.language === "fi"
                ? "Botin pisteet: " + botPreview.demoScore
                : "Bot score: " + botPreview.demoScore
            color: Theme.secondaryColor
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    SequentialAnimation {
        running: cover.visible
        loops: Animation.Infinite

        NumberAnimation {
            target: bestScoreLabel
            property: "scale"
            to: 1.12
            duration: 350
            easing.type: Easing.OutQuad
        }

        NumberAnimation {
            target: bestScoreLabel
            property: "scale"
            to: 1.0
            duration: 450
            easing.type: Easing.InOutQuad
        }

        PauseAnimation { duration: 700 }
    }

}
