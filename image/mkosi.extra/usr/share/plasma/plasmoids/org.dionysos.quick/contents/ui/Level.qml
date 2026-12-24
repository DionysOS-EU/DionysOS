import QtQuick
import QtQuick.Templates as T
import DionysOS

// Brightness and volume.
T.Slider {
    id: level

    implicitHeight: 28
    hoverEnabled: true
    wheelEnabled: true
    stepSize: (to - from) / 20

    // Glides after a key or the wheel, and stays under the finger during a drag.
    property real shown: visualPosition
    Behavior on shown { enabled: !level.pressed; Brief {} }

    background: Rectangle {
        x: 0
        y: (level.height - height) / 2
        width: level.width
        height: 4
        radius: 2
        color: Theme.mix(Theme.ground, Theme.text, 0.3)
        Rectangle { width: level.shown * parent.width; height: parent.height; radius: 2; color: Theme.accent }
    }
    handle: Rectangle {
        x: level.shown * (level.width - width)
        y: (level.height - height) / 2
        width: 20
        height: 20
        radius: 10
        color: Theme.dark ? Theme.raised : "white"
        border { width: 1; color: level.visualFocus ? Theme.accent : Theme.edge }
        Rectangle {
            anchors.centerIn: parent
            width: level.pressed ? 9 : level.hovered ? 14 : 12
            height: width
            radius: width / 2
            color: Theme.accent
            Behavior on width { Brief {} }
        }
    }
}
