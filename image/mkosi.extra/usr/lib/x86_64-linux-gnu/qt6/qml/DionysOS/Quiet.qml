import QtQuick
import QtQuick.Templates as T

// Text or pictogram that acts as a button, for secondary actions.
T.Button {
    id: quiet

    property string symbol

    implicitWidth: symbol ? 44 : label.implicitWidth + 16
    implicitHeight: symbol ? 44 : label.implicitHeight + 14
    hoverEnabled: true
    Accessible.name: text
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()

    contentItem: Item {
        opacity: quiet.hovered || quiet.visualFocus ? 1 : 0.7
        scale: quiet.down ? 0.88 : 1
        Behavior on opacity { Brief {} }
        Behavior on scale { Brief {} }
        Text {
            id: label
            anchors.centerIn: parent
            visible: !quiet.symbol
            text: quiet.text
            color: Theme.text
            font { family: Theme.font; pixelSize: 18; weight: Font.Medium }
        }
        Symbol {
            anchors.centerIn: parent
            visible: quiet.symbol
            name: quiet.symbol || "power"
        }
    }
    background: Rectangle {
        visible: quiet.visualFocus
        radius: 8
        color: "transparent"
        border { width: 2; color: Theme.accent }
    }
}
