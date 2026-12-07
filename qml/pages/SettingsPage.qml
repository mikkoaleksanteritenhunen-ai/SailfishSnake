import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    property var appSettings
    property var navigationWindow

    function text(english, finnish) {
        return appSettings.language === "fi" ? finnish : english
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
                title: page.text("Settings", "Asetukset")
            }

            TextSwitch {
                text: page.text("Sound effects", "Äänitehosteet")
                description: page.text("Play sounds when the game starts, food is eaten and the game ends",
                                       "Soita äänet pelin alussa, ruoan syömisessä ja pelin päättyessä")
                checked: page.appSettings.soundEnabled
                onCheckedChanged: page.appSettings.soundEnabled = checked
            }

            TextSwitch {
                text: page.text("Background music", "Taustamusiikki")
                description: page.text("Play a quiet ambient loop", "Soita rauhallista taustamusiikkia")
                checked: page.appSettings.musicEnabled
                onCheckedChanged: page.appSettings.musicEnabled = checked
            }

            ComboBox {
                label: page.text("Menu music", "Valikkomusiikki")
                currentIndex: ["menu", "chiptune1", "chiptune2", "chiptune3"]
                    .indexOf(page.appSettings.menuMusicTrack)
                enabled: page.appSettings.musicEnabled
                menu: ContextMenu {
                    MenuItem { text: page.text("Original", "Alkuperäinen") }
                    MenuItem { text: page.text("Pixel march", "Pikselimarssi") }
                    MenuItem { text: page.text("Star circuit", "Tähtirata") }
                    MenuItem { text: page.text("Bit garden", "Bittipuutarha") }
                }
                onCurrentIndexChanged: {
                    var tracks = ["menu", "chiptune1", "chiptune2", "chiptune3"]
                    if (currentIndex >= 0 && currentIndex < tracks.length)
                        page.appSettings.menuMusicTrack = tracks[currentIndex]
                }
            }

            ComboBox {
                label: page.text("Game music", "Pelimusiikki")
                currentIndex: ["game", "chiptune1", "chiptune2", "chiptune3"]
                    .indexOf(page.appSettings.gameMusicTrack)
                enabled: page.appSettings.musicEnabled
                menu: ContextMenu {
                    MenuItem { text: page.text("Original", "Alkuperäinen") }
                    MenuItem { text: page.text("Pixel march", "Pikselimarssi") }
                    MenuItem { text: page.text("Star circuit", "Tähtirata") }
                    MenuItem { text: page.text("Bit garden", "Bittipuutarha") }
                }
                onCurrentIndexChanged: {
                    var tracks = ["game", "chiptune1", "chiptune2", "chiptune3"]
                    if (currentIndex >= 0 && currentIndex < tracks.length)
                        page.appSettings.gameMusicTrack = tracks[currentIndex]
                }
            }

            TextSwitch {
                text: page.text("Vibration", "Värinä")
                description: page.text("Vibrate when food is eaten or the game ends",
                                       "Värinä ruoan syömisessä ja pelin päättyessä")
                checked: page.appSettings.vibrationEnabled
                onCheckedChanged: page.appSettings.vibrationEnabled = checked
            }

            TextSwitch {
                text: page.text("Tap board to steer", "Ohjaa napauttamalla pelilautaa")
                description: page.text("Optional: turn off to prevent accidental turns while touching the board",
                                       "Valinnainen: poista käytöstä, jos pelilaudan kosketukset aiheuttavat virhekäännöksiä")
                checked: page.appSettings.tapSteeringEnabled
                onCheckedChanged: page.appSettings.tapSteeringEnabled = checked
            }

            TextSwitch {
                text: page.text("Fullscreen board", "Koko näytön pelilauta")
                description: page.text("Enlarge the board; the stick, arrows and pause button remain available",
                                       "Suurenna pelilautaa; ohjain, nuolet ja taukopainike pysyvät käytettävissä")
                checked: page.appSettings.fullScreenMode
                onCheckedChanged: page.appSettings.fullScreenMode = checked
            }

            TextSwitch {
                text: page.text("Wall warning", "Seinävaroitus")
                description: page.text("Pause briefly when a collision is imminent",
                                       "Pysäytä peli hetkeksi, kun törmäys on lähellä")
                checked: page.appSettings.wallWarningEnabled
                onCheckedChanged: page.appSettings.wallWarningEnabled = checked
            }

            ComboBox {
                label: page.text("Warning time", "Varoitusaika")
                currentIndex: page.appSettings.wallWarningSeconds === 2 ? 1 : 0
                enabled: page.appSettings.wallWarningEnabled
                menu: ContextMenu {
                    MenuItem { text: page.text("1 second", "1 sekunti") }
                    MenuItem { text: page.text("2 seconds", "2 sekuntia") }
                }
                onCurrentIndexChanged: {
                    if (currentIndex >= 0)
                        page.appSettings.wallWarningSeconds = currentIndex === 1 ? 2 : 1
                }
            }

            Slider {
                width: parent.width
                label: page.text("Sound volume", "Äänenvoimakkuus")
                minimumValue: 0
                maximumValue: 100
                stepSize: 5
                value: page.appSettings.soundVolume * 100
                valueText: Math.round(value) + "%"
                enabled: page.appSettings.soundEnabled
                onValueChanged: page.appSettings.soundVolume = value / 100
            }

            Slider {
                width: parent.width
                label: page.text("Game speed", "Pelin nopeus")
                minimumValue: 100
                maximumValue: 250
                stepSize: 25
                value: page.appSettings.tickInterval
                valueText: value <= 125 ? page.text("Fast", "Nopea")
                    : value >= 225 ? page.text("Slow", "Hidas") : page.text("Normal", "Normaali")
                onValueChanged: page.appSettings.tickInterval = Math.round(value)
            }

            ComboBox {
                label: page.text("Difficulty", "Vaikeustaso")
                currentIndex: ["easy", "normal", "hard"].indexOf(page.appSettings.difficulty)
                menu: ContextMenu {
                    MenuItem { text: page.text("Easy", "Helppo") }
                    MenuItem { text: page.text("Normal", "Normaali") }
                    MenuItem { text: page.text("Hard", "Vaikea") }
                }
                onCurrentIndexChanged: {
                    var levels = ["easy", "normal", "hard"]
                    if (currentIndex >= 0 && currentIndex < levels.length)
                        page.appSettings.difficulty = levels[currentIndex]
                }
            }

            ComboBox {
                label: page.text("Language", "Kieli")
                currentIndex: page.appSettings.language === "fi" ? 1 : 0
                menu: ContextMenu {
                    MenuItem { text: "English" }
                    MenuItem { text: "Suomi" }
                }
                onCurrentIndexChanged: page.appSettings.language = currentIndex === 1 ? "fi" : "en"
            }

            ComboBox {
                label: page.text("Color theme", "Väriteema")
                currentIndex: ["classic", "neon", "ocean", "sunset", "forest", "custom"]
                    .indexOf(page.appSettings.colorTheme)
                menu: ContextMenu {
                    MenuItem { text: page.text("Classic", "Klassinen") }
                    MenuItem { text: "Neon" }
                    MenuItem { text: page.text("Ocean", "Valtameri") }
                    MenuItem { text: page.text("Sunset", "Auringonlasku") }
                    MenuItem { text: page.text("Forest", "Metsä") }
                    MenuItem { text: page.text("Custom color", "Oma väri") }
                }
                onCurrentIndexChanged: {
                    var themes = ["classic", "neon", "ocean", "sunset", "forest", "custom"]
                    if (currentIndex >= 0 && currentIndex < themes.length)
                        page.appSettings.colorTheme = themes[currentIndex]
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: page.appSettings.colorTheme === "custom"
                text: page.text("Choose snake color", "Valitse madon väri")
                onClicked: page.navigationWindow.pageStack.push(colorPickerComponent)
            }

            ComboBox {
                label: page.text("Map", "Kartta")
                currentIndex: ["walls", "wrap", "maze", "custom"].indexOf(page.appSettings.mapStyle)
                menu: ContextMenu {
                    MenuItem { text: page.text("Classic walls", "Perinteiset seinät") }
                    MenuItem { text: page.text("Wrap around", "Reunasta toiselle puolelle") }
                    MenuItem { text: page.text("Maze", "Labyrintti") }
                    MenuItem { text: page.text("Custom map", "Oma kartta") }
                }
                onCurrentIndexChanged: {
                    var maps = ["walls", "wrap", "maze", "custom"]
                    if (currentIndex >= 0 && currentIndex < maps.length)
                        page.appSettings.mapStyle = maps[currentIndex]
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: page.appSettings.mapStyle === "custom"
                text: page.text("Edit custom map", "Muokkaa omaa karttaa")
                onClicked: page.navigationWindow.pageStack.push(
                    Qt.resolvedUrl("MapEditorPage.qml"), {
                        "appSettings": page.appSettings,
                        "navigationWindow": page.navigationWindow
                    })
            }

            Label {
                width: parent.width - 2 * Theme.horizontalPageMargin
                x: Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                text: page.text("Choose a slower speed for an easier game.",
                                "Valitse hitaampi nopeus helpompaan peliin.")
                color: Theme.secondaryColor
            }
        }

        Component {
            id: colorPickerComponent

            ColorPickerDialog {
                color: page.appSettings.customSnakeColor
                onAccepted: page.appSettings.customSnakeColor = color.toString()
            }
        }
    }
}
