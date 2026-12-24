import QtCore
import QtQuick
import "apps.js" as Texts
import "catalog.js" as Catalog

// The apps people ask for and, beside those from elsewhere, a European equivalent. That second column can be hidden for good.
Item {
    id: picker

    // The installer gives the language chosen there: the one of the USB stick stays that of the program.
    property string language: Qt.locale().name
    readonly property var t: Texts.forLanguage(language)
    readonly property var catalog: Catalog.catalog
    property var chosen: []
    property var states: ({}) // app: installing, installed, or failed
    property alias offers: settings.europe

    function toggle(app) {
        chosen = chosen.includes(app) ? chosen.filter(other => other !== app) : [...chosen, app];
    }
    // For the first login of the new account.
    function keep() {
        settings.wanted = chosen.join(" ");
        settings.sync();
    }

    Settings {
        id: settings
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/dionysosrc"
        category: "Apps"
        property bool europe: true
        property string wanted
    }

    component Word: Text {
        color: Theme.dim
        font { family: Theme.font; pixelSize: 16 }
        elide: Text.ElideRight
    }
    component Entry: CheckBox {
        id: entry
        required property string app
        readonly property var about: picker.catalog.apps[app]
        readonly property string progress: picker.states[app] ?? ""
        enabled: progress === "" || progress === "failed"
        checked: picker.chosen.includes(app) || progress === "installed"
        onToggled: picker.toggle(app)
        text: about.name
        Accessible.description: country.text
        Word {
            id: country
            anchors.verticalCenter: parent.verticalCenter
            x: 32 + name.width + 9
            width: Math.max(0, parent.width - x - 8)
            text: picker.t.states[entry.progress] ?? picker.t.countries[entry.about.country]
            color: entry.progress === "failed" ? Theme.alert : Theme.dim
        }
        TextMetrics { id: name; font: entry.contentItem.font; text: entry.text }
    }

    Row {
        id: heads
        Word { width: list.half; text: picker.t.known; font.weight: Font.Bold }
        Word { visible: settings.europe; text: picker.t.european; font.weight: Font.Bold }
    }
    ListView {
        id: list
        readonly property real half: (width - 10) / 2
        anchors { left: parent.left; right: parent.right; top: heads.bottom; topMargin: 8; bottom: offer.top; bottomMargin: 10 }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: picker.catalog.choices
        delegate: Row {
            id: choice
            required property var modelData
            height: 34
            Entry { app: choice.modelData[0]; width: list.half }
            Loader {
                active: choice.modelData.length > 1
                visible: settings.europe
                sourceComponent: Entry { app: choice.modelData[1]; width: list.half }
            }
        }
        Rectangle {
            parent: list
            visible: list.contentHeight > list.height
            x: list.width - 4
            y: list.visibleArea.yPosition * list.height
            width: 3
            height: list.visibleArea.heightRatio * list.height
            radius: 1.5
            color: Theme.dim
            opacity: 0.5
        }
    }
    CheckBox {
        id: offer
        anchors.bottom: parent.bottom
        width: parent.width
        checked: settings.europe
        text: picker.t.offer
        opacity: 0.8
        onToggled: {
            settings.europe = checked;
            if (!checked) {
                const hidden = picker.catalog.choices.map(choice => choice[1]);
                picker.chosen = picker.chosen.filter(app => !hidden.includes(app));
            }
        }
    }
}
