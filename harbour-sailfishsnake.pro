TARGET = harbour-sailfishsnake
CONFIG += sailfishapp
QT += qml quick multimedia

SOURCES += src/harbour-sailfishsnake.cpp

DISTFILES += \
    qml/harbour-sailfishsnake.qml \
    qml/pages/HomePage.qml \
    qml/pages/CoverPage.qml \
    qml/pages/AboutPage.qml \
    qml/pages/StatsPage.qml \
    qml/pages/SettingsPage.qml \
    qml/pages/MapEditorPage.qml \
    qml/pages/MainPage.qml \
    qml/pages/SnakeBotPreview.qml \
    qml/sounds/menu.wav \
    qml/sounds/game.wav \
    qml/sounds/chiptune1.wav \
    qml/sounds/chiptune2.wav \
    qml/sounds/chiptune3.wav \
    qml/sounds/start.wav \
    qml/sounds/eat.wav \
    qml/sounds/end.wav \
    qml/sounds/powerup.wav \
    qml/images/AI-score-V.png \
    icons/86x86/harbour-sailfishsnake.png \
    icons/108x108/harbour-sailfishsnake.png \
    icons/128x128/harbour-sailfishsnake.png \
    icons/172x172/harbour-sailfishsnake.png \
    harbour-sailfishsnake.desktop \
    rpm/harbour-sailfishsnake.spec

target.path = /usr/bin
desktop.files = harbour-sailfishsnake.desktop
desktop.path = /usr/share/applications
qml.files = qml
qml.path = /usr/share/harbour-sailfishsnake
appicon.files = icons/harbour-sailfishsnake.svg
appicon.path = /usr/share/icons/hicolor/scalable/apps
appicon86.files = icons/86x86/harbour-sailfishsnake.png
appicon86.path = /usr/share/icons/hicolor/86x86/apps
appicon108.files = icons/108x108/harbour-sailfishsnake.png
appicon108.path = /usr/share/icons/hicolor/108x108/apps
appicon128.files = icons/128x128/harbour-sailfishsnake.png
appicon128.path = /usr/share/icons/hicolor/128x128/apps
appicon172.files = icons/172x172/harbour-sailfishsnake.png
appicon172.path = /usr/share/icons/hicolor/172x172/apps

INSTALLS += appicon appicon86 appicon108 appicon128 appicon172
