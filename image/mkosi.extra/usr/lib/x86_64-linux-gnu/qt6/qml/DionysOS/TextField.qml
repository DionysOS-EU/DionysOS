import QtQuick
import QtQuick.Templates as T

T.TextField {
    id: field

    implicitWidth: 320
    implicitHeight: 44
    leftPadding: 16
    rightPadding: 16
    color: Theme.text
    font { family: Theme.font; pixelSize: 19 }
    placeholderTextColor: Theme.dim
    selectionColor: Theme.accent
    selectedTextColor: Theme.overAccent
    selectByMouse: true
    verticalAlignment: TextInput.AlignVCenter
    Accessible.name: placeholderText

    Text {
        visible: !field.length && !field.preeditText
        anchors { fill: parent; leftMargin: field.leftPadding }
        text: field.placeholderText
        color: field.placeholderTextColor
        font: field.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: 8
        color: Theme.field
        border { width: field.activeFocus ? 2 : 1; color: field.activeFocus ? Theme.accent : Theme.raised }
        Behavior on border.color { ColorAnimation { duration: Theme.brief } }
    }
}
