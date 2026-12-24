import QtQuick

// Highlight of the chosen item: one stroke of the brush, from right to left.
Item {
    id: dab

    property bool on: false
    property string piece: "dab"

    anchors.fill: parent

    Item {
        anchors.right: parent.right
        width: dab.on ? parent.width : 0
        height: parent.height
        clip: true
        opacity: dab.on ? 1 : 0
        Behavior on width { enabled: dab.on && Theme.painted; NumberAnimation { duration: Theme.usual; easing.type: Easing.OutCubic } }
        Behavior on opacity { enabled: !dab.on; NumberAnimation { duration: Theme.brief } }

        Paint {
            anchors.right: parent.right
            width: dab.width
            height: dab.height
            piece: dab.piece
        }
    }
}
