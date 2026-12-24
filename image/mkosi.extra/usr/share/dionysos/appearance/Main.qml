import QtQuick
import QtQuick.Controls
import DionysOS

ApplicationWindow {
    id: window

    title: looks.t.title
    width: 860
    height: 680
    minimumWidth: 560
    minimumHeight: 420
    color: Theme.ground
    visible: true

    Behavior on color { ColorAnimation { duration: Theme.usual } }

    Looks {
        id: looks
        sizes: true
        anchors { fill: parent; margins: 26; rightMargin: 10 }
    }
    Shortcut { sequences: [StandardKey.Close, "Escape"]; onActivated: window.close() }
}
