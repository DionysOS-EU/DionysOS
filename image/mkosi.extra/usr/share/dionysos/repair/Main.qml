import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import DionysOS

// Go back to the previous system version. Files are not touched.
ApplicationWindow {
    id: window

    readonly property bool french: Qt.locale().name.startsWith("fr")
    property bool available: false
    property bool checked: false

    title: french ? "Réparation" : "Repair"
    width: 560
    height: 260
    minimumWidth: 480
    minimumHeight: 240
    color: Theme.ground
    font.family: Theme.font
    visible: checked

    P5Support.DataSource {
        engine: "executable"
        connectedSources: ["/usr/libexec/dionysos/previous-version check"]
        onNewData: (source, data) => {
            disconnectSource(source);
            window.available = data["exit code"] === 0;
            window.checked = true;
        }
    }

    P5Support.DataSource {
        id: restore
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 32
        spacing: 18

        RowLayout {
            spacing: 18
            Kirigami.Icon { implicitWidth: 64; implicitHeight: 64; source: "dionysos-repair" }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 28
                font.weight: Font.Bold
                text: !window.available ? (window.french ? "Rien à restaurer" : "Nothing to restore")
                    : window.french ? "Version précédente" : "Previous version"
            }
        }

        Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            wrapMode: Text.WordWrap
            color: Theme.text
            font.pixelSize: 18
            lineHeight: 1.2
            text: !window.available ? (window.french ? "Ce PC n'a encore reçu aucune mise à jour. Après la prochaine, vous pourrez revenir ici à la version d'avant." : "This PC has not been updated yet. After the next update, you can come back to the version before it here.")
                : window.french ? "Le PC redémarre. Vos fichiers et vos applications sont conservés." : "The PC restarts. Your files and apps are kept."
        }

        RowLayout {
            Item { Layout.fillWidth: true }
            Button {
                visible: window.available
                text: window.french ? "Restaurer" : "Restore"
                onClicked: restore.connectSource("pkexec /usr/libexec/dionysos/previous-version restore")
            }
            // The harmless choice has the focus: Enter must not restart the PC.
            Button {
                focus: true
                highlighted: true
                text: !window.available ? "OK" : window.french ? "Annuler" : "Cancel"
                onClicked: Qt.quit()
            }
        }
    }

    Shortcut {
        sequences: ["Return", "Enter", "Escape"]
        onActivated: Qt.quit()
    }
}
