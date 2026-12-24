import QtQuick

// The line of the start screen, painted again and again while the person waits.
Item {
    id: waiting

    property bool running: visible

    implicitWidth: 240
    implicitHeight: width * 18 / 240
    Accessible.role: Accessible.ProgressBar

    Item {
        id: painted
        width: parent.width
        height: parent.height
        clip: true

        Image {
            width: waiting.width
            height: waiting.height
            source: Theme.pictures + "start/stroke.png"
            mipmap: true
        }
        SequentialAnimation {
            running: waiting.running && Theme.moves
            loops: Animation.Infinite
            PropertyAction { target: painted; property: "opacity"; value: 1 }
            NumberAnimation { target: painted; property: "width"; from: 0; to: waiting.width; duration: 1600; easing.type: Easing.InOutQuad }
            PauseAnimation { duration: 640 }
            NumberAnimation { target: painted; property: "opacity"; to: 0; duration: 560 }
        }
    }
}
