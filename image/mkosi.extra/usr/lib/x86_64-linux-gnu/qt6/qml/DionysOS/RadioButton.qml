import QtQuick
import QtQuick.Templates as T

T.RadioButton {
    id: control

    implicitWidth: contentItem.implicitWidth
    implicitHeight: Math.max(28, contentItem.implicitHeight + 6)
    opacity: enabled ? 1 : 0.5
    hoverEnabled: true
    indicator: Mark { control: control; round: true }
    contentItem: Text {
        leftPadding: 32
        text: control.text
        color: Theme.text
        font { family: Theme.font; pixelSize: 17 }
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }
}
