import QtQuick
import QtQuick.Layouts
import DionysOS
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "texts.js" as Texts

// Start button and search field of the taskbar. Both open the menu, centered above the taskbar.
PlasmoidItem {
    id: root

    readonly property var t: Texts.forLanguage(Qt.locale().name)

    Plasmoid.icon: "dionysos"
    preferredRepresentation: fullRepresentation

    fullRepresentation: RowLayout {
        id: bar

        readonly property bool wide: Plasmoid.containment.screenGeometry.width >= 1200

        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.fillHeight: true
        spacing: 6

        BarButton {
            Layout.fillHeight: true
            Layout.preferredWidth: 48
            name: root.t.start
            open: dialog.visible
            onTriggered: root.toggle()

            Symbol {
                anchors.centerIn: parent
                width: 28
                scale: parent.pressed ? 0.8 : 1
                Behavior on scale { Brief { easing.type: Easing.OutBack } }
                source: "dionysos"
                isMask: false
            }
        }
        BarButton {
            Layout.fillHeight: true
            Layout.preferredWidth: 210
            visible: bar.wide
            name: root.t.search
            plain: true
            onTriggered: root.toggle()

            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: 32
                radius: 16
                color: parent.hovered ? Theme.raised : Theme.field
                border { width: 1; color: Theme.edge }
                Behavior on color { ColorAnimation { duration: Theme.brief } }

                Symbol { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 16; name: "magnifying-glass" }
                Text {
                    x: 40
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.t.search
                    color: Theme.dim
                    font { family: Theme.font; pixelSize: 15; weight: Font.Medium }
                }
            }
        }
    }

    // A click on the button of an open menu hides it first, because the menu loses the focus.
    property double closedAt: 0

    function toggle() {
        if (dialog.visible) {
            dialog.visible = false;
        } else if (Date.now() - closedAt > 250) {
            dialog.aside = root.mapToGlobal(0, 0).x - dialog.screen.x < dialog.screen.width / 8;
            dialog.visible = true;
        }
    }

    Connections {
        target: Plasmoid
        function onActivated() { root.toggle(); }
    }

    PlasmaCore.Dialog {
        id: dialog

        readonly property rect room: Plasmoid.containment.availableScreenRect
        readonly property rect screen: Plasmoid.containment.screenGeometry

        location: PlasmaCore.Types.Floating
        // On the left when the button is there, as in the classic style.
        property bool aside: false
        x: screen.x + room.x + (aside ? 12 : (room.width - width) / 2)
        y: screen.y + room.y + room.height - height - 12
        type: PlasmaCore.Dialog.AppletPopup
        flags: Qt.WindowStaysOnTopHint
        hideOnWindowDeactivate: true
        onVisibleChanged: visible ? menu.open() : root.closedAt = Date.now()

        mainItem: Menu {
            id: menu
            applet: root
            t: root.t
            width: 640
            height: Math.min(556, dialog.room.height - 40)
            onDone: dialog.visible = false
        }
    }
}
