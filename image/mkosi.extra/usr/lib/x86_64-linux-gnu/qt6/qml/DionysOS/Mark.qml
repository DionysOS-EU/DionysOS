import QtQuick

// Square or round mark of a check box or radio button.
Rectangle {
    id: mark

    required property var control
    property bool round: false

    width: 20
    height: width
    x: 2
    y: (control.height - height) / 2
    radius: round ? width / 2 : 5
    color: control.checked ? Theme.accent : Theme.field
    border.width: control.visualFocus ? 2 : 1
    border.color: control.visualFocus ? Theme.text : control.checked ? Theme.accent : Theme.dim
    scale: control.down ? 0.86 : 1
    Behavior on color { ColorAnimation { duration: Theme.brief } }
    Behavior on scale { Brief {} }

    Rectangle {
        visible: mark.round
        scale: mark.control.checked ? 1 : 0
        Behavior on scale { Brief { easing.type: Easing.OutBack } }
        anchors.centerIn: parent
        width: 8
        height: 8
        radius: 4
        color: Theme.overAccent
    }
    Symbol {
        visible: !mark.round
        scale: mark.control.checked ? 1 : 0
        Behavior on scale { Brief { easing.type: Easing.OutBack } }
        anchors.centerIn: parent
        width: 14
        name: "check"
        color: Theme.overAccent
    }
}
