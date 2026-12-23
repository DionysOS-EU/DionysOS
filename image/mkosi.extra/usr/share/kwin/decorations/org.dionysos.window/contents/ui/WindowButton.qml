import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: button

    property int corner: 0
    readonly property bool closes: buttonType === DecorationOptions.DecorationButtonClose
    readonly property color ink: closes && (hovered || pressed) ? "#FFFFFF" : colors.windowText

    width: 46
    height: parent.height
    opacity: decoration.client.active || hovered ? 1 : 0.6

    SystemPalette { id: colors }

    Rectangle {
        anchors.fill: parent
        topRightRadius: button.corner
        color: button.closes ? "#C4382D" : colors.windowText
        opacity: button.closes ? (button.pressed ? 0.8 : button.hovered ? 1 : 0) : (button.pressed ? 0.16 : button.hovered ? 0.1 : 0)
        Behavior on opacity { NumberAnimation { duration: 83 } }
    }

    Item {
        anchors.centerIn: parent
        width: 10
        height: 10

        Rectangle { // minimize
            visible: button.buttonType === DecorationOptions.DecorationButtonMinimize
            y: 5
            width: 10
            height: 1
            color: button.ink
        }
        Rectangle { // the window behind, when it can be made smaller again
            visible: front.visible && decoration.client.maximized
            x: 2
            width: 8
            height: 8
            radius: 1.5
            color: "transparent"
            border { width: 1; color: button.ink }
        }
        Rectangle { // maximize
            id: front
            visible: button.buttonType === DecorationOptions.DecorationButtonMaximizeRestore
            y: decoration.client.maximized ? 2 : 0
            width: decoration.client.maximized ? 8 : 10
            height: width
            radius: 1.5
            color: decoration.client.maximized ? colors.window : "transparent"
            border { width: 1; color: button.ink }
        }
        Repeater {
            model: button.closes ? [45, -45] : []
            Rectangle {
                required property int modelData
                anchors.centerIn: parent
                width: 13
                height: 1
                rotation: modelData
                antialiasing: true
                color: button.ink
            }
        }
    }
}
