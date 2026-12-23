import QtQuick

// Large time and date of the login and lock screens.
Column {
    id: clock

    property real unit: 1

    Text {
        id: time
        anchors.horizontalCenter: parent.horizontalCenter
        color: Theme.text
        font { family: Theme.font; weight: Font.Bold; pixelSize: 150 * clock.unit; features: { "lnum": 1 } }
        height: 156 * clock.unit
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        id: day
        anchors.horizontalCenter: parent.horizontalCenter
        color: Theme.text
        font { family: Theme.font; weight: Font.Medium; pixelSize: 30 * clock.unit; features: { "lnum": 1 } }
    }
    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            const now = new Date();
            time.text = Qt.formatTime(now, "HH:mm");
            day.text = now.toLocaleDateString(Qt.locale(), "dddd d MMMM");
        }
    }
}
