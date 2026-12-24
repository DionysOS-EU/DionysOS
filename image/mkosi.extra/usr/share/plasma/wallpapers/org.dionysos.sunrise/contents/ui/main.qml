import QtQuick
import DionysOS
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.workspace.dbus as DBus
import org.kde.plasma.plasmoid

// The desktop background. The loading screen shows it at night: once that screen is gone, the day is painted here,
// behind the icons, so that a fast PC never cuts the painting. A new picture is painted over the previous one.
// It leans a little away from the pointer, and rests as soon as the pointer does.
WallpaperItem {
    id: root

    readonly property string chosen: root.configuration.Picture
    readonly property string light: chosen && chosen !== Theme.lost ? chosen : Theme.original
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
        if (!ready || !Theme.moves || dawn.picture === Theme.lost) {
            dawn.picture = wanted;
        } else if (wanted !== dawn.picture) {
            next.active = true;
        }
    }

    DBus.DBusServiceWatcher {
        id: loading
        busType: DBus.BusType.Session
        watchedService: "org.kde.KSplash"
        onRegisteredChanged: registered ? dawn.light = 0 : dawn.play(1, 1300)
    }

    // Above the icons, which keep the pointer for themselves: this only watches it pass, and takes no click.
    Item {
        parent: root.parent
        anchors.fill: parent
        z: 1000

        HoverHandler {
            enabled: Theme.moves && GraphicsInfo.api !== GraphicsInfo.Software
            onPointChanged: if (hovered) {
                const from = (at, length) => (0.5 - at / length) * 2 * (dawn.room - 2);
                root.leanX = from(point.position.x, root.width);
                root.leanY = from(point.position.y, root.height);
            }
        }
    }
    property real leanX: 0
    property real leanY: 0
    Behavior on leanX { SmoothedAnimation { velocity: -1; duration: 500 } }
    Behavior on leanY { SmoothedAnimation { velocity: -1; duration: 500 } }

    Dawn {
        id: dawn
        anchors.fill: parent
        light: 1
        lean: Qt.point(root.leanX, root.leanY)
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
            lean: dawn.lean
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
