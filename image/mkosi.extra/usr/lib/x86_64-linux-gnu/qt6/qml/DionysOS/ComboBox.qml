import QtQuick
import QtQuick.Templates as T

T.ComboBox {
    id: box

    implicitWidth: 320
    implicitHeight: 44
    hoverEnabled: true
    delegate: T.ItemDelegate {
        id: choice
        required property int index
        required property var modelData
        width: ListView.view.width
        height: 38
        highlighted: box.highlightedIndex === index
        background: Dab { on: choice.highlighted; piece: "button" }
        contentItem: Text {
            leftPadding: 16
            text: choice.modelData
            color: choice.highlighted ? Theme.overAccent : Theme.text
            font { family: Theme.font; pixelSize: 17; weight: choice.highlighted ? Font.Bold : Font.Medium }
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
    indicator: Text {
        x: box.width - width - 14
        y: (box.height - height) / 2
        text: "⌄"
        color: Theme.dim
        font.pixelSize: 20
        rotation: box.popup.visible ? 180 : 0
        Behavior on rotation { Brief {} }
    }
    contentItem: Text {
        leftPadding: 16
        rightPadding: 30
        text: box.displayText
        color: Theme.text
        font { family: Theme.font; pixelSize: 19 }
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: 8
        color: Theme.field
        border { width: box.visualFocus ? 2 : 1; color: box.visualFocus ? Theme.accent : Theme.raised }
    }
    popup: T.Popup {
        y: box.height + 8
        width: box.width
        height: Math.min(contentItem.implicitHeight + 12, 300)
        contentItem: ListView {
            implicitHeight: contentHeight
            clip: true
            model: box.delegateModel
            currentIndex: box.highlightedIndex
        }
        padding: 6
        background: Rectangle {
            radius: 10
            color: Theme.ground
            border { width: 1; color: Theme.raised }
        }
        enter: Transition {
            Brief { property: "opacity"; from: 0; to: 1 }
            Brief { property: "y"; from: box.height; to: box.height + 8 }
        }
        exit: Transition { Brief { property: "opacity"; to: 0 } }
    }
}
