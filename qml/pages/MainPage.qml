import QtQuick 2.0
import QtMultimedia 5.0
import QtFeedback 5.0
import Sailfish.Silica 1.0

Page {
    id: page
    focus: true
    allowedOrientations: Orientation.All

    property var appSettings
    property var navigationWindow
    property bool landscapeLayout: width > height
    property int columns: landscapeLayout ? 23 : 17
    property int rows: landscapeLayout ? 17 : 23
    property int cellCount: columns * rows
    property var snake: []
    property int food: -1
    property int direction: 0
    property int score: 0
    property int survivalSeconds: 0
    property bool playing: false
    property int powerUpCell: -1
    property string powerUpType: ""
    property string lastPowerUpLabel: ""
    property bool invincibleActive: false
    property bool treeShieldActive: false
    property bool wallGraceActive: false
    property bool wallGraceUsed: false
    property bool statisticsSavedForGame: false
    property string gameState: "ready"
    property var customWalls: []

    Keys.onPressed: {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Escape) {
            page.togglePause()
            event.accepted = true
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right
                   || event.key === Qt.Key_Up || event.key === Qt.Key_Down
                   || event.key === Qt.Key_A || event.key === Qt.Key_D
                   || event.key === Qt.Key_W || event.key === Qt.Key_S) {
            page.handleDirectionKey(event.key)
            event.accepted = true
        }
    }

    function text(english, finnish) {
        return appSettings.language === "fi" ? finnish : english
    }

    function formatClock(seconds) {
        var minutes = Math.floor(seconds / 60)
        var remaining = seconds % 60
        return minutes + ":" + (remaining < 10 ? "0" : "") + remaining
    }

    function containsCell(cell) {
        for (var i = 0; i < snake.length; ++i) {
            if (snake[i] === cell)
                return true
        }
        return false
    }

    function isWallCell(cell) {
        var x = cell % columns
        var y = Math.floor(cell / columns)
        if (appSettings.mapStyle !== "wrap"
                && (x === 0 || x === columns - 1 || y === 0 || y === rows - 1))
            return true
        if (appSettings.mapStyle === "custom")
            return customWalls.indexOf(cell) !== -1
        if (appSettings.mapStyle !== "maze")
            return false
        var centerX = Math.floor(columns / 2)
        var centerY = Math.floor(rows / 2)
        var verticalStart = Math.floor(rows * 0.15)
        var verticalEnd = Math.ceil(rows * 0.85)
        var horizontalStart = Math.floor(columns * 0.28)
        var horizontalEnd = Math.ceil(columns * 0.72)
        return ((x === Math.floor(columns * 0.28) || x === Math.ceil(columns * 0.72))
                && y >= verticalStart && y <= verticalEnd
                && y !== centerY - 1 && y !== centerY)
                || ((y === Math.floor(rows * 0.28) || y === Math.ceil(rows * 0.72))
                    && x >= horizontalStart && x <= horizontalEnd
                    && x !== centerX - 1 && x !== centerX)
    }

    function emptyCell() {
        var emptyCells = []
        for (var cell = 0; cell < cellCount; ++cell) {
            if (!containsCell(cell) && !isWallCell(cell) && cell !== food && cell !== powerUpCell)
                emptyCells.push(cell)
        }
        if (emptyCells.length === 0)
            return -1
        return emptyCells[Math.floor(Math.random() * emptyCells.length)]
    }

    function cellColor(cell) {
        if (isWallCell(cell))
            return Theme.rgba(Theme.secondaryColor, 0.65)
        if (cell === powerUpCell || cell === food)
            return "transparent"
        if (snake.length > 0 && cell === snake[0]) {
            if (appSettings.colorTheme === "neon")
                return "#39ffb6"
            if (appSettings.colorTheme === "ocean")
                return "#67e8f9"
            if (appSettings.colorTheme === "sunset")
                return "#ff9f68"
            if (appSettings.colorTheme === "forest")
                return "#a3e635"
            if (appSettings.colorTheme === "custom")
                return appSettings.customSnakeColor
            return Theme.primaryColor
        }
        if (containsCell(cell)) {
            if (appSettings.colorTheme === "neon")
                return "#00a8ff"
            if (appSettings.colorTheme === "ocean")
                return "#168aad"
            if (appSettings.colorTheme === "sunset")
                return "#e85d75"
            if (appSettings.colorTheme === "forest")
                return "#4d9b68"
            if (appSettings.colorTheme === "custom")
                return Qt.darker(appSettings.customSnakeColor, 1.25)
            return Theme.secondaryHighlightColor
        }
        return Theme.rgba(Theme.primaryColor, 0.08)
    }

    function placeFood() {
        return emptyCell()
    }

    function mapRecordSetting() {
        return "highScore" + appSettings.mapStyle.charAt(0).toUpperCase()
                + appSettings.mapStyle.substring(1)
    }

    function topScoresSetting() {
        return "topScores" + appSettings.mapStyle.charAt(0).toUpperCase()
                + appSettings.mapStyle.substring(1)
    }

    function saveTopScore() {
        if (score <= 0)
            return
        var setting = topScoresSetting()
        var scores
        try {
            scores = JSON.parse(appSettings[setting] || "[]")
        } catch (error) {
            scores = []
        }
        scores.push({ "score": score, "date": new Date().toISOString().substring(0, 10) })
        scores.sort(function(a, b) { return b.score - a.score })
        scores = scores.slice(0, 10)
        appSettings[setting] = JSON.stringify(scores)
    }

    function loadCustomWalls() {
        try {
            var storedWalls = JSON.parse(appSettings.customMapWalls || "[]")
            if (landscapeLayout) {
                var landscapeWalls = []
                for (var i = 0; i < storedWalls.length; ++i) {
                    var originalCell = storedWalls[i]
                    var x = originalCell % 17
                    var y = Math.floor(originalCell / 17)
                    var landscapeX = Math.round(x * (columns - 1) / 16)
                    var landscapeY = Math.round(y * (rows - 1) / 22)
                    landscapeWalls.push(landscapeY * columns + landscapeX)
                }
                customWalls = landscapeWalls
            } else {
                customWalls = storedWalls
            }
        } catch (error) {
            customWalls = []
        }
    }

    function updateBoardForOrientation() {
        columns = landscapeLayout ? 23 : 17
        rows = landscapeLayout ? 17 : 23
        loadCustomWalls()
    }

    function handleDirectionKey(key) {
        if (key === Qt.Key_Left || key === Qt.Key_A)
            requestDirection(2)
        else if (key === Qt.Key_Right || key === Qt.Key_D)
            requestDirection(0)
        else if (key === Qt.Key_Up || key === Qt.Key_W)
            requestDirection(3)
        else if (key === Qt.Key_Down || key === Qt.Key_S)
            requestDirection(1)
    }

    function confirmRestart() {
        if (gameState !== "playing" && gameState !== "paused")
            return
        navigationWindow.pageStack.push(restartDialogComponent)
    }

    function saveMapRecord() {
        var setting = mapRecordSetting()
        if (score > appSettings[setting])
            appSettings[setting] = score
    }

    function powerUpLabel() {
        if (wallGraceActive)
            return text("Warning! Turn now!", "Varoitus! Käänny nyt!")
        if (invincibleActive)
            return text("Star: invincible!", "Tähti: kuolematon!")
        if (treeShieldActive)
            return text("Tree shield ready: one collision escape", "Puun suoja: yksi törmäysväistö jäljellä")
        if (lastPowerUpLabel.length > 0)
            return lastPowerUpLabel
        if (powerUpCell >= 0) {
            if (powerUpType === "banana")
                return text("Banana: +25 points", "Banaani: +25 pistettä")
            if (powerUpType === "star")
                return text("Bright star: temporary invincibility", "Kirkas tähti: hetkellinen kuolemattomuus")
            return text("Tree: one extra escape from a collision", "Puu: yksi lisämahdollisuus väistää törmäys")
        }
        if (gameState === "playing" && food >= 0)
            return text("Apple: +10 points and grows", "Omena: +10 pistettä ja kasvattaa")
        return ""
    }

    function beginWallGrace() {
        if (appSettings.wallWarningEnabled && !wallGraceUsed) {
            wallGraceUsed = true
            wallGraceActive = true
            wallGraceTimer.interval = Math.max(1, appSettings.wallWarningSeconds) * 1000
            wallGraceTimer.restart()
            return true
        }
        if (treeShieldActive) {
            treeShieldActive = false
            wallGraceUsed = true
            wallGraceActive = true
            wallGraceTimer.interval = 1000
            wallGraceTimer.restart()
            return true
        }
        return false
    }

    function markAchievement(settingName) {
        if (!appSettings[settingName])
            appSettings[settingName] = new Date().toISOString()
    }

    function updateAchievements() {
        if (appSettings.foodEaten >= 1)
            markAchievement("achievementFirstBiteAt")
        if (score >= 100)
            markAchievement("achievementMasterAt")
        if (survivalSeconds >= 120)
            markAchievement("achievementSurvivorAt")
        if (appSettings.gamesPlayed >= 10)
            markAchievement("achievementDedicatedAt")
        if (appSettings.foodEaten >= 50)
            markAchievement("achievementHungryAt")
        if (snake.length >= 50)
            markAchievement("achievementLongSnakeAt")
        if (snake.length >= 25)
            markAchievement("achievementSnake25At")
        if (snake.length >= 100)
            markAchievement("achievementSnake100At")
        if (survivalSeconds >= 300)
            markAchievement("achievementFiveMinutesAt")
        if (gameState === "won")
            markAchievement("achievementChampionAt")
    }

    function startGame() {
        if (gameState === "playing" || gameState === "paused")
            saveGameStatistics()
        updateBoardForOrientation()
        statisticsSavedForGame = false

        var center = Math.floor(rows / 2) * columns + Math.floor(columns / 2)
        snake = [center, center - 1, center - 2]
        direction = 0
        score = 0
        survivalSeconds = 0
        powerUpCell = -1
        powerUpType = ""
        invincibleActive = false
        treeShieldActive = false
        wallGraceActive = false
        wallGraceUsed = false
        lastPowerUpLabel = ""
        lastPowerUpTimer.stop()
        invincibilityTimer.stop()
        wallGraceTimer.stop()
        if (navigationWindow)
            navigationWindow.musicScene = "game"
        appSettings.gamesPlayed += 1
        food = placeFood()
        gameState = "playing"
        playing = true
        updateAchievements()
        playSound(startSound)
        vibrate(25, 0.3)
        forceActiveFocus()
    }

    function requestDirection(nextDirection) {
        if (!playing)
            return
        if ((nextDirection + 2) % 4 !== direction)
            direction = nextDirection
    }

    function endGame(state) {
        playing = false
        gameState = state
        powerUpCell = -1
        powerUpType = ""
        invincibleActive = false
        wallGraceActive = false
        wallGraceTimer.stop()
        invincibilityTimer.stop()
        saveGameStatistics()
        if (navigationWindow)
            navigationWindow.musicScene = "menu"
        playSound(endSound)
        vibrate(100, 0.8)
    }

    function saveGameStatistics() {
        if (statisticsSavedForGame)
            return
        statisticsSavedForGame = true
        if (score > appSettings.highScore)
            appSettings.highScore = score
        if (score > appSettings.bestSingleScore)
            appSettings.bestSingleScore = score
        if (survivalSeconds > appSettings.longestSurvivalSeconds)
            appSettings.longestSurvivalSeconds = survivalSeconds
        appSettings.totalPlayTimeSeconds += survivalSeconds
        saveMapRecord()
        saveTopScore()
        updateAchievements()
    }

    function togglePause() {
        if (gameState === "playing") {
            playing = false
            gameState = "paused"
        } else if (gameState === "paused") {
            gameState = "playing"
            playing = true
        }
        forceActiveFocus()
    }

    onLandscapeLayoutChanged: {
        if (gameState !== "playing" && gameState !== "paused")
            updateBoardForOrientation()
    }

    function playSound(effect) {
        if (appSettings.soundEnabled)
            effect.play()
    }

    function vibrate(duration, strength) {
        if (appSettings.vibrationEnabled) {
            haptics.duration = duration
            haptics.intensity = strength
            haptics.start()
        }
    }

    function advance() {
        var head = snake[0]
        var x = head % columns
        var y = Math.floor(head / columns)
        if (direction === 0)
            ++x
        else if (direction === 1)
            ++y
        else if (direction === 2)
            --x
        else
            --y

        if (appSettings.mapStyle === "wrap") {
            x = (x + columns) % columns
            y = (y + rows) % rows
        } else if (x < 0 || x >= columns || y < 0 || y >= rows) {
            if (invincibleActive) {
                direction = (direction + 1) % 4
                return
            }
            if (!beginWallGrace())
                endGame("over")
            return
        }

        var nextCell = y * columns + x
        var eating = nextCell === food
        var collectingPowerUp = nextCell === powerUpCell
        if (isWallCell(nextCell)) {
            if (invincibleActive) {
                direction = (direction + 1) % 4
            } else if (!beginWallGrace()) {
                endGame("over")
            }
            return
        }
        for (var i = 0; i < snake.length; ++i) {
            if (snake[i] === nextCell && (eating || i < snake.length - 1)) {
                if (invincibleActive) {
                    direction = (direction + 1) % 4
                } else if (!beginWallGrace()) {
                    endGame("over")
                }
                return
            }
        }

        var nextSnake = [nextCell].concat(snake)
        if (!eating)
            nextSnake.pop()
        snake = nextSnake

        if (eating) {
            score += 10
            appSettings.foodEaten += 1
            lastPowerUpLabel = text("Apple: +10 and grows", "Omena: +10 ja kasvattaa")
            lastPowerUpTimer.restart()
            playSound(eatSound)
            vibrate(40, 0.55)
            food = placeFood()
            if (food < 0)
                endGame("won")
        }
        if (collectingPowerUp) {
            if (powerUpType === "banana") {
                score += 25
                lastPowerUpLabel = text("Banana: +25 points!", "Banaani: +25 pistettä!")
            } else if (powerUpType === "star") {
                invincibleActive = true
                invincibilityTimer.restart()
                lastPowerUpLabel = text("Bright star: invincible for 7 seconds!",
                                        "Kirkas tähti: kuolematon 7 sekunnin ajan!")
            } else {
                treeShieldActive = true
                lastPowerUpLabel = text("Tree: one collision escape ready!",
                                        "Puu: yksi törmäysväistö valmiina!")
            }
            lastPowerUpTimer.restart()
            powerUpCell = -1
            powerUpType = ""
            playSound(powerUpSound)
        }
        wallGraceActive = false
        wallGraceUsed = false
        if (score > appSettings.highScore)
            appSettings.highScore = score
        saveMapRecord()
        updateAchievements()
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height
        flickableDirection: Flickable.VerticalFlick
        clip: true

        Column {
            id: content
            width: page.width
            spacing: Theme.paddingSmall

            Row {
                width: parent.width
                spacing: Theme.paddingSmall

                PageHeader {
                    width: parent.width - musicToggle.width - pauseToggle.width
                        - restartToggle.width - 3 * parent.spacing
                    visible: !page.appSettings.fullScreenMode
                    title: page.text("Snake", "Matopeli")
                }

                Button {
                    id: musicToggle
                    width: 76
                    anchors.verticalCenter: parent.verticalCenter
                    text: page.appSettings.musicEnabled
                        ? page.text("♪ On", "♪ Päällä")
                        : page.text("♪ Off", "♪ Pois")
                    Accessible.name: page.appSettings.musicEnabled
                        ? page.text("Turn music off", "Sammuta musiikki")
                        : page.text("Turn music on", "Käynnistä musiikki")
                    onClicked: page.appSettings.musicEnabled = !page.appSettings.musicEnabled
                }

                Button {
                    id: pauseToggle
                    width: visible ? 52 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    visible: page.gameState === "playing" || page.gameState === "paused"
                    text: page.gameState === "paused" ? "▶" : "Ⅱ"
                    Accessible.name: page.gameState === "paused"
                        ? page.text("Resume game", "Jatka peliä")
                        : page.text("Pause game", "Keskeytä peli")
                    onClicked: page.togglePause()
                }

                Button {
                    id: restartToggle
                    width: visible ? 52 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    visible: page.gameState === "playing" || page.gameState === "paused"
                    text: "↻"
                    Accessible.name: page.text("Restart game", "Aloita peli alusta")
                    onClicked: page.confirmRestart()
                }
            }

            Row {
                width: parent.width
                spacing: Theme.paddingLarge

                Label {
                    width: (parent.width - parent.spacing) / 2
                    horizontalAlignment: Text.AlignRight
                    text: page.text("Score: %1", "Pisteet: %1").arg(page.score)
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeLarge
                }

                Label {
                    width: (parent.width - parent.spacing) / 2
                    text: page.text("Map best: %1", "Kartan ennätys: %1")
                          .arg(page.appSettings[page.mapRecordSetting()])
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeSmall
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: page.text("Time: %1", "Aika: %1").arg(page.formatClock(page.survivalSeconds))
                color: Theme.primaryColor
                font.pixelSize: Theme.fontSizeMedium
            }

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                visible: page.powerUpLabel().length > 0
                text: page.powerUpLabel()
                color: page.wallGraceActive || page.invincibleActive || page.treeShieldActive
                    ? "#ffcc33" : Theme.highlightColor
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
            }

            Loader {
                id: portraitBoard
                width: content.width
                height: width * page.rows / page.columns
                anchors.horizontalCenter: parent.horizontalCenter
                active: !page.landscapeLayout
                sourceComponent: boardSurfaceComponent
            }

            Component {
                id: boardSurfaceComponent

                Item {
                id: board
                anchors.fill: parent

                Rectangle {
                    anchors.fill: parent
                    color: Theme.rgba(page.appSettings.colorTheme === "custom"
                                      ? page.appSettings.customSnakeColor
                                      : Theme.primaryColor, 0.06)
                    border.color: page.appSettings.colorTheme === "neon"
                        ? "#00a8ff" : page.appSettings.colorTheme === "custom"
                          ? page.appSettings.customSnakeColor : Theme.secondaryColor
                    border.width: 1
                }

                Grid {
                    anchors.fill: parent
                    columns: page.columns
                    rows: page.rows

                    Repeater {
                        model: page.cellCount

                        Rectangle {
                            width: board.width / page.columns
                            height: board.height / page.rows
                            color: page.cellColor(index)
                            border.width: 1
                            border.color: page.appSettings.colorTheme === "neon"
                                ? Theme.rgba("#00a8ff", 0.22)
                                : page.appSettings.colorTheme === "custom"
                                  ? Theme.rgba(page.appSettings.customSnakeColor, 0.25)
                                  : Theme.rgba(Theme.highlightColor, 0.26)

                        }
                    }
                }

                Loader {
                    id: foodSpriteLoader
                    property string kind: "apple"
                    active: page.food >= 0
                    x: page.food >= 0 ? (page.food % page.columns) * width : 0
                    y: page.food >= 0 ? Math.floor(page.food / page.columns) * height : 0
                    width: board.width / page.columns
                    height: board.height / page.rows
                    sourceComponent: pixelSprite
                    onLoaded: item.kind = kind
                    onKindChanged: if (item) item.kind = kind
                }

                Loader {
                    id: powerUpSpriteLoader
                    property string kind: page.powerUpType
                    active: page.powerUpCell >= 0
                    x: page.powerUpCell >= 0 ? (page.powerUpCell % page.columns) * width : 0
                    y: page.powerUpCell >= 0 ? Math.floor(page.powerUpCell / page.columns) * height : 0
                    width: board.width / page.columns
                    height: board.height / page.rows
                    sourceComponent: pixelSprite
                    onLoaded: item.kind = kind
                    onKindChanged: if (item) item.kind = kind
                }

                MouseArea {
                    anchors.fill: parent
                    preventStealing: true
                    property real startX: 0
                    property real startY: 0

                    onPressed: {
                        startX = mouse.x
                        startY = mouse.y
                    }
                    onReleased: {
                        var dx = mouse.x - startX
                        var dy = mouse.y - startY
                        if (Math.max(Math.abs(dx), Math.abs(dy)) < 32) {
                            if (!page.appSettings.tapSteeringEnabled)
                                return

                            if (page.snake.length === 0)
                                return
                            var targetX = Math.floor(mouse.x / board.width * page.columns)
                            var targetY = Math.floor(mouse.y / board.height * page.rows)
                            var headX = page.snake[0] % page.columns
                            var headY = Math.floor(page.snake[0] / page.columns)
                            var targetDx = targetX - headX
                            var targetDy = targetY - headY
                            if (page.appSettings.mapStyle === "wrap") {
                                if (Math.abs(targetDx) > page.columns / 2)
                                    targetDx += targetDx > 0 ? -page.columns : page.columns
                                if (Math.abs(targetDy) > page.rows / 2)
                                    targetDy += targetDy > 0 ? -page.rows : page.rows
                            }
                            if (Math.abs(targetDx) >= Math.abs(targetDy) && targetDx !== 0)
                                page.requestDirection(targetDx > 0 ? 0 : 2)
                            else if (targetDy !== 0)
                                page.requestDirection(targetDy > 0 ? 1 : 3)
                            return
                        }
                        if (Math.abs(dx) > Math.abs(dy))
                            page.requestDirection(dx > 0 ? 0 : 2)
                        else
                            page.requestDirection(dy > 0 ? 1 : 3)
                    }
                }
            }
            }

            Loader {
                id: portraitSteeringControls
                width: parent.width
                height: item ? item.height : 0
                active: !page.landscapeLayout
                sourceComponent: steeringControlsComponent
            }

            Component {
                id: steeringControlsComponent

                Row {
                id: steeringControls
                width: parent.width
                height: directionPad.height
                spacing: 4
                property real joystickRatio: 0.42

                Item {
                    id: joystickArea
                    width: (parent.width - parent.spacing) * parent.joystickRatio
                    height: directionPad.height
                    property real stickRadius: Math.min(82, width / 2 - 8, height / 2 - 8)
                    property real knobOffsetX: 0
                    property real knobOffsetY: 0

                    function resetStick() {
                        knobOffsetX = 0
                        knobOffsetY = 0
                    }

                    function steerAt(x, y) {
                        var dx = x - width / 2
                        var dy = y - height / 2
                        var distance = Math.sqrt(dx * dx + dy * dy)
                        var radius = Math.max(0, stickRadius - knob.width / 2)
                        if (distance > radius && distance > 0) {
                            dx = dx * radius / distance
                            dy = dy * radius / distance
                            distance = radius
                        }

                        knobOffsetX = dx
                        knobOffsetY = dy
                        if (distance < Math.max(18, stickRadius * 0.28))
                            return

                        page.requestDirection(Math.abs(dx) >= Math.abs(dy)
                                              ? (dx > 0 ? 0 : 2)
                                              : (dy > 0 ? 1 : 3))
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: joystickArea.stickRadius * 2
                        height: width
                        radius: width / 2
                        color: Theme.rgba(Theme.highlightColor, joystickMouseArea.pressed ? 0.22 : 0.12)
                        border.color: Theme.rgba(Theme.highlightColor, 0.55)
                        border.width: 2
                    }

                    Label {
                        anchors.centerIn: parent
                        text: "·"
                        color: Theme.rgba(Theme.highlightColor, 0.6)
                        font.pixelSize: 42
                    }

                    Rectangle {
                        id: knob
                        x: parent.width / 2 + joystickArea.knobOffsetX - width / 2
                        y: parent.height / 2 + joystickArea.knobOffsetY - height / 2
                        width: Math.max(40, joystickArea.stickRadius * 0.78)
                        height: width
                        radius: width / 2
                        color: Theme.rgba(Theme.highlightColor, 0.48)
                        border.color: Theme.highlightColor
                        border.width: 2
                    }

                    MouseArea {
                        id: joystickMouseArea
                        anchors.fill: parent
                        enabled: page.playing
                        preventStealing: true
                        Accessible.name: page.text("Virtual joystick", "Virtuaaliohjain")
                        onPressed: joystickArea.steerAt(mouse.x, mouse.y)
                        onPositionChanged: {
                            if (pressed)
                                joystickArea.steerAt(mouse.x, mouse.y)
                        }
                        onReleased: joystickArea.resetStick()
                        onCanceled: joystickArea.resetStick()
                    }
                }

                Grid {
                    id: directionPad
                    width: parent.width - parent.spacing - joystickArea.width
                    columns: 3
                    spacing: 4
                    property real buttonSize: Math.min(88, (width - 2 * spacing) / 3)
                    height: 3 * buttonSize + 2 * spacing

                    Repeater {
                        model: ["", "↑", "", "←", "", "→", "", "↓", ""]

                        delegate: Rectangle {
                            property bool isDirection: modelData !== ""
                            width: directionPad.buttonSize
                            height: directionPad.buttonSize
                            radius: Theme.paddingSmall
                            color: isDirection
                                ? Theme.rgba(Theme.highlightColor, arrowMouseArea.pressed ? 0.32 : 0.17)
                                : "transparent"
                            border.color: Theme.rgba(Theme.highlightColor, 0.5)
                            border.width: isDirection ? 1 : 0

                            Label {
                                anchors.centerIn: parent
                                text: modelData
                                color: Theme.highlightColor
                                font.pixelSize: 54
                                visible: parent.isDirection
                            }

                            MouseArea {
                                id: arrowMouseArea
                                anchors.fill: parent
                                enabled: parent.isDirection
                                Accessible.name: modelData === "↑" ? page.text("Up", "Ylös")
                                    : modelData === "←" ? page.text("Left", "Vasen")
                                    : modelData === "→" ? page.text("Right", "Oikea")
                                    : page.text("Down", "Alas")
                                onClicked: {
                                    if (modelData === "↑")
                                        page.requestDirection(3)
                                    else if (modelData === "←")
                                        page.requestDirection(2)
                                    else if (modelData === "→")
                                        page.requestDirection(0)
                                    else if (modelData === "↓")
                                        page.requestDirection(1)
                                }
                            }
                        }
                    }
                }
            }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: page.gameState !== "playing" && page.gameState !== "paused"
                text: page.gameState === "ready" ? page.text("Start game", "Aloita peli")
                    : page.text("Play again", "Pelaa uudelleen")
                onClicked: page.startGame()
            }

        }

        Row {
            id: landscapeContent
            width: page.width
            height: page.height
            spacing: Theme.paddingSmall
            visible: page.landscapeLayout

            Loader {
                id: landscapeBoard
                width: Math.min(parent.width - landscapePanel.width - parent.spacing,
                                page.height * page.columns / page.rows)
                height: width * page.rows / page.columns
                anchors.verticalCenter: parent.verticalCenter
                active: page.landscapeLayout
                sourceComponent: boardSurfaceComponent
            }

            SilicaFlickable {
                id: landscapePanel
                width: Math.min(page.width * 0.5, Math.max(240, page.height * 0.82))
                height: parent.height
                contentHeight: landscapePanelContent.height
                flickableDirection: Flickable.VerticalFlick
                clip: true

                Column {
                    id: landscapePanelContent
                    width: parent.width
                    spacing: 4

                    Row {
                        width: parent.width
                        spacing: 4

                        Label {
                            width: parent.width - landscapeMusicToggle.width
                                - landscapePauseToggle.width - landscapeRestartToggle.width
                                - 3 * parent.spacing
                            anchors.verticalCenter: parent.verticalCenter
                            text: page.text("Snake", "Matopeli")
                            color: Theme.highlightColor
                            font.pixelSize: Theme.fontSizeLarge
                        }

                        Button {
                            id: landscapeMusicToggle
                            width: 76
                            text: page.appSettings.musicEnabled
                                ? page.text("♪ On", "♪ Päällä")
                                : page.text("♪ Off", "♪ Pois")
                            Accessible.name: page.appSettings.musicEnabled
                                ? page.text("Turn music off", "Sammuta musiikki")
                                : page.text("Turn music on", "Käynnistä musiikki")
                            onClicked: page.appSettings.musicEnabled = !page.appSettings.musicEnabled
                        }

                        Button {
                            id: landscapePauseToggle
                            width: visible ? 52 : 0
                            visible: page.gameState === "playing" || page.gameState === "paused"
                            text: page.gameState === "paused" ? "▶" : "Ⅱ"
                            Accessible.name: page.gameState === "paused"
                                ? page.text("Resume game", "Jatka peliä")
                                : page.text("Pause game", "Keskeytä peli")
                            onClicked: page.togglePause()
                        }

                        Button {
                            id: landscapeRestartToggle
                            width: visible ? 52 : 0
                            visible: page.gameState === "playing" || page.gameState === "paused"
                            text: "↻"
                            Accessible.name: page.text("Restart game", "Aloita peli alusta")
                            onClicked: page.confirmRestart()
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.paddingSmall

                        Label {
                            width: (parent.width - parent.spacing) / 2
                            horizontalAlignment: Text.AlignRight
                            text: page.text("Score: %1", "Pisteet: %1").arg(page.score)
                            color: Theme.highlightColor
                        }

                        Label {
                            width: (parent.width - parent.spacing) / 2
                            text: page.text("Best: %1", "Ennätys: %1")
                                .arg(page.appSettings[page.mapRecordSetting()])
                            color: Theme.secondaryColor
                        }
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: page.text("Time: %1", "Aika: %1").arg(page.formatClock(page.survivalSeconds))
                        color: Theme.primaryColor
                    }

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: page.powerUpLabel().length > 0
                        text: page.powerUpLabel()
                        color: page.wallGraceActive || page.invincibleActive || page.treeShieldActive
                            ? "#ffcc33" : Theme.highlightColor
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.Wrap
                    }

                    Loader {
                        id: landscapeSteeringControls
                        width: parent.width
                        height: item ? item.height : 0
                        active: page.landscapeLayout
                        sourceComponent: steeringControlsComponent
                    }

                    Button {
                        width: parent.width
                        visible: page.gameState !== "playing" && page.gameState !== "paused"
                        text: page.gameState === "ready" ? page.text("Start game", "Aloita peli")
                            : page.text("Play again", "Pelaa uudelleen")
                        onClicked: page.startGame()
                    }

                }
            }
        }
    }

    Component {
        id: pixelSprite

        Item {
            id: sprite
            property string kind: "apple"
            property var bitmap: kind === "apple"
                  ? ["00g0000", "0011000", "0111110", "1111111", "1111111", "1111111", "0111110"]
                : kind === "banana"
                  ? ["000g000", "00g1g00", "0011100", "011d110", "110d110", "011d100", "0011000"]
                  : kind === "star"
                    ? ["0001000", "1001001", "0101010", "0011100", "1111111", "0011100", "0110110"]
                      : ["000t000", "00ggg00", "0ggggg0", "ggggggg", "000t000", "000t000", "000t000"]
            property color primaryPixel: kind === "apple" ? "#ff4558"
                : kind === "banana" ? "#ffd447"
                : kind === "star" ? "#fff45c" : "#38bd62"

            Grid {
                anchors.fill: parent
                columns: 7

                Repeater {
                    model: 49

                    Rectangle {
                        property string pixel: sprite.bitmap[Math.floor(index / 7)].charAt(index % 7)
                        width: sprite.width / 7
                        height: sprite.height / 7
                        color: pixel === "1" ? sprite.primaryPixel
                            : pixel === "d" ? "#d49a17"
                            : pixel === "g" ? "#38bd62"
                            : pixel === "t" ? "#80552b"
                            : "transparent"
                    }
                }
            }
        }
    }

    Component {
        id: restartDialogComponent

        Dialog {
            canAccept: true

            DialogHeader {
                title: page.text("Restart this game?", "Aloitetaanko peli uudelleen?")
                acceptText: page.text("Restart", "Aloita uudelleen")
                cancelText: page.text("Cancel", "Peruuta")
            }

            onAccepted: page.startGame()
        }
    }

    Item {
        id: victoryOverlay
        anchors.fill: parent
        z: 20
        visible: page.gameState === "won"

        Rectangle {
            anchors.fill: parent
            color: Theme.rgba("#061225", 0.78)
        }

        Repeater {
            model: 36

            Rectangle {
                id: spark
                property int sparkIndex: index
                property real originX: page.width * (sparkIndex < 18 ? 0.28 : 0.72)
                property real originY: page.height * 0.4
                property real angle: (sparkIndex % 18) * 20 * Math.PI / 180
                width: 7
                height: 7
                x: originX
                y: originY
                color: ["#ff5252", "#ffd740", "#40e0d0", "#ffffff", "#ff8a00"][sparkIndex % 5]

                SequentialAnimation {
                    running: page.gameState === "won"
                    loops: Animation.Infinite

                    ParallelAnimation {
                        NumberAnimation {
                            target: spark
                            property: "x"
                            to: spark.originX + Math.cos(spark.angle) * (80 + (spark.sparkIndex % 6) * 14)
                            duration: 1000
                        }
                        NumberAnimation {
                            target: spark
                            property: "y"
                            to: spark.originY + Math.sin(spark.angle) * (80 + (spark.sparkIndex % 6) * 14)
                            duration: 1000
                        }
                        NumberAnimation {
                            target: spark
                            property: "opacity"
                            from: 1
                            to: 0
                            duration: 1000
                        }
                    }

                    PropertyAction { target: spark; property: "x"; value: spark.originX }
                    PropertyAction { target: spark; property: "y"; value: spark.originY }
                    PropertyAction { target: spark; property: "opacity"; value: 1 }
                    PauseAnimation { duration: (spark.sparkIndex % 4) * 180 }
                }
            }
        }

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: Theme.paddingMedium

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: page.text("YOU WIN!", "VOITIT!")
                color: "#ffe66d"
                font.pixelSize: Theme.fontSizeHuge
            }

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: page.text("Perfect board! Score: %1", "Täydellinen pelilauta! Pisteet: %1")
                      .arg(page.score)
                color: Theme.primaryColor
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Play again", "Pelaa uudelleen")
                onClicked: page.startGame()
            }
        }
    }

    Timer {
        interval: Math.max(70, Math.round(page.appSettings.tickInterval
                                          * (page.appSettings.difficulty === "easy" ? 1.35
                                             : page.appSettings.difficulty === "hard" ? 0.75 : 1)))
        repeat: true
        running: page.playing && !page.wallGraceActive
        onTriggered: page.advance()
    }

    Timer {
        interval: 12000
        repeat: false
        running: page.playing && page.powerUpCell < 0
        onTriggered: {
            page.powerUpCell = page.emptyCell()
            var types = ["banana", "star", "tree"]
            page.powerUpType = types[Math.floor(Math.random() * types.length)]
        }
    }

    Timer {
        interval: 7000
        repeat: false
        running: page.powerUpCell >= 0
        onTriggered: page.powerUpCell = -1
    }

    Timer {
        id: invincibilityTimer
        interval: 7000
        repeat: false
        onTriggered: page.invincibleActive = false
    }

    Timer {
        id: lastPowerUpTimer
        interval: 1800
        repeat: false
        onTriggered: page.lastPowerUpLabel = ""
    }

    Timer {
        id: wallGraceTimer
        interval: 1000
        repeat: false
        onTriggered: {
            page.wallGraceActive = false
            if (page.playing)
                page.advance()
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: page.playing
        onTriggered: {
            page.survivalSeconds += 1
            page.updateAchievements()
        }
    }

    SoundEffect {
        id: startSound
        source: Qt.resolvedUrl("../sounds/start.wav")
        volume: page.appSettings.soundVolume
    }

    SoundEffect {
        id: eatSound
        source: Qt.resolvedUrl("../sounds/eat.wav")
        volume: page.appSettings.soundVolume
    }

    SoundEffect {
        id: endSound
        source: Qt.resolvedUrl("../sounds/end.wav")
        volume: page.appSettings.soundVolume
    }

    SoundEffect {
        id: powerUpSound
        source: Qt.resolvedUrl("../sounds/powerup.wav")
        volume: page.appSettings.soundVolume
    }

    HapticsEffect {
        id: haptics
        intensity: 0.5
        duration: 40
    }

    Component.onCompleted: {
        loadCustomWalls()
        forceActiveFocus()
    }

    Connections {
        target: page.appSettings
        onValueChanged: {
            if (key === "customMapWalls")
                page.loadCustomWalls()
        }
    }

    Component.onDestruction: {
        if (gameState === "playing" || gameState === "paused") {
            saveGameStatistics()
            if (navigationWindow)
                navigationWindow.musicScene = "menu"
        }
    }
}
