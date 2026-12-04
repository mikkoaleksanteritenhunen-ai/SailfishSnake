import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    id: cover

    property var appSettings
    property int columns: 12
    property int rows: 16
    property var route: []
    property var snake: []
    property int food: -1
    property int demoScore: 0

    function cellAtRouteIndex(routeIndex) {
        return route[(routeIndex + route.length) % route.length]
    }

    function routeIndexOfCell(cell) {
        for (var i = 0; i < route.length; ++i) {
            if (route[i] === cell)
                return i
        }
        return -1
    }

    function routeIsOccupied(routeIndex) {
        for (var i = 0; i < snake.length; ++i) {
            if (snake[i] === routeIndex)
                return true
        }
        return false
    }

    function placeFood() {
        var choices = []
        for (var i = 0; i < route.length; ++i) {
            if (!routeIsOccupied(i))
                choices.push(i)
        }
        return choices.length > 0 ? choices[Math.floor(Math.random() * choices.length)] : -1
    }

    function initializeDemo() {
        route = []
        for (var x = 1; x < columns - 1; ++x)
            route.push(columns + x)
        for (var y = 2; y < rows - 1; ++y)
            route.push(y * columns + columns - 2)
        for (var bottomX = columns - 3; bottomX >= 1; --bottomX)
            route.push((rows - 2) * columns + bottomX)
        for (var leftY = rows - 3; leftY >= 2; --leftY)
            route.push(leftY * columns + 1)

        snake = [0, route.length - 1, route.length - 2]
        demoScore = 0
        food = placeFood()
    }

    function advanceBot() {
        if (route.length === 0 || snake.length >= route.length - 2) {
            initializeDemo()
            return
        }

        var next = (snake[0] + 1) % route.length
        if (next === food) {
            snake = [next].concat(snake)
            demoScore += 10
            food = placeFood()
        } else {
            var updated = [next].concat(snake)
            updated.pop()
            snake = updated
        }
    }

    function cellColor(cell) {
        if (routeIndexOfCell(cell) < 0)
            return "transparent"
        if (routeIndexOfCell(cell) === food)
            return "#ff5964"
        for (var i = 0; i < snake.length; ++i) {
            if (snake[i] === routeIndexOfCell(cell))
                return i === 0 ? "#65e6d5" : "#31b9b0"
        }
        return "#102b3c"
    }

    Component.onCompleted: initializeDemo()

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

        Item {
            id: board
            width: Math.min(parent.width, Math.max(100, (parent.height - 70) * cover.columns / cover.rows))
            height: width * cover.rows / cover.columns
            anchors.horizontalCenter: parent.horizontalCenter

            Grid {
                anchors.fill: parent
                columns: cover.columns
                rows: cover.rows

                Repeater {
                    model: cover.columns * cover.rows

                    Rectangle {
                        width: board.width / cover.columns
                        height: board.height / cover.rows
                        color: cover.cellColor(index)
                        border.width: 1
                        border.color: "#365064"
                    }
                }
            }
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: cover.appSettings && cover.appSettings.language === "fi"
                ? "Pisteet: " + cover.demoScore : "Score: " + cover.demoScore
            color: Theme.secondaryColor
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    Timer {
        interval: 180
        repeat: true
        running: cover.visible
        onTriggered: cover.advanceBot()
    }

}
