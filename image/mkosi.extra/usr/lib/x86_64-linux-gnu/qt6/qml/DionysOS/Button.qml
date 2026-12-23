import QtQuick
import QtQuick.Templates as T

T.Button {
    id: button

    implicitWidth: Math.max(116, label.implicitWidth + 48)
    implicitHeight: 44
    opacity: enabled ? 1 : 0.4
    hoverEnabled: true
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()

    background: Item {
        Rectangle {
            anchors.fill: parent
            visible: !button.highlighted
            radius: 8
            color: button.hovered ? Qt.lighter(Theme.raised, 1.25) : Theme.raised
            border { width: button.visualFocus ? 2 : 0; color: Theme.accent }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        Paint {
            anchors.fill: parent
            visible: button.highlighted
            piece: "button"
            opacity: button.hovered ? 0.88 : 1
        }
        Rectangle {
            visible: button.highlighted && button.visualFocus
            anchors { fill: parent; margins: -4 }
            radius: 10
            color: "transparent"
            border { width: 2; color: Theme.text }
        }
    }
    contentItem: Text {
        id: label
        text: button.text
        color: button.highlighted ? Theme.overAccent : Theme.text
        opacity: button.down ? 0.6 : 1
        font { family: Theme.font; pixelSize: 17; weight: button.highlighted ? Font.Bold : Font.Medium }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
