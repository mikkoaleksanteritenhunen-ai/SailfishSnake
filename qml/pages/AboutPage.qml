import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page

    property var appSettings

    /*
     * Vaihda tähän Sailfish Snake -projektin oikea GitHub-osoite.
     */
    property string githubUrl:
        "https://github.com/"

    allowedOrientations: Orientation.All

    function pageText(english, finnish) {
        if (appSettings && appSettings.language === "fi") {
            return finnish
        }

        return english
    }

    SilicaFlickable {
        id: flickable

        anchors.fill: parent
        contentHeight: aboutColumn.height + Theme.paddingLarge
        clip: true

        PullDownMenu {
            MenuItem {
                text: page.pageText(
                    "Home",
                    "Etusivu"
                )

                onClicked: {
                    pageStack.clear()
                }
            }

            MenuItem {
                text: page.pageText(
                    "Start game",
                    "Aloita peli"
                )

                onClicked: {
                    pageStack.push(
                        Qt.resolvedUrl("MainPage.qml"),
                        {
                            "appSettings": page.appSettings
                        }
                    )
                }
            }

            MenuItem {
                text: page.pageText(
                    "Settings",
                    "Asetukset"
                )

                onClicked: {
                    pageStack.push(
                        Qt.resolvedUrl("SettingsPage.qml"),
                        {
                            "appSettings": page.appSettings
                        }
                    )
                }
            }
        }

        VerticalScrollDecorator {
            flickable: flickable
        }

        Column {
            id: aboutColumn

            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: page.pageText(
                    "About the application",
                    "Tietoa sovelluksesta"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.bold: true
                font.pixelSize: Theme.fontSizeLarge

                text: "Sailfish Snake"
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                color: Theme.highlightColor
                font.bold: true

                text: page.pageText(
                    "Version 0.1",
                    "Versio 0.1"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap

                text: page.pageText(
                    "Sailfish Snake is a classic touch-friendly "
                    + "Snake game designed for Sailfish OS. "
                    + "Eat the food, grow longer and avoid "
                    + "hitting the walls or your own tail.",
                    "Sailfish Snake on Sailfish OS "
                    + "-käyttöjärjestelmälle suunniteltu "
                    + "klassinen ja kosketusystävällinen "
                    + "matopeli. Syö ruoka, kasva pidemmäksi "
                    + "ja vältä osumasta seiniin tai omaan "
                    + "häntääsi."
                )
            }

            SectionHeader {
                text: page.pageText(
                    "Features",
                    "Ominaisuudet"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                wrapMode: Text.WordWrap

                text: page.pageText(
                    "• Classic Snake gameplay\n"
                    + "• Touch-friendly controls\n"
                    + "• Adjustable game speed\n"
                    + "• Sound and vibration settings\n"
                    + "• Multiple color themes\n"
                    + "• High score tracking\n"
                    + "• Finnish and English interface\n"
                    + "• Works completely offline",
                    "• Klassinen matopeli\n"
                    + "• Kosketusystävällinen ohjaus\n"
                    + "• Säädettävä pelinopeus\n"
                    + "• Ääni- ja värinäasetukset\n"
                    + "• Useita väriteemoja\n"
                    + "• Ennätyspisteiden tallennus\n"
                    + "• Suomen- ja englanninkielinen "
                    + "käyttöliittymä\n"
                    + "• Toimii kokonaan offline-tilassa"
                )
            }

            SectionHeader {
                text: page.pageText(
                    "How to play",
                    "Pelin ohjeet"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                wrapMode: Text.WordWrap

                text: page.pageText(
                    "Control the snake and guide it toward "
                    + "the food. Every piece of food makes "
                    + "the snake longer and increases your "
                    + "score. Avoid the walls and the snake's "
                    + "own tail. The game ends when the snake "
                    + "hits an obstacle.",
                    "Ohjaa matoa ja johdata se ruoan luokse. "
                    + "Jokainen syöty ruoka kasvattaa matoa "
                    + "ja lisää pisteitäsi. Vältä seiniä ja "
                    + "madon omaa häntää. Peli päättyy, kun "
                    + "mato osuu esteeseen."
                )
            }

            SectionHeader {
                text: page.pageText(
                    "Artificial intelligence",
                    "Tekoälyn käyttö"
                )
            }

            Rectangle {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                height: aiScoreColumn.height
                        + Theme.paddingLarge * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                radius: Theme.paddingSmall
                color: Theme.rgba(
                    Theme.highlightColor,
                    0.08
                )

                border.width: 1
                border.color: Theme.rgba(
                    Theme.highlightColor,
                    0.35
                )

                Column {
                    id: aiScoreColumn

                    width: parent.width
                           - Theme.paddingLarge * 2

                    anchors.centerIn: parent
                    spacing: Theme.paddingMedium

                    Label {
                        width: parent.width

                        horizontalAlignment:
                            Text.AlignHCenter

                        color: Theme.highlightColor
                        font.bold: true
                        font.pixelSize:
                            Theme.fontSizeExtraLarge

                        text: "V"
                    }

                    Label {
                        width: parent.width

                        horizontalAlignment:
                            Text.AlignHCenter

                        wrapMode: Text.WordWrap
                        color: Theme.highlightColor
                        font.bold: true
                        font.pixelSize:
                            Theme.fontSizeLarge

                        text: "AI-SCORE: V"
                    }

                    Label {
                        width: parent.width

                        horizontalAlignment:
                            Text.AlignHCenter

                        wrapMode: Text.WordWrap
                        font.bold: true

                        text: page.pageText(
                            "Fully or almost fully "
                            + "vibe-coded",
                            "Kokonaan tai lähes kokonaan "
                            + "vibe-koodattu"
                        )
                    }
                }
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.secondaryColor

                text: page.pageText(
                    "The application has been developed "
                    + "completely or almost completely using "
                    + "an AI-assisted vibe coding workflow.",
                    "Sovellus on toteutettu kokonaan tai "
                    + "lähes kokonaan tekoälyavusteisella "
                    + "vibe coding -menetelmällä."
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.highlightColor
                font.bold: true

                text: page.pageText(
                    "Artificial intelligence used "
                    + "in development:",
                    "Kehityksessä käytetty tekoäly:"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.pixelSize: Theme.fontSizeLarge

                text: "Microsoft 365 Copilot"
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall

                text: page.pageText(
                    "Microsoft 365 Copilot AI has been used "
                    + "to assist with programming, debugging, "
                    + "code review and application texts.",
                    "Microsoft 365 Copilot -tekoälyä on "
                    + "käytetty ohjelmoinnin, virheiden "
                    + "korjaamisen, koodin tarkistamisen ja "
                    + "sovelluksen tekstien apuna."
                )
            }

            SectionHeader {
                text: page.pageText(
                    "Source code",
                    "Lähdekoodi"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap

                text: page.pageText(
                    "The source code of Sailfish Snake "
                    + "is available on GitHub.",
                    "Sailfish Snake -sovelluksen lähdekoodi "
                    + "on saatavilla GitHubissa."
                )
            }

            Button {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                text: page.pageText(
                    "Open source code on GitHub",
                    "Avaa lähdekoodi GitHubissa"
                )

                onClicked: {
                    Qt.openUrlExternally(page.githubUrl)
                }
            }

            SectionHeader {
                text: page.pageText(
                    "Privacy",
                    "Tietosuojaseloste"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                wrapMode: Text.WordWrap

                text: page.pageText(
                    "The application works completely "
                    + "offline and does not collect, process, "
                    + "store or transmit personal data. "
                    + "The application does not use "
                    + "analytics, cookies, advertising "
                    + "networks or third-party tracking "
                    + "services.",
                    "Sovellus toimii täysin offline-tilassa "
                    + "eikä kerää, käsittele, tallenna tai "
                    + "lähetä henkilötietoja. Sovellus ei "
                    + "käytä analytiikkaa, evästeitä, "
                    + "mainosverkkoja tai kolmannen "
                    + "osapuolen seurantapalveluita."
                )
            }

            SectionHeader {
                text: page.pageText(
                    "Website",
                    "Verkkosivu"
                )
            }

            Button {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                text: page.pageText(
                    "Open the Jolla applications website",
                    "Avaa Jolla-sovellusten verkkosivu"
                )

                onClicked: {
                    Qt.openUrlExternally(
                        "https://www.mikko-tenhunen.com/"
                        + "sovellukset/jolla-sovellukset"
                    )
                }
            }

            SectionHeader {
                text: page.pageText(
                    "Developer",
                    "Tekijä"
                )
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap

                text: "Mikko Tenhunen\n© 2026"
            }

            SectionHeader {
                text: page.pageText(
                    "Made in Finland and Europe",
                    "Valmistettu Suomessa ja Euroopassa"
                )
            }

            /*
             * Suomen ja Euroopan unionin liput piirretään
             * suoraan QML:llä. Kuvatiedostoja ei tarvita.
             */
            Row {
                id: flagsRow

                width: parent.width
                       - Theme.horizontalPageMargin * 2

                height: Math.max(
                    finlandFlagSection.height,
                    europeanFlagSection.height
                )

                anchors.horizontalCenter:
                    parent.horizontalCenter

                spacing: Theme.paddingLarge

                /*
                 * Suomen lippu
                 */
                Item {
                    id: finlandFlagSection

                    width: (flagsRow.width
                            - flagsRow.spacing) / 2

                    height: finlandFlagColumn.height

                    Column {
                        id: finlandFlagColumn

                        width: parent.width
                        spacing: Theme.paddingMedium

                        Item {
                            width: Math.min(
                                200,
                                parent.width
                            )

                            height: width * 18 / 29

                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            Rectangle {
                                anchors.fill: parent

                                color: "#FFFFFF"
                                border.width: 1
                                border.color: "#B0B0B0"

                                Rectangle {
                                    width: parent.width
                                    height:
                                        parent.height * 4 / 18

                                    anchors.verticalCenter:
                                        parent.verticalCenter

                                    color: "#003580"
                                }

                                Rectangle {
                                    width:
                                        parent.width * 4 / 29

                                    height: parent.height
                                    x: parent.width * 9 / 29

                                    color: "#003580"
                                }
                            }
                        }

                        Label {
                            width: parent.width

                            horizontalAlignment:
                                Text.AlignHCenter

                            wrapMode: Text.WordWrap
                            font.bold: true

                            text: page.pageText(
                                "Made in Finland",
                                "Valmistettu Suomessa"
                            )
                        }
                    }
                }

                /*
                 * Euroopan unionin lippu
                 */
                Item {
                    id: europeanFlagSection

                    width: (flagsRow.width
                            - flagsRow.spacing) / 2

                    height: europeanFlagColumn.height

                    Column {
                        id: europeanFlagColumn

                        width: parent.width
                        spacing: Theme.paddingMedium

                        Item {
                            width: Math.min(
                                200,
                                parent.width
                            )

                            height: width * 2 / 3

                            anchors.horizontalCenter:
                                parent.horizontalCenter

                            Rectangle {
                                id: europeanFlag

                                anchors.fill: parent

                                color: "#003399"
                                border.width: 1
                                border.color: "#002766"

                                Repeater {
                                    model: 12

                                    delegate: Label {
                                        property real starAngle:
                                            (index * 30 - 90)
                                            * Math.PI / 180

                                        property real circleRadius:
                                            europeanFlag.height
                                            * 0.30

                                        width:
                                            europeanFlag.height
                                            * 0.14

                                        height: width

                                        x: europeanFlag.width / 2
                                           + Math.cos(starAngle)
                                           * circleRadius
                                           - width / 2

                                        y: europeanFlag.height / 2
                                           + Math.sin(starAngle)
                                           * circleRadius
                                           - height / 2

                                        horizontalAlignment:
                                            Text.AlignHCenter

                                        verticalAlignment:
                                            Text.AlignVCenter

                                        color: "#FFCC00"
                                        font.bold: true

                                        font.pixelSize:
                                            europeanFlag.height
                                            * 0.13

                                        text: "★"
                                    }
                                }
                            }
                        }

                        Label {
                            width: parent.width

                            horizontalAlignment:
                                Text.AlignHCenter

                            wrapMode: Text.WordWrap
                            font.bold: true

                            text: page.pageText(
                                "Made in Europe",
                                "Valmistettu Euroopassa"
                            )
                        }
                    }
                }
            }

            Label {
                width: parent.width
                       - Theme.horizontalPageMargin * 2

                anchors.horizontalCenter:
                    parent.horizontalCenter

                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall

                text: page.pageText(
                    "Designed in Finland for the European "
                    + "Sailfish OS operating system.",
                    "Suunniteltu Suomessa eurooppalaiselle "
                    + "Sailfish OS -käyttöjärjestelmälle."
                )
            }

            Item {
                width: 1
                height: Theme.paddingLarge
            }
        }
    }
}
