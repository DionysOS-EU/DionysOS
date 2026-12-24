import QtQuick

// What the login and lock screens share: time, person, password, and one line for errors.
FocusScope {
    id: signIn

    property string person
    property string placeholder
    property string action
    property string message
    property alias password: field.text
    readonly property real unit: Math.max(0.6, Math.min(1.6, Math.min(width / 1200, height / 1080)))

    signal accepted()

    function retry() {
        field.clear();
        field.forceActiveFocus();
    }
    function refuse() {
        shake.restart();
    }
    function leave() {
        gone.start();
    }

    anchors.fill: parent

    // The time comes down and the password comes up; both leave the way they came.
    property real away: 1

    opacity: 1 - away
    NumberAnimation on away { to: 0; duration: Theme.moves ? 450 : 0; easing.type: Easing.OutCubic }
    NumberAnimation { id: gone; target: signIn; property: "away"; to: 1; duration: Theme.usual; easing.type: Easing.InCubic }

    Clock {
        transform: Translate { y: -28 * signIn.away }
        anchors.horizontalCenter: parent.horizontalCenter
        y: signIn.height * 0.12
        unit: signIn.unit
    }
    Column {
        transform: Translate { y: 28 * signIn.away }
        anchors.horizontalCenter: parent.horizontalCenter
        y: signIn.height * 0.54
        spacing: 12 * signIn.unit

        Symbol {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 112 * signIn.unit
            name: "user-circle"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, signIn.width * 0.9)
            text: signIn.person
            color: Theme.text
            font { family: Theme.font; weight: Font.Bold; pixelSize: 32 * signIn.unit }
            elide: Text.ElideRight
        }
        Item {
            id: entry
            anchors.horizontalCenter: parent.horizontalCenter
            width: 360
            height: 52

            TextField {
                id: field
                x: shake.offset
                width: parent.width
                height: parent.height
                rightPadding: 66
                focus: true
                echoMode: TextInput.Password
                placeholderText: signIn.placeholder
                onAccepted: signIn.accepted()
                Keys.onEscapePressed: clear()
            }
            Button {
                x: shake.offset + parent.width - width - 4
                y: 4
                width: 56
                height: 44
                highlighted: true
                Accessible.name: signIn.action
                onClicked: signIn.accepted()
                Symbol { anchors.centerIn: parent; width: 20; name: "arrow-right"; color: Theme.overAccent }
            }
            SequentialAnimation {
                id: shake
                property real offset: 0
                loops: 3
                NumberAnimation { target: shake; property: "offset"; to: -10; duration: 45 }
                NumberAnimation { target: shake; property: "offset"; to: 0; duration: 45 }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 26
            color: Theme.alert
            font { family: Theme.font; pixelSize: 17; weight: Font.Medium }
            text: signIn.message
            Accessible.role: Accessible.AlertMessage
            Accessible.name: text
        }
    }
}
