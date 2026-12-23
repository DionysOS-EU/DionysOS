import QtQuick

// The picture of the desktop, from night (light 0) to day (light 1). The same one from the login screen to the desktop:
// loading looks like the picture waking up.
Item {
    id: dawn

    property real light: 0
    property string picture: Theme.shown
    property string nightPicture: Theme.pictureDark || Theme.picture

    // False: nothing under the strokes, to paint over another picture.
    property bool overNight: true
    readonly property bool ready: reveal.ready

    signal finished()

    function play(goal, duration) {
        motion.to = goal;
        motion.duration = duration;
        motion.restart();
    }

    NumberAnimation {
        id: motion
        target: dawn
        property: "light"
        onFinished: dawn.finished()
    }
    Reveal {
        id: reveal
        anchors.fill: parent
        light: dawn.light
        moving: motion.running
        overNight: dawn.overNight
        source: dawn.picture
        nightSource: dawn.nightPicture
    }
}
