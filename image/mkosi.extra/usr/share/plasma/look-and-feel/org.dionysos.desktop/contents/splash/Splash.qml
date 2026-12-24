// Between the login screen and the desktop: the same picture at night, until Plasma is ready.
// KWin then fades this screen into the desktop, where the wallpaper paints the day.
import QtQuick
import DionysOS

Rectangle {
    id: splash

    property int stage // set by Plasma

    color: Theme.black

    Component.onCompleted: Theme.night = true

    Dawn {
        id: night
        anchors.fill: parent
        opacity: ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
    }
    Waiting {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.72
        visible: patience.done
    }
    // A fast PC never shows the line.
    Timer { id: patience; property bool done: false; interval: 700; running: night.ready; onTriggered: done = true }
}
