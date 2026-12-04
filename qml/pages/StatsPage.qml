import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page

    property var appSettings
    property var navigationWindow

    function text(english, finnish) {
        return appSettings.language === "fi" ? finnish : english
    }

    function formatTime(seconds) {
        var minutes = Math.floor(seconds / 60)
        var remainingSeconds = seconds % 60
        return minutes + ":" + (remainingSeconds < 10 ? "0" : "") + remainingSeconds
    }

    function formatDate(value) {
        return value ? value.substring(0, 10) : text("Date not recorded", "Päivää ei tallennettu")
    }

    function topScores(value) {
        var scores
        try {
            scores = JSON.parse(value || "[]")
        } catch (error) {
            scores = []
        }
        if (!scores.length)
            return text("No scores yet", "Ei vielä tuloksia")
        var lines = []
        for (var i = 0; i < scores.length; ++i)
            lines.push((i + 1) + ". " + scores[i].score + "  " + scores[i].date)
        return lines.join("\n")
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
                title: page.text("Statistics & awards", "Tilastot ja palkinnot")
            }

            SectionHeader {
                text: page.text("Statistics", "Tilastot")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: page.text("High score: %1\nBest single game: %2\nGames played: %3\nFood eaten: %4\nLongest survival: %5\nTotal play time: %6",
                                "Ennätyspisteet: %1\nParas pelikierros: %2\nPelejä pelattu: %3\nRuokia syöty: %4\nPisin selviytyminen: %5\nPelattu yhteensä: %6")
                      .arg(page.appSettings.highScore)
                      .arg(page.appSettings.bestSingleScore)
                      .arg(page.appSettings.gamesPlayed)
                      .arg(page.appSettings.foodEaten)
                      .arg(page.formatTime(page.appSettings.longestSurvivalSeconds))
                      .arg(page.formatTime(page.appSettings.totalPlayTimeSeconds))
                color: Theme.primaryColor
                wrapMode: Text.Wrap
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: page.text("Map records — walls: %1, wrap: %2, maze: %3, custom: %4",
                                "Karttaennätykset — seinät: %1, kierto: %2, labyrintti: %3, oma: %4")
                      .arg(page.appSettings.highScoreWalls)
                      .arg(page.appSettings.highScoreWrap)
                      .arg(page.appSettings.highScoreMaze)
                      .arg(page.appSettings.highScoreCustom)
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }

            SectionHeader {
                text: page.text("Top 10 by map", "Karttojen top 10")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                text: page.text("Walls\n%1\n\nWrap-around\n%2\n\nMaze\n%3\n\nCustom\n%4",
                                "Seinät\n%1\n\nReunasta reunaan\n%2\n\nLabyrintti\n%3\n\nOma kartta\n%4")
                      .arg(page.topScores(page.appSettings.topScoresWalls))
                      .arg(page.topScores(page.appSettings.topScoresWrap))
                      .arg(page.topScores(page.appSettings.topScoresMaze))
                      .arg(page.topScores(page.appSettings.topScoresCustom))
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }

            SectionHeader {
                text: page.text("Achievements", "Palkinnot")
            }

            Repeater {
                model: [
                    {
                        title: page.text("First bite", "Ensipuraisu"),
                        description: page.text("Eat your first piece of food.", "Syö ensimmäinen ruoka."),
                        unlocked: page.appSettings.foodEaten >= 1,
                        earnedAt: page.appSettings.achievementFirstBiteAt
                    },
                    {
                        title: page.text("Snake master", "Matomestari"),
                        description: page.text("Score 100 points in one game.", "Saa 100 pistettä yhdellä pelikerralla."),
                        unlocked: page.appSettings.bestSingleScore >= 100,
                        earnedAt: page.appSettings.achievementMasterAt
                    },
                    {
                        title: page.text("Survivor", "Selviytyjä"),
                        description: page.text("Stay alive for two minutes in one game.", "Selviä hengissä kaksi minuuttia yhdellä pelikerralla."),
                        unlocked: page.appSettings.longestSurvivalSeconds >= 120,
                        earnedAt: page.appSettings.achievementSurvivorAt
                    },
                    {
                        title: page.text("Dedicated player", "Sitkeä pelaaja"),
                        description: page.text("Play ten games.", "Pelaa kymmenen peliä."),
                        unlocked: page.appSettings.gamesPlayed >= 10,
                        earnedAt: page.appSettings.achievementDedicatedAt
                    },
                    {
                        title: page.text("Hungry snake", "Nälkäinen mato"),
                        description: page.text("Eat 50 pieces of food in total.", "Syö yhteensä 50 ruokaa."),
                        unlocked: page.appSettings.foodEaten >= 50,
                        earnedAt: page.appSettings.achievementHungryAt
                    },
                    {
                        title: page.text("Long noodle", "Pitkä luikero"),
                        description: page.text("Grow to 50 segments in one game.", "Kasva 50 palan pituiseksi yhdellä pelikerralla."),
                        unlocked: page.appSettings.achievementLongSnakeAt !== "",
                        earnedAt: page.appSettings.achievementLongSnakeAt
                    },
                    {
                        title: page.text("Getting longer", "Kasvava mato"),
                        description: page.text("Grow to 25 segments in one game.", "Kasva 25 palan pituiseksi yhdellä pelikerralla."),
                        unlocked: page.appSettings.achievementSnake25At !== "",
                        earnedAt: page.appSettings.achievementSnake25At
                    },
                    {
                        title: page.text("Mega snake", "Megamato"),
                        description: page.text("Grow to 100 segments in one game.", "Kasva 100 palan pituiseksi yhdellä pelikerralla."),
                        unlocked: page.appSettings.achievementSnake100At !== "",
                        earnedAt: page.appSettings.achievementSnake100At
                    },
                    {
                        title: page.text("Endurance", "Kestävyys"),
                        description: page.text("Survive for five minutes in one game.", "Selviä hengissä viisi minuuttia yhdellä pelikerralla."),
                        unlocked: page.appSettings.longestSurvivalSeconds >= 300,
                        earnedAt: page.appSettings.achievementFiveMinutesAt
                    },
                    {
                        title: page.text("Perfect board", "Täydellinen pelilauta"),
                        description: page.text("Fill every available cell and win.", "Täytä kaikki vapaat ruudut ja voita."),
                        unlocked: page.appSettings.achievementChampionAt !== "",
                        earnedAt: page.appSettings.achievementChampionAt
                    }
                ]

                delegate: BackgroundItem {
                    width: content.width
                    height: achievementContent.height + Theme.paddingMedium

                    Column {
                        id: achievementContent
                        x: Theme.horizontalPageMargin
                        width: parent.width - 2 * Theme.horizontalPageMargin
                        spacing: Theme.paddingSmall

                        Label {
                            width: parent.width
                            text: (modelData.unlocked ? "★ " : "○ ") + modelData.title
                            color: modelData.unlocked ? Theme.highlightColor : Theme.secondaryColor
                            font.pixelSize: Theme.fontSizeMedium
                        }

                        Label {
                            width: parent.width
                            text: modelData.description
                            color: Theme.secondaryColor
                            wrapMode: Text.Wrap
                        }

                        Label {
                            width: parent.width
                            visible: modelData.unlocked
                            text: page.text("Awarded: %1", "Saatu: %1").arg(page.formatDate(modelData.earnedAt))
                            color: Theme.highlightColor
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: page.text("Reset statistics and awards", "Nollaa tilastot ja palkinnot")
                onClicked: page.navigationWindow.pageStack.push(resetStatsDialogComponent)
            }
        }
    }

    Component {
        id: resetStatsDialogComponent

        Dialog {
            canAccept: true

            DialogHeader {
                title: page.text("Reset statistics?", "Nollataanko tilastot?")
                acceptText: page.text("Reset", "Nollaa")
                cancelText: page.text("Cancel", "Peruuta")
            }

            Label {
                anchors.centerIn: parent
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                text: page.text("This clears scores, play counts, survival time and all award dates.",
                                "Tämä poistaa pisteet, pelikerrat, selviytymisajan ja palkintojen päivämäärät.")
                color: Theme.secondaryColor
            }

            onAccepted: {
                page.appSettings.highScore = 0
                page.appSettings.highScoreWalls = 0
                page.appSettings.highScoreWrap = 0
                page.appSettings.highScoreMaze = 0
                page.appSettings.highScoreCustom = 0
                page.appSettings.topScoresWalls = "[]"
                page.appSettings.topScoresWrap = "[]"
                page.appSettings.topScoresMaze = "[]"
                page.appSettings.topScoresCustom = "[]"
                page.appSettings.bestSingleScore = 0
                page.appSettings.gamesPlayed = 0
                page.appSettings.foodEaten = 0
                page.appSettings.longestSurvivalSeconds = 0
                page.appSettings.totalPlayTimeSeconds = 0
                page.appSettings.achievementFirstBiteAt = ""
                page.appSettings.achievementMasterAt = ""
                page.appSettings.achievementSurvivorAt = ""
                page.appSettings.achievementDedicatedAt = ""
                page.appSettings.achievementHungryAt = ""
                page.appSettings.achievementLongSnakeAt = ""
                page.appSettings.achievementSnake25At = ""
                page.appSettings.achievementSnake100At = ""
                page.appSettings.achievementFiveMinutesAt = ""
                page.appSettings.achievementChampionAt = ""
            }
        }
    }
}
