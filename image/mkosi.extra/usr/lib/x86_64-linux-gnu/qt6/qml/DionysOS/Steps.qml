import QtQuick
import QtQuick.Layouts

// Left side of Welcome and of the installer: the logo, and the line of the start screen, longer at each step.
Item {
    id: side

    required property int step
    property int count: 6

    Layout.preferredWidth: 270
    Layout.fillHeight: true
    Accessible.role: Accessible.ProgressBar
    Accessible.name: (step + 1) + " / " + count

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#1D222B" : "#EFE5D3"
    }
    Image {
        id: logo
        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - height) / 2 - 24
        width: 190
        height: 190
        source: Theme.pictures + "logo/dionysos.png"
        mipmap: true
    }
    Item {
        anchors.left: logo.left
        anchors.top: logo.bottom
        anchors.topMargin: 26
        width: logo.width * (side.step + 1) / side.count
        height: stroke.height
        clip: true
        Behavior on width { NumberAnimation { duration: Theme.moves ? 400 : 0; easing.type: Easing.InOutQuad } }
        Image {
            id: stroke
            width: logo.width
            height: width * 18 / 240
            source: Theme.pictures + "start/stroke.png"
            mipmap: true
        }
    }
}
