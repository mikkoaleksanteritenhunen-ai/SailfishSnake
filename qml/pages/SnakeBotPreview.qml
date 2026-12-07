import QtQuick 2.0

Item {
    id: preview
    clip: true

    property int columns: 12
    property int rows: 16
    property bool animationEnabled: true
    property var route: []
    property var snake: []
    property int food: -1
    property int demoScore: 0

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
        var routeIndex = routeIndexOfCell(cell)
        if (routeIndex < 0)
            return "transparent"
        if (routeIndex === food)
            return "#ff5964"
        for (var i = 0; i < snake.length; ++i) {
            if (snake[i] === routeIndex)
                return i === 0 ? "#65e6d5" : "#31b9b0"
        }
        return "#102b3c"
    }

    Grid {
        anchors.fill: parent
        columns: preview.columns
        rows: preview.rows

        Repeater {
            model: preview.columns * preview.rows

            Rectangle {
                width: preview.width / preview.columns
                height: preview.height / preview.rows
                color: preview.cellColor(index)
                border.width: 1
                border.color: "#365064"
            }
        }
    }

    Timer {
        interval: 180
        repeat: true
        running: preview.animationEnabled && preview.visible
        onTriggered: preview.advanceBot()
    }

    Component.onCompleted: initializeDemo()
}
