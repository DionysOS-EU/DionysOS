import QtQuick
import DionysOS
import org.kde.kirigami as Kirigami

// An app or a file. The chosen one is tinted: its icon has the same color, and must stay visible.
Item {
    id: tile

    required property int index
    required property var model
    property bool row: false
    readonly property bool chosen: activeView.currentIndex === index && activeView.lit
    property Item activeView
    property bool detailed: false
    readonly property string detail: detailed ? model.description || "" : ""

    signal triggered()
    signal menuAsked()

    Accessible.role: Accessible.ListItem
    Accessible.name: model.display || ""
    Accessible.selected: chosen
    Accessible.onPressAction: triggered()

    Dab { opacity: 0.24; on: tile.chosen; piece: tile.row ? "button" : "dab" }

    Kirigami.Icon {
        id: icon
        x: tile.row ? 26 : (tile.width - width) / 2
        y: tile.row ? (tile.height - height) / 2 : 10
        width: tile.row ? 30 : 40
        height: width
        source: tile.model.decoration
        scale: area.pressedButtons & Qt.LeftButton ? 0.84 : 1
        Behavior on scale { Brief { easing.type: Easing.OutBack } }
    }
    Column {
        x: tile.row ? 70 : 2
        y: tile.row ? (tile.height - height) / 2 : 56
        width: tile.width - x - (tile.row ? 16 : 2)

        Text {
            width: parent.width
            text: tile.model.display || ""
            textFormat: Text.PlainText
            color: Theme.text
            font { family: Theme.font; pixelSize: tile.row ? 16 : 14; weight: tile.chosen ? Font.Bold : Font.Medium }
            horizontalAlignment: tile.row ? Text.AlignLeft : Text.AlignHCenter
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: tile.detail
            textFormat: Text.PlainText
            color: tile.chosen ? Theme.text : Theme.dim
            font { family: Theme.font; pixelSize: 14 }
            elide: Text.ElideRight
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPositionChanged: if (tile.activeView.awake) { tile.activeView.choose(tile.index); }
        onClicked: mouse => {
            tile.activeView.choose(tile.index);
            mouse.button === Qt.RightButton ? tile.menuAsked() : tile.triggered();
        }
    }
}
