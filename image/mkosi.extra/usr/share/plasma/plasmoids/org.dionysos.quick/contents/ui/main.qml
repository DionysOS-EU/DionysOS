import QtQuick
import QtQuick.Layouts
import DionysOS
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import "texts.js" as Texts

// Network, sound, and battery at the end of the taskbar. A click opens the quick settings, in the corner.
PlasmoidItem {
    id: root

    readonly property var t: Texts.forLanguage(Qt.locale().name)

    Plasmoid.icon: "configure"
    preferredRepresentation: fullRepresentation
    readonly property alias services: services

    Services { id: services; watching: dialog.visible }

    fullRepresentation: Item {
        Layout.minimumWidth: icons.width + 20
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Accessible.role: Accessible.Button
        Accessible.name: root.t.title
        Accessible.onPressAction: root.toggle()

        Rectangle {
            anchors { fill: parent; topMargin: 4; bottomMargin: 3 }
            radius: 7
            color: Theme.text
            opacity: dialog.visible ? 0.11 : area.containsMouse ? 0.09 : 0
            Behavior on opacity { Brief {} }
        }
        Row {
            id: icons
            anchors.centerIn: parent
            spacing: 10
            scale: area.pressed ? 0.86 : 1
            Behavior on scale { Brief { easing.type: Easing.OutBack } }
            Repeater {
                model: [services.networkIcon, services.soundIcon, services.hasBattery ? services.batteryIcon : ""].filter(Boolean)
                Kirigami.Icon { required property string modelData; width: 22; height: 22; source: modelData; isMask: true; color: Theme.text }
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.toggle()
            onWheel: wheel => services.setVolume(Math.max(0, Math.min(1, services.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }

    // A click on the button of an open panel hides it first, because the panel loses the focus.
    property double closedAt: 0

    function toggle() {
        if (dialog.visible) {
            dialog.visible = false;
        } else if (Date.now() - closedAt > 250) {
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
        x: screen.x + room.x + room.width - width - 12
        y: screen.y + room.y + room.height - height - 12
        type: PlasmaCore.Dialog.AppletPopup
        flags: Qt.WindowStaysOnTopHint
        hideOnWindowDeactivate: true
        onVisibleChanged: visible ? quick.open() : root.closedAt = Date.now()

        mainItem: Quick {
            id: quick
            services: root.services
            t: root.t
            width: implicitWidth
            height: implicitHeight
            onDone: dialog.visible = false
        }
    }
}
