// Between the login screen and the desktop: the picture is painted while Plasma gets ready.
// KWin then fades this screen into the desktop, which shows the same picture.
import QtQuick
import DionysOS

Rectangle {
    property int stage // set by Plasma

    color: Theme.black

    Component.onCompleted: {
        Theme.night = true;
        dawn.play(1, 2600);
    }

    Dawn {
        id: dawn
        anchors.fill: parent
        NumberAnimation on opacity { from: 0; to: 1; duration: 250; easing.type: Easing.OutCubic }
    }
}
