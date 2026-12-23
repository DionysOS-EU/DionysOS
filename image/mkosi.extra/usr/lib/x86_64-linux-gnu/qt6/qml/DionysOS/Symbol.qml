import QtQuick
import org.kde.kirigami as Kirigami

// One-color pictogram from the symbols folder of the branding repository.
Kirigami.Icon {
    property string name

    width: 24
    height: width
    source: Theme.pictures + "symbols/" + name + ".svg"
    isMask: true
    color: Theme.text
    Accessible.ignored: true
}
