#include <sailfishapp.h>

#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlPropertyMap>
#include <QQuickView>
#include <QScopedPointer>
#include <QSettings>
#include <QStandardPaths>

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    QScopedPointer<QQuickView> view(SailfishApp::createView());
    const QString settingsDirectory =
        QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation);
    if (settingsDirectory.isEmpty() || !QDir().mkpath(settingsDirectory)) {
        qCritical() << "Unable to create the app settings directory:" << settingsDirectory;
        return 1;
    }

    const QString settingsFileName = settingsDirectory + "/"
        + QCoreApplication::applicationName() + ".conf";
    QSettings storedSettings(settingsFileName, QSettings::IniFormat);
    storedSettings.beginGroup(QStringLiteral("game"));

    const QVariantMap defaultSettings = {
        {QStringLiteral("soundEnabled"), true},
        {QStringLiteral("soundVolume"), 0.6},
        {QStringLiteral("musicEnabled"), true},
        {QStringLiteral("musicPreferenceInitialized"), false},
        {QStringLiteral("menuMusicTrack"), QStringLiteral("menu")},
        {QStringLiteral("gameMusicTrack"), QStringLiteral("game")},
        {QStringLiteral("tickInterval"), 150},
        {QStringLiteral("highScore"), 0},
        {QStringLiteral("highScoreWalls"), 0},
        {QStringLiteral("highScoreWrap"), 0},
        {QStringLiteral("highScoreMaze"), 0},
        {QStringLiteral("highScoreCustom"), 0},
        {QStringLiteral("customMapWalls"), QStringLiteral("[]")},
        {QStringLiteral("topScoresWalls"), QStringLiteral("[]")},
        {QStringLiteral("topScoresWrap"), QStringLiteral("[]")},
        {QStringLiteral("topScoresMaze"), QStringLiteral("[]")},
        {QStringLiteral("topScoresCustom"), QStringLiteral("[]")},
        {QStringLiteral("difficulty"), QStringLiteral("normal")},
        {QStringLiteral("bestSingleScore"), 0},
        {QStringLiteral("gamesPlayed"), 0},
        {QStringLiteral("foodEaten"), 0},
        {QStringLiteral("longestSurvivalSeconds"), 0},
        {QStringLiteral("totalPlayTimeSeconds"), 0},
        {QStringLiteral("achievementFirstBiteAt"), QString()},
        {QStringLiteral("achievementMasterAt"), QString()},
        {QStringLiteral("achievementSurvivorAt"), QString()},
        {QStringLiteral("achievementDedicatedAt"), QString()},
        {QStringLiteral("achievementHungryAt"), QString()},
        {QStringLiteral("achievementLongSnakeAt"), QString()},
        {QStringLiteral("achievementSnake25At"), QString()},
        {QStringLiteral("achievementSnake100At"), QString()},
        {QStringLiteral("achievementFiveMinutesAt"), QString()},
        {QStringLiteral("achievementChampionAt"), QString()},
        {QStringLiteral("vibrationEnabled"), true},
        {QStringLiteral("colorTheme"), QStringLiteral("classic")},
        {QStringLiteral("customSnakeColor"), QStringLiteral("#42d5e8")},
        {QStringLiteral("language"), QStringLiteral("en")},
        {QStringLiteral("tapSteeringEnabled"), false},
        {QStringLiteral("fullScreenMode"), false},
        {QStringLiteral("mapStyle"), QStringLiteral("walls")},
        {QStringLiteral("wallWarningEnabled"), true},
        {QStringLiteral("wallWarningSeconds"), 1}
    };

    QQmlPropertyMap *persistentSettings = new QQmlPropertyMap(view.data());
    for (auto setting = defaultSettings.constBegin();
         setting != defaultSettings.constEnd(); ++setting) {
        persistentSettings->insert(
            setting.key(), storedSettings.value(setting.key(), setting.value()));
    }
    QObject::connect(persistentSettings, &QQmlPropertyMap::valueChanged,
                     [&storedSettings, &settingsFileName](const QString &key,
                                                          const QVariant &value) {
        storedSettings.setValue(key, value);
        storedSettings.sync();
        if (storedSettings.status() != QSettings::NoError) {
            qWarning() << "Unable to save app settings to" << settingsFileName
                       << "with QSettings status" << storedSettings.status();
        }
    });
    view->rootContext()->setContextProperty("persistentSettings", persistentSettings);
    view->setSource(SailfishApp::pathTo("qml/harbour-sailfishsnake.qml"));
    view->show();
    return app->exec();
}
