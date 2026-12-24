import QtQuick
import QtQuick.Templates as T
import DionysOS

// Opens another page of the menu.
T.Button {
    id: button

    property bool back: false

    implicitWidth: label.implicitWidth + 44
    implicitHeight: 28
    hoverEnabled: true
    scale: down ? 0.95 : 1
    Behavior on scale { Brief {} }
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()

    background: Rectangle {
        radius: 6
        color: button.hovered ? Theme.raised : Theme.field
        Behavior on color { ColorAnimation { duration: Theme.brief } }
        border { width: button.visualFocus ? 2 : 1; color: button.visualFocus ? Theme.accent : Theme.edge }
    }
    contentItem: Item {
        Text {
            id: label
            x: button.back ? 30 : 14
            anchors.verticalCenter: parent.verticalCenter
            text: button.text
            color: Theme.text
            font { family: Theme.font; pixelSize: 14; weight: Font.Medium }
        }
        Symbol {
            x: button.back ? 12 : parent.width - width - 12
            anchors.verticalCenter: parent.verticalCenter
            width: 11
            name: button.back ? "caret-left" : "caret-right"
        }
    }
}
