import QtQuick
import QtQuick.Effects

// Any picture, from night (light 0) to day (light 1): painted stroke by stroke from right to left, or a plain fade.
Item {
    id: reveal

    property real light: 0
    property bool moving: false
    property string source
    property string nightSource: source
    // What the strokes cover: the same picture at night, or nothing to let the previous one show.
    property bool overNight: true
    readonly property bool plain: !Theme.painted || GraphicsInfo.api === GraphicsInfo.Software
    readonly property bool nightReady: !night.active || night.item.ready
    readonly property bool ready: day.status === Image.Ready && nightReady

    component Picture: Image {
        anchors.fill: parent
        // Reloaded at the right size when the screen changes.
        sourceSize: Qt.size(reveal.width * Screen.devicePixelRatio, reveal.height * Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectCrop
        retainWhileLoading: true
        asynchronous: true
    }

    clip: true

    Loader {
        id: night
        anchors.fill: parent
        active: reveal.overNight && reveal.light < 1
        sourceComponent: Item {
            readonly property bool ready: dim.status === Image.Ready
            Picture { id: dim; source: reveal.nightSource }
            Rectangle { anchors.fill: parent; color: Theme.black; opacity: 0.55 }
        }
    }
    Picture {
        id: day
        source: reveal.source
        visible: reveal.plain || reveal.light === 1
        opacity: reveal.light
    }
    Loader {
        anchors.fill: parent
        active: !reveal.plain && (reveal.moving || reveal.light > 0) && reveal.light < 1
        sourceComponent: Item {
            Image { id: strokes; source: Theme.pictures + "paint/reveal.png"; visible: false }
            Repeater {
                // The wet edge of the strokes, brighter, runs just ahead of the paint.
                model: [{ ahead: 0.03, brightness: 0.12 }, { ahead: 0, brightness: 0 }]
                MultiEffect {
                    required property var modelData
                    anchors.fill: parent
                    source: day
                    brightness: modelData.brightness
                    maskEnabled: true
                    maskSource: strokes
                    maskThresholdMin: Math.max(0, 1 - reveal.light * 1.05 - modelData.ahead)
                    maskSpreadAtMin: 0.03
                }
            }
        }
    }
}
