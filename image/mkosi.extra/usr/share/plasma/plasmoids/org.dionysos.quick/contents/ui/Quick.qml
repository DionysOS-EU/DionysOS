import QtQuick
import DionysOS
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

// Six tiles, the sliders, and the battery. Wi-Fi, Bluetooth, and sound open a list in the same place.
FocusScope {
    id: quick

    required property var services
    required property var t
    property string page

    signal done()

    onPageChanged: {
        arrive.pages = [page ? list : main];
        arrive.play(page ? 1 : -1);
    }
    Arrive { id: arrive; pages: [main] }

    function open() {
        page = "";
        arrive.complete();
        forceActiveFocus();
    }
    function settings(module) {
        done();
        KCM.KCMLauncher.openSystemSettings(module);
    }

    implicitWidth: 320
    implicitHeight: (page ? list.height : main.height) + footer.height
    Keys.onEscapePressed: page ? page = "" : done()

    component Line: Item {
        id: line
        property string symbol
        property string name
        property string note
        property bool on
        signal picked()
        width: parent?.width ?? 0
        height: 44
        activeFocusOnTab: true
        Accessible.role: Accessible.ListItem
        Accessible.name: name
        Accessible.onPressAction: picked()
        Keys.onReturnPressed: picked()
        Keys.onSpacePressed: picked()
        Rectangle { anchors.fill: parent; radius: 7; color: line.on ? Theme.accent : Theme.text; opacity: line.on ? 0.16 : over.hovered || line.activeFocus ? 0.08 : 0; Behavior on opacity { Brief {} } }
        Kirigami.Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; source: line.symbol; isMask: true; color: line.on ? Theme.accent : Theme.text }
        Text {
            x: 44
            width: parent.width - x - 12 - (aside.visible ? aside.width + 8 : 0)
            anchors.verticalCenter: parent.verticalCenter
            text: line.name
            textFormat: Text.PlainText
            color: Theme.text
            elide: Text.ElideRight
            font { family: Theme.font; pixelSize: 15; weight: line.on ? Font.Bold : Font.Medium }
        }
        Text { id: aside; visible: text !== ""; anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: line.note; color: Theme.dim; font { family: Theme.font; pixelSize: 13 } }
        HoverHandler { id: over }
        TapHandler { onTapped: line.picked() }
    }

    Column {
        id: main

        visible: !quick.page
        x: 16
        width: parent.width - 32
        topPadding: 16
        bottomPadding: 14
        spacing: 12

        Grid {
            id: tiles
            readonly property int cell: Math.floor((width - 2 * columnSpacing) / 3)
            width: parent.width
            columns: 3
            columnSpacing: 12
            rowSpacing: 12

            QuickTile { width: tiles.cell; visible: quick.services.hasWifi; symbol: "network-wireless-connected-100-symbolic"; text: "Wi-Fi"; on: quick.services.wifi; more: true
                        onClicked: quick.services.setWifi(!on); onOpened: quick.page = "wifi" }
            QuickTile { width: tiles.cell; visible: quick.services.hasBluetooth; symbol: "network-bluetooth-symbolic"; text: "Bluetooth"; on: quick.services.bluetooth; more: true
                        onClicked: quick.services.setBluetooth(!on); onOpened: quick.page = "bluetooth" }
            QuickTile { width: tiles.cell; visible: quick.services.hasBattery; symbol: "battery-060-symbolic"; text: quick.t.saver; on: quick.services.saves; onClicked: quick.services.setSaves(!on) }
            QuickTile { width: tiles.cell; visible: quick.services.hasNight; symbol: Theme.pictures + "symbols/moon.svg"; text: quick.t.night; on: quick.services.warm; onClicked: quick.services.setWarm(!on) }
            QuickTile { width: tiles.cell; symbol: "contrast-symbolic"; text: quick.t.dark; on: Theme.dark; onClicked: quick.services.run("dionysos-theme --mode " + (on ? "light" : "dark")) }
            QuickTile { width: tiles.cell; visible: quick.services.hasWifi; symbol: "network-flightmode-on-symbolic"; text: quick.t.plane; on: quick.services.plane; onClicked: quick.services.setPlane(!on) }
        }
        // The names of the tiles, one at a time, to keep them bare.
        Text {
            width: parent.width
            text: tiles.children.find(tile => tile.hovered || tile.visualFocus)?.text ?? ""
            color: Theme.dim
            font { family: Theme.font; pixelSize: 13; weight: Font.Medium }
            horizontalAlignment: Text.AlignHCenter
        }
        Repeater {
            model: quick.services.screens
            Item {
                required property string displayName
                required property string label
                required property int brightness
                required property int maxBrightness
                width: main.width
                height: 30
                Kirigami.Icon { x: 2; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; source: "brightness-high-symbolic"; isMask: true; color: Theme.text }
                Level {
                    x: 38
                    width: parent.width - 38
                    anchors.verticalCenter: parent.verticalCenter
                    Accessible.name: quick.t.brightness + " " + parent.label
                    // Never fully dark.
                    from: Math.ceil(parent.maxBrightness / 100)
                    to: parent.maxBrightness
                    value: parent.brightness
                    onMoved: quick.services.setLight(parent.displayName, Math.round(value))
                }
            }
        }
        Item {
            width: parent.width
            height: 30
            enabled: quick.services.sink !== null
            opacity: enabled ? 1 : 0.4
            Kirigami.Icon {
                x: 2
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                source: quick.services.soundIcon
                isMask: true
                color: Theme.text
                TapHandler { onTapped: quick.services.mute() }
            }
            Level {
                x: 38
                width: parent.width - 38 - (outputs.visible ? 30 : 0)
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: quick.t.volume
                value: Math.min(1, quick.services.volume)
                onMoved: quick.services.setVolume(value)
            }
            Quiet {
                id: outputs
                visible: quick.services.outputs.count > 1
                anchors { right: parent.right; rightMargin: -10; verticalCenter: parent.verticalCenter }
                text: quick.t.output
                contentItem: Item { Symbol { anchors.centerIn: parent; width: 11; name: "caret-right" } }
                implicitWidth: 32
                implicitHeight: 32
                onClicked: quick.page = "sound"
            }
        }
    }

    Item {
        id: list

        visible: quick.page !== ""
        x: 10
        width: parent.width - 20
        height: Math.max(main.height, 340)

        Quiet {
            id: back
            y: 10
            symbol: "caret-left"
            implicitWidth: 36
            implicitHeight: 36
            text: quick.t.back
            contentItem: Item { Symbol { anchors.centerIn: parent; width: 14; name: "caret-left" } }
            onClicked: quick.page = ""
        }
        Text {
            x: 42
            anchors.verticalCenter: back.verticalCenter
            text: ({ wifi: "Wi-Fi", bluetooth: "Bluetooth", sound: quick.t.output })[quick.page] ?? ""
            color: Theme.text
            font { family: Theme.font; pixelSize: 16; weight: Font.Bold }
        }
        ListView {
            id: rows

            property int asking: -1

            anchors { fill: parent; topMargin: 54; bottomMargin: 8 }
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            spacing: 2
            populate: Transition { Brief { property: "opacity"; from: 0; to: 1 } }
            add: Transition { Brief { property: "opacity"; from: 0; to: 1 } }
            displaced: Transition { NumberAnimation { property: "y"; duration: Theme.usual; easing.type: Easing.OutCubic } }
            model: ({ wifi: quick.services.networks, bluetooth: quick.services.paired, sound: quick.services.outputs })[quick.page] ?? null
            onModelChanged: asking = -1
            delegate: ({ wifi: wifi, bluetooth: bluetooth, sound: sound })[quick.page] ?? null

            Text {
                anchors.centerIn: parent
                visible: rows.count === 0
                text: quick.page === "bluetooth" ? quick.t.noDevice : quick.t.searching
                color: Theme.dim
                font { family: Theme.font; pixelSize: 15 }
            }
        }
    }

    Component {
        id: wifi
        Column {
            id: network
            required property int index
            required property var model
            width: ListView.view.width
            Line {
                name: network.model.ItemUniqueName
                symbol: network.model.ConnectionIcon + "-symbolic"
                on: network.model.ConnectionState === 2
                note: on ? quick.t.connected : network.model.ConnectionState === 1 ? quick.t.connecting : ""
                onPicked: {
                    // The password of a new network, or the button that leaves the present one.
                    if (on || network.model.ConnectionState === 4 && quick.services.asksPassword(network.model)) {
                        rows.asking = rows.asking === network.index ? -1 : network.index;
                    } else {
                        quick.services.join(network.model, "");
                    }
                }
            }
            Quiet {
                visible: rows.asking === network.index && network.model.ConnectionState === 2
                x: 36
                text: quick.t.disconnect
                onClicked: { rows.asking = -1; quick.services.join(network.model, ""); }
            }
            Item {
                visible: rows.asking === network.index && network.model.ConnectionState !== 2
                width: parent.width
                height: visible ? 52 : 0
                Behavior on height { Brief {} }
                clip: true
                TextField {
                    id: password
                    x: 44
                    y: 4
                    width: parent.width - 44 - 8
                    height: 40
                    rightPadding: 48
                    font.pixelSize: 15
                    echoMode: TextInput.Password
                    placeholderText: quick.t.password
                    onVisibleChanged: if (visible) { forceActiveFocus(); }
                    onAccepted: {
                        if (length >= 5) {
                            quick.services.join(network.model, text);
                            clear();
                            rows.asking = -1;
                        }
                    }
                    Quiet {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        implicitWidth: 40
                        implicitHeight: 40
                        text: quick.t.connect
                        contentItem: Item { Symbol { anchors.centerIn: parent; width: 16; name: "arrow-right" } }
                        onClicked: password.accepted()
                    }
                }
            }
        }
    }
    Component {
        id: bluetooth
        Line {
            required property var modelData
            width: ListView.view.width
            name: modelData.name
            symbol: (modelData.icon || "network-bluetooth") + "-symbolic"
            on: modelData.connected
            note: on ? quick.t.connected : ""
            onPicked: quick.services.connectDevice(modelData)
        }
    }
    Component {
        id: sound
        Line {
            required property var model
            width: ListView.view.width
            name: model.Description
            symbol: "audio-volume-high-symbolic"
            on: model.Default
            onPicked: model.PulseObject.default = true
        }
    }

    Item {
        id: footer

        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 48

        Rectangle { x: -7; width: parent.width + 14; height: parent.height + 7; bottomLeftRadius: 11; bottomRightRadius: 11; color: Theme.text; opacity: 0.045 }
        Rectangle { x: -7; width: parent.width + 14; height: 1; color: Theme.edge }
        Row {
            visible: quick.services.hasBattery && !quick.page
            anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
            spacing: 8
            Kirigami.Icon { width: 22; height: 22; source: quick.services.batteryIcon; isMask: true; color: Theme.text }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: quick.services.charge + " %" + (quick.services.remaining ? " · " + (quick.services.charging ? quick.t.full : quick.t.left).replace("%1", quick.services.remaining) : "")
                color: Theme.text
                font { family: Theme.font; pixelSize: 14; weight: Font.Medium }
            }
        }
        Quiet {
            visible: quick.page !== "" && quick.page !== "wifi"
            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
            text: quick.page === "bluetooth" ? quick.t.add : quick.t.more
            onClicked: quick.settings(quick.page === "bluetooth" ? "kcm_bluetooth" : "kcm_pulseaudio")
        }
        Quiet {
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            text: quick.t.settings
            implicitWidth: 40
            implicitHeight: 40
            contentItem: Item { Symbol { anchors.centerIn: parent; width: 20; name: "gear" } }
            onClicked: quick.settings(quick.page === "wifi" ? "kcm_networkmanagement" : "")
        }
    }
}
