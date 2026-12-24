import QtQuick
import DionysOS

// Button of the taskbar.
Item {
    id: button

    required property string name
    property bool open: false
    property bool plain: false
    readonly property alias hovered: area.containsMouse
    readonly property alias pressed: area.pressed

    signal triggered()

    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: triggered()

    Rectangle {
        anchors { fill: parent; topMargin: 4; bottomMargin: 3 }
        visible: !button.plain
        radius: 7
        color: Theme.text
        opacity: button.open ? 0.11 : area.containsMouse ? 0.09 : 0
        Behavior on opacity { Brief {} }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: button.triggered()
    }
}
