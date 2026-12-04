import QtQuick 2.0
import QtMultimedia 5.0
import Sailfish.Silica 1.0
import "pages"

ApplicationWindow {
    id: applicationWindow

    function updateBackgroundMusic() {
        if (persistentSettings.musicEnabled && persistentSettings.soundEnabled) {
            var activeMusic = musicScene === "game" ? gameMusic : menuMusic
            var inactiveMusic = musicScene === "game" ? menuMusic : gameMusic
            inactiveMusic.stop()
            if (activeMusic.status === SoundEffect.Ready && !activeMusic.playing)
                activeMusic.play()
        } else {
            menuMusic.stop()
            gameMusic.stop()
        }
    }

    property string musicScene: "menu"
    onMusicSceneChanged: updateBackgroundMusic()

    Component.onCompleted: {
        if (!persistentSettings.musicPreferenceInitialized) {
            persistentSettings.musicEnabled = true
            persistentSettings.musicPreferenceInitialized = true
        }
        menuMusic.requestedTrack = persistentSettings.menuMusicTrack
        gameMusic.requestedTrack = persistentSettings.gameMusicTrack
        updateBackgroundMusic()
    }

    Connections {
        target: persistentSettings

        onValueChanged: {
            if (key === "menuMusicTrack" && applicationWindow.musicScene === "menu")
                applicationWindow.updateBackgroundMusic()
            else if (key === "gameMusicTrack" && applicationWindow.musicScene === "game")
                applicationWindow.updateBackgroundMusic()
            else if (key === "musicEnabled" || key === "soundEnabled")
                applicationWindow.updateBackgroundMusic()
        }
    }

    initialPage: Component {
        HomePage {
            appSettings: persistentSettings
            navigationWindow: applicationWindow
        }
    }

    cover: Component {
        CoverPage {
            appSettings: persistentSettings
        }
    }

    SoundEffect {
        id: menuMusic
        property string requestedTrack: persistentSettings.menuMusicTrack
        property string loadedTrack: ""
        source: ""
        loops: SoundEffect.Infinite
        volume: persistentSettings.soundVolume * 0.65
        onRequestedTrackChanged: {
            if (loadedTrack === requestedTrack)
                return
            if (loadedTrack)
                stop()
            loadedTrack = requestedTrack
            source = Qt.resolvedUrl("sounds/" + requestedTrack + ".wav")
        }
        onStatusChanged: applicationWindow.updateBackgroundMusic()
    }

    SoundEffect {
        id: gameMusic
        property string requestedTrack: persistentSettings.gameMusicTrack
        property string loadedTrack: ""
        source: ""
        loops: SoundEffect.Infinite
        volume: persistentSettings.soundVolume * 0.65
        onRequestedTrackChanged: {
            if (loadedTrack === requestedTrack)
                return
            if (loadedTrack)
                stop()
            loadedTrack = requestedTrack
            source = Qt.resolvedUrl("sounds/" + requestedTrack + ".wav")
        }
        onStatusChanged: applicationWindow.updateBackgroundMusic()
        onPlayingChanged: if (playing) menuMusic.stop()
    }

}
