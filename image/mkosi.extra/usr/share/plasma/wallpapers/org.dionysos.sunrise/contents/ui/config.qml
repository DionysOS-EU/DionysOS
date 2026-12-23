import QtQuick
import DionysOS
import org.kde.plasma.plasma5support as P5Support

// Plasma shows this page in its own settings window: ours has everything in one place.
Item {
    Button {
        x: 12
        text: Qt.locale().name.startsWith("fr") ? "Apparence" : "Appearance"
        highlighted: true
        onClicked: shell.connectSource("dionysos-appearance")
    }
    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }
}
