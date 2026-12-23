import QtQuick
import DionysOS
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

// The desktop background. The loading screen has already painted it. A new picture is painted over the previous one,
// then nothing moves.
WallpaperItem {
    id: root

    readonly property bool calm: Kirigami.Units.longDuration <= 1 // animations turned off in the settings
    readonly property string light: root.configuration.Picture || Theme.original
    readonly property string dark: root.configuration.PictureDark || (light === Theme.original ? Theme.originalDark : "")
    readonly property string wanted: Theme.dark && dark || light
    property bool ready: false

    Component.onCompleted: {
        dawn.picture = wanted;
        ready = true;
    }
    contextualActions: [
        PlasmaCore.Action {
            text: Qt.locale().name.startsWith("fr") ? "Apparence" : "Appearance"
            icon.name: "preferences-desktop-theme"
            onTriggered: shell.connectSource("dionysos-appearance")
        }
    ]
    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }

    onWantedChanged: {
        if (!ready || calm) {
            dawn.picture = wanted;
        } else if (wanted !== dawn.picture) {
            next.active = true;
        }
    }

    Dawn {
        id: dawn
        anchors.fill: parent
        light: 1
    }
    Loader {
        id: next
        anchors.fill: parent
        active: false
        sourceComponent: Dawn {
            id: over
            picture: root.wanted
            nightPicture: picture
            overNight: false
            Component.onCompleted: picture = picture // a choice made meanwhile waits for the end of this one
            onReadyChanged: if (ready) { play(1, 1300); }
            onFinished: {
                dawn.picture = picture;
                gone.start();
            }
            // The picture underneath takes a moment to load.
            Timer {
                id: gone
                interval: 600
                onTriggered: {
                    next.active = false;
                    next.active = root.wanted !== dawn.picture;
                }
            }
        }
    }
}
