import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import DionysOS

// Shown while the catalog of the store arrives. Exit code 0: it is there.
ApplicationWindow {
    id: window

    readonly property bool french: Qt.locale().name.startsWith("fr")
    property bool failed: false

    function load() {
        failed = false;
        catalog.connectSource("flatpak update --system --appstream --noninteractive flathub");
    }

    title: french ? "Magasin" : "Store"
    width: 520
    height: 240
    minimumWidth: 440
    minimumHeight: 220
    color: Theme.ground
    font.family: Theme.font
    visible: true
    onClosing: Qt.exit(1)
    Component.onCompleted: load()

    P5Support.DataSource {
        id: catalog
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            if (data["exit code"] === 0) {
                Qt.exit(0);
            }
            window.failed = true;
        }
    }

    ColumnLayout {
        anchors { fill: parent; margins: 32 }
        spacing: 24

        RowLayout {
            spacing: 20
            Kirigami.Icon { implicitWidth: 64; implicitHeight: 64; source: "plasmadiscover" }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.text
                font { family: Theme.font; pixelSize: 26; weight: Font.Bold }
                text: window.failed ? (window.french ? "Pas de connexion à Internet" : "No Internet connection")
                    : window.french ? "Ouverture du Magasin" : "Opening the Store"
            }
        }
        Rectangle {
            Layout.fillWidth: true
            visible: !window.failed
            height: 6
            radius: 3
            color: Theme.raised
            clip: true
            Rectangle {
                width: parent.width * 0.3
                height: parent.height
                radius: 3
                color: Theme.accent
                SequentialAnimation on x {
                    loops: Animation.Infinite
                    running: !window.failed
                    NumberAnimation { from: 0; to: window.width * 0.6; duration: 900; easing.type: Easing.InOutCubic }
                    NumberAnimation { to: 0; duration: 900; easing.type: Easing.InOutCubic }
                }
            }
        }
        Item { Layout.fillHeight: true }
        Button {
            Layout.alignment: Qt.AlignRight
            visible: window.failed
            highlighted: true
            focus: visible
            text: window.french ? "Réessayer" : "Try again"
            onClicked: window.load()
        }
    }
    Shortcut { sequences: [StandardKey.Close, "Escape"]; onActivated: window.close() }
}
