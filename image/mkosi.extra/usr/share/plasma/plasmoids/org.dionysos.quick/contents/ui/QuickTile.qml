import QtQuick
import QtQuick.Templates as T
import DionysOS
import org.kde.kirigami as Kirigami

// One setting: a click turns it on or off. The arrow, when there is one, opens its list.
T.AbstractButton {
    id: tile

    property string symbol
    property bool on: false
    property bool more: false

    signal opened()

    implicitHeight: 48
    hoverEnabled: true
    scale: down ? 0.95 : 1
    Behavior on scale { Brief {} }
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checked: on
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()
    Keys.onMenuPressed: if (more) { opened(); }

    background: Rectangle {
        radius: 7
        color: tile.on ? Theme.mix(Theme.field, Theme.accent, tile.hovered ? 0.3 : 0.22) : tile.hovered ? Theme.raised : Theme.field
        border { width: tile.visualFocus ? 2 : 1; color: tile.visualFocus || tile.on ? Theme.accent : Theme.edge }
        Behavior on color { ColorAnimation { duration: Theme.brief } }
    }
    contentItem: Item {
        Kirigami.Icon {
            anchors { centerIn: parent; horizontalCenterOffset: tile.more ? -10 : 0 }
            width: 22
            height: 22
            source: tile.symbol
            isMask: true
            color: tile.on ? Theme.accent : Theme.dim
            Behavior on color { ColorAnimation { duration: Theme.brief } }
        }
        Rectangle { visible: tile.more; x: parent.width - 29; y: 10; width: 1; height: parent.height - 20; color: Theme.edge }
        Item {
            visible: tile.more
            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
            width: 28
            Symbol { anchors.centerIn: parent; width: 11; name: "caret-right"; color: arrow.hovered ? Theme.text : Theme.dim }
            HoverHandler { id: arrow }
            TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: tile.opened() }
        }
    }
}
