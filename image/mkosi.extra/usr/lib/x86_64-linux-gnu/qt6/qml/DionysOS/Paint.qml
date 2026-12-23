import QtQuick
import QtQuick.Effects

// A brush stroke in the accent color, or a plain shape when the theme is not painted.
Item {
    id: paint

    property string piece: "button"
    property color color: Theme.accent
    // The strokes are gray: without a graphics card, nothing can color them.
    readonly property bool plain: !Theme.painted || GraphicsInfo.api === GraphicsInfo.Software

    Rectangle {
        anchors { fill: parent; margins: paint.piece === "dab" ? 4 : 0 }
        visible: paint.plain
        radius: Math.min(8, height / 2)
        color: paint.color
    }
    Image {
        anchors.fill: parent
        visible: !paint.plain
        source: paint.plain ? "" : Theme.paint + paint.piece + ".png"
        layer.enabled: !paint.plain
        // Middle gray gives the color itself.
        layer.effect: MultiEffect { brightness: 0.5; contrast: -0.4; colorization: 1; colorizationColor: paint.color }
    }
}
